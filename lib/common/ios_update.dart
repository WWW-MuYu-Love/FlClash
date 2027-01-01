import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/exception.dart';
import 'package:fl_clash/common/file.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException, PlatformException;
import 'package:path/path.dart' show join;
import 'package:shared_preferences/shared_preferences.dart';

/// The iOS port publishes to the fork, not upstream.
const iosUpdateRepository = 'WWW-MuYu-Love/FlClash';
const iosUpdateAssetName = 'FlClash-unsigned.ipa';

final _iosReleaseTag = RegExp(r'^v(\d+\.\d+\.\d+)-ios(\.preview)?$');
final _iosReleaseBuild = RegExp(r'Version:\*\*\s*\d+\.\d+\.\d+\+(\d+)');

/// The checksums file a release must carry for its package to verify.
String iosUpdateChecksumsName(String tag) =>
    releaseChecksumsName(releaseVersionOfTag(tag));

String? iosReleaseVersionOfTag(String tag, {required bool preview}) {
  final match = _iosReleaseTag.firstMatch(tag);
  if (match == null || (match[2] != null) != preview) return null;
  return match[1];
}

/// Same-version preview builds are told apart by this body line:
/// `**Version:** 0.9.7+2026122123`. Zero where it is absent.
int iosReleaseBuildOfBody(String? body) =>
    int.tryParse(_iosReleaseBuild.firstMatch(body ?? '')?[1] ?? '') ?? 0;

String shortBuildNumber(int build) =>
    build > 9999 ? '${build % 10000}'.padLeft(4, '0') : '$build';

String updateReleaseLabel({
  required UpdateChannel channel,
  required String version,
  int build = 0,
}) {
  final appLocalizations = currentAppLocalizations;
  return switch ((channel, build > 0)) {
    (UpdateChannel.pre, true) => appLocalizations.updateReleasePreview(
      version,
      shortBuildNumber(build),
    ),
    (UpdateChannel.pre, false) => appLocalizations.updateReleasePreviewNoBuild(
      version,
    ),
    (UpdateChannel.stable, true) => appLocalizations.updateReleaseStable(
      version,
      shortBuildNumber(build),
    ),
    (UpdateChannel.stable, false) =>
      appLocalizations.updateReleaseStableNoBuild(version),
  };
}

String updateCurrentVersionLabel({required String version, int build = 0}) {
  final appLocalizations = currentAppLocalizations;
  return build > 0
      ? appLocalizations.updateCurrentVersion(version, shortBuildNumber(build))
      : appLocalizations.updateCurrentVersionNoBuild(version);
}

final class IosUpdateRelease {
  const IosUpdateRelease({
    required this.tag,
    required this.version,
    required this.build,
    required this.notes,
    required this.publishedAt,
  });

  final String tag;
  final String version;
  final int build;
  final String? notes;
  final String publishedAt;

  String get label => updateReleaseLabel(
    channel: iosReleaseVersionOfTag(tag, preview: true) != null
        ? UpdateChannel.pre
        : UpdateChannel.stable,
    version: version,
    build: build,
  );
}

final class IosUpdateCancelled implements Exception {
  const IosUpdateCancelled();
}

final class IosUpdateDownload {
  HttpClient? _client;
  var _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _client?.close(force: true);
  }

  void _attach(HttpClient client) {
    _client = client;
    if (_cancelled) client.close(force: true);
  }

  void _throwIfCancelled() {
    if (_cancelled) throw const IosUpdateCancelled();
  }
}

HttpClient _githubClient() => HttpClient()
  ..userAgent = appName
  ..connectionTimeout = const Duration(seconds: 30);

Future<Object?> _getJson(Uri uri) async {
  final client = _githubClient();
  try {
    final request = await client.getUrl(uri);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('GitHub answered ${response.statusCode}', uri: uri);
    }
    return jsonDecode(body);
  } finally {
    client.close();
  }
}

/// The newest release on [channel] carrying the IPA: formal
/// `v<version>-ios`, or `v<version>-ios.preview` for prerelease.
Future<IosUpdateRelease> newestIosRelease(UpdateChannel channel) async {
  final preview = channel == UpdateChannel.pre;
  final decoded = await _getJson(
    Uri.https('api.github.com', '/repos/$iosUpdateRepository/releases', {
      'per_page': '100',
    }),
  );
  final candidates = <IosUpdateRelease>[];
  if (decoded is List) {
    for (final entry in decoded) {
      if (entry case {
        'draft': false,
        'tag_name': final String tag,
        'assets': final List<dynamic> assets,
      }) {
        final version = iosReleaseVersionOfTag(tag, preview: preview);
        if (version == null) continue;
        final names = {
          for (final asset in assets)
            if (asset is Map) asset['name'],
        };
        if (!names.contains(iosUpdateAssetName)) continue;
        // A release with no checksums file cannot be verified, so it is
        // not offered at all.
        if (!names.contains(iosUpdateChecksumsName(tag))) {
          continue;
        }
        candidates.add(
          IosUpdateRelease(
            tag: tag,
            version: version,
            build: iosReleaseBuildOfBody(entry['body'] as String?),
            notes: entry['body'] as String?,
            publishedAt: '${entry['published_at'] ?? ''}',
          ),
        );
      }
    }
  }
  if (candidates.isEmpty) {
    throw const FormatException('No iOS release in the list');
  }
  candidates.sort((a, b) {
    final byVersion = ReleaseVersion.tryParse(
      'v${b.version}',
    )!.comparePrecedence(ReleaseVersion.tryParse('v${a.version}')!);
    if (byVersion != 0) return byVersion;
    final byBuild = b.build.compareTo(a.build);
    if (byBuild != 0) return byBuild;
    return b.publishedAt.compareTo(a.publishedAt);
  });
  return candidates.first;
}

Future<IosUpdateRelease?> checkIosUpdate(
  UpdateChannel channel, {
  required String installedVersion,
  required int installedBuild,
}) async {
  final release = await newestIosRelease(channel);
  final remote = ReleaseVersion.tryParse('v${release.version}');
  final installed = ReleaseVersion.tryParse(installedVersion);
  if (remote == null || installed == null) return null;
  final newer =
      remote.comparePrecedence(installed) > 0 ||
      (remote.comparePrecedence(installed) == 0 &&
          release.build > installedBuild);
  return newer ? release : null;
}

Future<String> get _updateDirPath async =>
    join(await appPath.cacheDirPath, 'update');

Future<String> get iosUpdatePackagePath async =>
    join(await _updateDirPath, iosUpdateAssetName);

const _markerName = 'update.json';

Uri _releaseAssetUri(String tag, String name) => Uri.https(
  'github.com',
  '/$iosUpdateRepository/releases/download/$tag/$name',
);

/// Downloads over the one cached package. The release's checksums file
/// must name the IPA and match it; without one nothing is installed.
Future<String> downloadIosUpdatePackage(
  IosUpdateRelease release, {
  required IosUpdateDownload download,
  void Function(int received, int? total)? onProgress,
}) async {
  final directory = await _updateDirPath;
  await Directory(directory).create(recursive: true);
  final path = join(directory, iosUpdateAssetName);
  final partial = File('$path.part');
  final client = _githubClient();
  download._attach(client);
  try {
    final expected = await _expectedChecksum(client, release.tag, download);
    download._throwIfCancelled();
    final request = await client.getUrl(
      _releaseAssetUri(release.tag, iosUpdateAssetName),
    );
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException(
        'GitHub answered ${response.statusCode}',
        uri: _releaseAssetUri(release.tag, iosUpdateAssetName),
      );
    }
    final total = response.contentLength > 0 ? response.contentLength : null;
    var received = 0;
    var shown = 0;
    final sink = partial.openWrite();
    try {
      await for (final chunk in response) {
        download._throwIfCancelled();
        sink.add(chunk);
        received += chunk.length;
        final step = total != null ? total ~/ 100 : 1 << 20;
        if (received - shown >= step || received == total) {
          shown = received;
          onProgress?.call(received, total);
        }
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    download._throwIfCancelled();
    if (await _fileSha256(partial.path) != expected) {
      throw MessageException(currentAppLocalizations.updateNotVerified);
    }
    await partial.rename(path);
    await File(join(directory, _markerName)).writeAsStringAtomically(
      jsonEncode({
        'tag': release.tag,
        'version': release.version,
        'build': release.build,
        'path': path,
      }),
    );
    return path;
  } catch (_) {
    await partial.safeDelete();
    rethrow;
  } finally {
    client.close();
  }
}

Future<String> _expectedChecksum(
  HttpClient client,
  String tag,
  IosUpdateDownload download,
) async {
  final name = iosUpdateChecksumsName(tag);
  try {
    final request = await client.getUrl(_releaseAssetUri(tag, name));
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw MessageException(currentAppLocalizations.updateNotVerified);
    }
    final sums = await response.transform(utf8.decoder).join();
    download._throwIfCancelled();
    final checksum = releaseChecksum(sums, iosUpdateAssetName);
    if (checksum == null) {
      throw MessageException(currentAppLocalizations.updateNotVerified);
    }
    return checksum;
  } on IosUpdateCancelled {
    rethrow;
  } on MessageException {
    rethrow;
  } catch (_) {
    throw MessageException(currentAppLocalizations.updateNotVerified);
  }
}

Future<String> _fileSha256(String path) async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
}

Future<({IosUpdateRelease release, String path})?>
restoreIosUpdatePackage() async {
  try {
    final directory = await _updateDirPath;
    final marker = File(join(directory, _markerName));
    if (!await marker.exists()) return null;
    final decoded = jsonDecode(await marker.readAsString());
    if (decoded case {
      'tag': final String tag,
      'version': final String version,
      'build': final int build,
      'path': final String path,
    } when await File(path).exists()) {
      return (
        release: IosUpdateRelease(
          tag: tag,
          version: version,
          build: build,
          notes: null,
          publishedAt: '',
        ),
        path: path,
      );
    }
  } catch (error) {
    commonPrint.log(
      'Restoring the downloaded update failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  }
  return null;
}

Future<void> discardIosUpdatePackage() async {
  final directory = await _updateDirPath;
  await File(join(directory, iosUpdateAssetName)).safeDelete();
  await File(join(directory, '$iosUpdateAssetName.part')).safeDelete();
  await File(join(directory, _markerName)).safeDelete();
}

const _updateChannel = MethodChannel('$packageName/update');

/// SideKite or Files installs from the share sheet; the app cannot.
Future<bool> shareUpdatePackage(String path) async {
  try {
    return await _updateChannel.invokeMethod<bool>('shareFile', {
          'path': path,
        }) ==
        true;
  } on PlatformException catch (error) {
    commonPrint.log(
      'Sharing the update package failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
    return false;
  } on MissingPluginException {
    return false;
  }
}

const _channelChosenKey = 'ios_update_channel_chosen';
const _channelDefaultedKey = 'ios_update_channel_defaulted';

/// Whether the channel was picked by hand in About. Until it is, the
/// channel follows the build: a preview build starts on pre and a
/// formal one on stable, whatever an earlier build or an imported
/// config left stored. Unreadable preferences count as chosen, so a
/// manual choice is never flipped on a guess.
Future<bool> iosUpdateChannelChosen() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_channelChosenKey) == true;
  } catch (_) {
    return true;
  }
}

Future<void> markIosUpdateChannelChosen() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_channelChosenKey, true);
  } catch (_) {}
}

/// The one-time default claim earlier builds recorded, kept only to
/// tell a manual switch back to stable from a default that never
/// landed.
Future<bool> iosUpdateChannelDefaultClaimed() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_channelDefaultedKey) == true;
  } catch (_) {
    return false;
  }
}
