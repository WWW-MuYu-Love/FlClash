import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/file.dart';
import 'package:fl_clash/common/macos_update.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show MethodChannel, PlatformException;
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';

sealed class UpdateState {
  const UpdateState();
}

final class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

final class UpdateChecking extends UpdateState {
  const UpdateChecking({required this.user});

  final bool user;
}

final class UpdatePrompted extends UpdateState {
  const UpdatePrompted();
}

enum UpdateCheckOutcome {
  settled,

  /// The person asked while an update was downloading or downloaded.
  downloading,
}

sealed class UpdateDownload extends UpdateState {
  const UpdateDownload(this.tag);

  final String tag;
}

final class UpdateDownloading extends UpdateDownload {
  const UpdateDownloading(super.tag, {this.received = 0, this.total = 0});

  final int received;

  /// Zero until the server reports a length.
  final int total;
}

final class UpdateReady extends UpdateDownload {
  const UpdateReady(super.tag, this.path);

  final String path;
}

/// Every platform checks for updates. iOS cannot replace itself, so its
/// update is downloaded as an IPA and handed to the system share sheet
/// for SideKite or Files to install.
bool get selfUpdateEnabled => true;

/// The iOS port publishes to the fork, not the upstream repository the
/// other platforms update from.
const iosUpdateRepository = 'WWW-MuYu-Love/FlClash';
const iosUpdateAssetName = 'FlClash-unsigned.ipa';

final _iosReleaseTag = RegExp(r'^v(\d+\.\d+\.\d+)-ios(\.preview)?$');
final _iosReleaseBuild = RegExp(r'Version:\*\*\s*\d+\.\d+\.\d+\+(\d+)');

/// The version an iOS release tag names, or null for any other tag.
/// [preview] selects the prerelease channel (`-ios.preview`) over the
/// formal one (`-ios`).
String? iosReleaseVersionOfTag(String tag, {required bool preview}) {
  final match = _iosReleaseTag.firstMatch(tag);
  if (match == null || (match[2] != null) != preview) return null;
  return match[1];
}

/// The build number the publish script writes into the release body
/// (`**Version:** 0.9.7+2026122123`), which is what tells same-version
/// preview builds apart. Zero for releases published before it did.
int iosReleaseBuildOfBody(String? body) =>
    int.tryParse(_iosReleaseBuild.firstMatch(body ?? '')?[1] ?? '') ?? 0;

const _iosServiceChannel = MethodChannel('$packageName/service');

/// Presents the iOS share sheet for a downloaded update package.
Future<bool> shareUpdatePackage(String path) async {
  try {
    return await _iosServiceChannel.invokeMethod<bool>('shareFile', {
          'path': path,
        }) ==
        true;
  } on PlatformException catch (error) {
    commonPrint.log(
      'Sharing the update package failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
    return false;
  }
}

@visibleForTesting
SelfUpdateAsset? Function() resolveSelfUpdateAsset = () => system.isIOS
    ? null
    : selfUpdateAssetFor(
        Abi.current(),
        replaceable: system.isWindows
            ? isInstalledWindowsBuild
            : macosAppUpdate?.canReplace ?? false,
      );

final MacosAppUpdate? macosAppUpdate = switch (system.isMacOS
    ? appBundleOf(Platform.resolvedExecutable)
    : null) {
  final bundle? => MacosAppUpdate(bundle),
  null => null,
};

Future<String> get macosInstallFailurePath async {
  return join(await appPath.updateDirPath, 'install-failed');
}

SelfUpdateAsset? get selfUpdateAsset => resolveSelfUpdateAsset();

@visibleForTesting
Future<bool> Function(Uri uri) launchReleasePage = launchUrl;

@visibleForTesting
App? Function() resolveApkInstaller = () => app;

App? get apkInstaller => resolveApkInstaller();

const _builtReleaseTag = String.fromEnvironment('RELEASE_TAG');

/// A prerelease build carries only `X.Y.Z` as its version name, so the tag
/// tool/package.dart writes into env.json is what tells it apart.
ReleaseVersion installedReleaseVersion(
  String packageVersion, {
  String builtTag = _builtReleaseTag,
}) {
  return ReleaseVersion.tryParse(builtTag) ??
      ReleaseVersion.tryParse(packageVersion) ??
      const ReleaseVersion(0, 0, 0);
}

/// About names a prerelease by its tag, which its version name leaves out.
String installedVersionLabel(
  String packageVersion, {
  String builtTag = _builtReleaseTag,
}) => ReleaseVersion.tryParse(builtTag)?.toString() ?? 'v$packageVersion';

/// The installed version as the update card sets it beside a tag without its
/// leading `v`.
String installedVersionName(
  String packageVersion, {
  String builtTag = _builtReleaseTag,
}) => installedVersionLabel(
  packageVersion,
  builtTag: builtTag,
).replaceFirst(RegExp('^v'), '');

Future<bool> openReleasePage(String tag, {String repo = repository}) {
  return launchReleasePage(
    Uri.https('github.com', '/$repo/releases/tag/$tag'),
  );
}

Uri releaseAssetUri(String tag, String name, {String repo = repository}) {
  return Uri.https('github.com', '/$repo/releases/download/$tag/$name');
}

Future<String> fileSha256(String path) {
  return Isolate.run(() async {
    final digest = await sha256.bind(File(path).openRead()).first;
    return digest.toString();
  });
}

// The installer that relaunched the app may still hold its file open.
Future<void> clearUpdateDownloads() async {
  try {
    await app?.clearDownloads();
    await safeDeletePath(await appPath.updateDirPath);
  } on PlatformException catch (error) {
    commonPrint.log(
      'Clearing system downloads failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  } on FileSystemException catch (error) {
    commonPrint.log(
      'Clearing update downloads failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  }
}

// Inno Setup writes unins000.exe beside the app; the portable zip has none.
bool get isInstalledWindowsBuild {
  return File(join(appPath.executableDirPath, 'unins000.exe')).existsSync();
}

// inno_setup.iss waits for `updatefrom` to exit, then relaunches the app.
String windowsUpdateArguments(int pid) {
  return '/SILENT /SUPPRESSMSGBOXES /NORESTART /SP- /updatefrom=$pid';
}
