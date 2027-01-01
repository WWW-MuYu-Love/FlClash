part of '../action.dart';

enum UpdateCheckOutcome {
  settled,

  /// The person asked while an update was downloading or downloaded.
  downloading,
}

@Riverpod(keepAlive: true)
class UpdateAction extends _$UpdateAction {
  /// Whether the person asked for the check under way; null without one.
  bool? _askedByUser;
  bool _isAsking = false;

  /// iOS updates run here, not in the host: the package it downloads is
  /// shared to SideKite or Files, which no host command can present.
  IosUpdateDownload? _iosDownload;
  String? _iosReadyPath;
  Future<void>? _iosSettled;

  @protected
  PermissionsApi? get permissions => systemPermissions;

  @override
  void build() {}

  AppUpdateState get _state => ref.read(appUpdateStateProvider);

  /// Checks, or has a question about an update open.
  bool get isBusy => _askedByUser != null || _isAsking;

  /// Shows what becomes of updates, of one from before this app started too.
  void follow() {
    if (system.isIOS) {
      // A package from before this start is restored before the ready
      // banner is followed, so restoring it does not announce it again.
      unawaited(_settleIos().whenComplete(_follow));
    } else {
      _follow();
    }
  }

  void _follow() {
    ref.listen(appUpdatesProvider.select((update) => update.failure), (
      previous,
      failure,
    ) {
      if (previous == null && failure != null) {
        unawaited(_showFailure(failure));
      }
    }, fireImmediately: true);
    ref.listen(appUpdateStateProvider, (previous, state) {
      if (state is AppUpdateStateReady && previous is! AppUpdateStateReady) {
        dialogs.showBanner(
          system.isIOS
              ? currentAppLocalizations.updateReadyShareTip
              : currentAppLocalizations.updateReadyTip,
          level: BannerLevel.success,
          onTap: () => unawaited(install()),
        );
      }
    });
  }

  /// Puts the update channel on this build's default until it is
  /// picked by hand, and restores a downloaded package, so About can
  /// share it again.
  Future<void> _settleIos() {
    return _iosSettled ??= () async {
      if (!await iosUpdateChannelChosen()) {
        final settings = ref.read(appSettingProvider);
        if (settings.updateChannel != platformDefaultUpdateChannel) {
          // Before the choice was recorded, a claimed preview default
          // followed by stable on an install in use was a manual
          // switch back; record it and keep it. A claim whose flip
          // never landed left the disclaimer unaccepted, and an
          // imported config never claimed at all: both take the
          // build's default here.
          if (platformDefaultUpdateChannel == UpdateChannel.pre &&
              settings.acceptedDisclaimerVersion != 0 &&
              await iosUpdateChannelDefaultClaimed()) {
            await markIosUpdateChannelChosen();
          } else {
            ref
                .read(appSettingProvider.notifier)
                .update(
                  (state) => state.copyWith(
                    updateChannel: platformDefaultUpdateChannel,
                  ),
                );
          }
        }
      }
      final restored = await restoreIosUpdatePackage();
      if (restored != null) {
        _iosReadyPath = restored.path;
        _setIosState(AppUpdateStateReady(tag: restored.release.tag));
      } else if (_state is AppUpdateStateIdle) {
        _setIosState(const AppUpdateStateIdle());
      }
    }();
  }

  /// The dashboard and About follow the host's update topic; on iOS this
  /// action is what moves it, installable because sharing installs.
  void _setIosState(AppUpdateState state) {
    ref.read(appUpdatesProvider.notifier).value = AppUpdate(
      installable: true,
      state: state,
    );
  }

  /// The only way in: whatever is already going on answers it, so there is
  /// never a second request, prompt or download.
  Future<UpdateCheckOutcome> checkUpdate({bool user = false}) async {
    if (system.isIOS) {
      return _checkIosUpdate(user: user);
    }
    if (isBusy) {
      if (_askedByUser == false) {
        _askedByUser = user;
      }
      return UpdateCheckOutcome.settled;
    }
    if (_state case AppUpdateStateDownloading() || AppUpdateStateReady()) {
      return user ? UpdateCheckOutcome.downloading : UpdateCheckOutcome.settled;
    }
    if (!ref.read(hostFeaturesProvider).contains(HostFeature.selfUpdate) ||
        !user && !ref.read(appSettingProvider).autoCheckUpdate) {
      return UpdateCheckOutcome.settled;
    }
    final found = await _check(
      user: user,
      installed: installedReleaseVersion(
        globalState.packageInfo.version,
      ).toString(),
      title: currentAppLocalizations.checkUpdate,
    );
    switch (found) {
      case (UpdateFoundRelease(:final tag, :final notes), :final user):
        await _prompt(tag, notes, user: user);
      case (UpdateFoundNothing(), user: true):
        unawaited(
          dialogs.showAlert(
            title: currentAppLocalizations.checkUpdate,
            message: TextSpan(text: currentAppLocalizations.checkUpdateError),
          ),
        );
      case (UpdateFoundDownloaded(), user: true):
        return UpdateCheckOutcome.downloading;
      case _:
    }
    return UpdateCheckOutcome.settled;
  }

  Future<UpdateCheckOutcome> _checkIosUpdate({required bool user}) async {
    if (isBusy) {
      if (_askedByUser == false) {
        _askedByUser = user;
      }
      return UpdateCheckOutcome.settled;
    }
    _askedByUser = user;
    await _settleIos();
    if (_state case AppUpdateStateDownloading() || AppUpdateStateReady()) {
      _askedByUser = null;
      return user ? UpdateCheckOutcome.downloading : UpdateCheckOutcome.settled;
    }
    if (!ref.read(hostFeaturesProvider).contains(HostFeature.selfUpdate) ||
        !_askedByUser! && !ref.read(appSettingProvider).autoCheckUpdate) {
      _askedByUser = null;
      return UpdateCheckOutcome.settled;
    }
    _setIosState(const AppUpdateStateChecking());
    final IosUpdateRelease? release;
    final bool asked;
    try {
      release = await checkIosUpdate(
        ref.read(appSettingProvider).updateChannel,
        installedVersion: globalState.packageInfo.version,
        installedBuild: int.tryParse(globalState.packageInfo.buildNumber) ?? 0,
      );
      asked = _askedByUser!;
    } catch (error) {
      commonPrint.log(
        'The update check failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (_askedByUser!) {
        unawaited(
          dialogs.showAlert(
            title: currentAppLocalizations.checkUpdate,
            message: TextSpan(
              text: userFacingErrorMessage(error, currentAppLocalizations),
            ),
          ),
        );
      }
      return UpdateCheckOutcome.settled;
    } finally {
      _askedByUser = null;
      if (_state is AppUpdateStateChecking) {
        _setIosState(const AppUpdateStateIdle());
      }
    }
    if (release == null) {
      if (asked) {
        unawaited(
          dialogs.showAlert(
            title: currentAppLocalizations.checkUpdate,
            message: TextSpan(text: currentAppLocalizations.checkUpdateError),
          ),
        );
      }
      return UpdateCheckOutcome.settled;
    }
    await _promptIos(release, user: asked);
    return UpdateCheckOutcome.settled;
  }

  Future<void> _promptIos(
    IosUpdateRelease release, {
    required bool user,
  }) async {
    final accepted = await _hold(
      () => _askUpdate(
        label: release.label,
        entries: _releaseEntries(release.notes),
        confirmText: currentAppLocalizations.downloadUpdatePackage,
        cancelText: user ? null : currentAppLocalizations.noLongerRemind,
      ),
    );
    if (accepted == true) {
      unawaited(_downloadIos(release));
    } else if (!user && accepted == false) {
      ref
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(autoCheckUpdate: false));
    }
  }

  Future<void> _downloadIos(IosUpdateRelease release) async {
    final download = IosUpdateDownload();
    _iosDownload = download;
    _setIosState(AppUpdateStateDownloading(tag: release.tag, received: 0));
    dialogs.showBanner(currentAppLocalizations.updateDownloadStarted);
    try {
      final path = await downloadIosUpdatePackage(
        release,
        download: download,
        onProgress: (received, total) {
          if (_iosDownload == download) {
            _setIosState(
              AppUpdateStateDownloading(
                tag: release.tag,
                received: received,
                total: total,
              ),
            );
          }
        },
      );
      _iosReadyPath = path;
      _setIosState(AppUpdateStateReady(tag: release.tag));
      // Straight to the share sheet: SideKite or Files takes it from
      // there. The banner and the About page can share it again.
      unawaited(install());
    } catch (error) {
      _setIosState(const AppUpdateStateIdle());
      await discardIosUpdatePackage();
      if (error is IosUpdateCancelled || download.isCancelled) {
        return;
      }
      commonPrint.log(
        'Update download failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      await _showIosUpdateFailure(
        release,
        userFacingErrorMessage(error, currentAppLocalizations),
      );
    } finally {
      if (identical(_iosDownload, download)) {
        _iosDownload = null;
      }
    }
  }

  Future<void> _showIosUpdateFailure(
    IosUpdateRelease release,
    String message,
  ) async {
    final res = await _ask(
      title: currentAppLocalizations.updateFailed,
      message: TextSpan(text: message),
      confirmText: currentAppLocalizations.downloadUpdatePackage,
    );
    if (res == true) {
      unawaited(_downloadIos(release));
    }
  }

  /// Null where it failed, which a person who asked is told under [title].
  /// They may ask while it runs, so `user` is only known at its end.
  Future<(UpdateFound, {bool user})?> _check({
    required bool user,
    required String title,
    String? installed,
  }) async {
    _askedByUser = user;
    try {
      final found = await host.client.checkUpdate(installed: installed);
      return (found, user: _askedByUser!);
    } catch (error) {
      commonPrint.log(
        'The update check failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (_askedByUser!) {
        unawaited(
          dialogs.showAlert(
            title: title,
            message: TextSpan(
              text: userFacingErrorMessage(error, currentAppLocalizations),
            ),
          ),
        );
      }
      return null;
    } finally {
      _askedByUser = null;
    }
  }

  Future<void> _prompt(String tag, String? notes, {required bool user}) async {
    final installable = ref.read(appUpdatesProvider).installable;
    final accepted = await _hold(
      () => _askUpdate(
        label: tag,
        entries: _releaseEntries(notes),
        confirmText: installable
            ? currentAppLocalizations.update
            : currentAppLocalizations.goDownload,
        cancelText: user ? null : currentAppLocalizations.noLongerRemind,
      ),
    );
    if (accepted == true) {
      if (installable) {
        unawaited(_download(tag));
      } else {
        unawaited(openReleasePage(tag));
      }
    } else if (!user && accepted == false) {
      ref
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(autoCheckUpdate: false));
    }
  }

  Future<T> _hold<T>(Future<T> Function() ask) async {
    _isAsking = true;
    try {
      return await ask();
    } finally {
      _isAsking = false;
    }
  }

  /// Downloads the latest release for this build even when it is not newer.
  Future<void> testDownload() async {
    if (system.isIOS) {
      if (isBusy || _state is! AppUpdateStateIdle) return;
      _askedByUser = true;
      _setIosState(const AppUpdateStateChecking());
      try {
        final release = await newestIosRelease(
          ref.read(appSettingProvider).updateChannel,
        );
        _setIosState(const AppUpdateStateIdle());
        unawaited(_downloadIos(release));
      } catch (error) {
        commonPrint.log(
          'update download test failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
        unawaited(
          dialogs.showAlert(
            title: currentAppLocalizations.updateDownloadTest,
            message: TextSpan(
              text: userFacingErrorMessage(error, currentAppLocalizations),
            ),
          ),
        );
      } finally {
        _askedByUser = null;
        if (_state is AppUpdateStateChecking) {
          _setIosState(const AppUpdateStateIdle());
        }
      }
      return;
    }
    if (isBusy || _state is! AppUpdateStateIdle) return;
    final found = await _check(
      user: true,
      title: currentAppLocalizations.updateDownloadTest,
    );
    if (found case (UpdateFoundRelease(:final tag, notes: _), user: _)) {
      unawaited(_download(tag));
    }
  }

  List<String> _releaseEntries(String? body) {
    final version = parseReleaseChangelog(body);
    if (version == null) return parseReleaseBody(body);
    return [
      for (final group in version.visibleGroups)
        for (final entry in group.entries) entry.text,
    ];
  }

  String get _currentVersionLabel => updateCurrentVersionLabel(
    version: globalState.packageInfo.version,
    build: int.tryParse(globalState.packageInfo.buildNumber) ?? 0,
  );

  /// The update prompt: version, current build, and the release notes
  /// folded to five lines behind a more-content toggle.
  Future<bool?> _askUpdate({
    required String label,
    required List<String> entries,
    required String confirmText,
    String? cancelText,
  }) {
    var expanded = false;
    return dialogs.showCommonDialog<bool>(
      child: StatefulBuilder(
        builder: (context, setState) {
          final appLocalizations = context.appLocalizations;
          final shown = expanded ? entries : entries.take(5).toList();
          return AlertDialog(
            title: appLocalizations.discoverNewVersion,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelText ?? appLocalizations.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmText),
              ),
            ],
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyle.title2.of(context)),
                  const SizedBox(height: 4),
                  Text(
                    _currentVersionLabel,
                    style: AppTextStyle.subheadline.of(context).copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (entries.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final entry in shown)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• $entry',
                          style: AppTextStyle.subheadline.of(context),
                        ),
                      ),
                    if (entries.length > 5)
                      TextButton(
                        onPressed: () => setState(() => expanded = !expanded),
                        child: Text(
                          expanded
                              ? appLocalizations.showLess
                              : appLocalizations.showMore,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _download(String tag) async {
    dialogs.showBanner(currentAppLocalizations.updateDownloadStarted);
    try {
      await host.client.downloadUpdate(tag);
    } catch (error) {
      commonPrint.log(
        'The update download did not start: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      await _showUpdateFailure(tag, switch (error) {
        CoreMethodException(kind: 'conflict') =>
          currentAppLocalizations.updateDownloadFailed,
        _ => userFacingErrorMessage(error, currentAppLocalizations),
      });
    }
  }

  void cancelDownload() {
    if (system.isIOS) {
      _iosDownload?.cancel();
      return;
    }
    unawaited(_quietly(host.client.cancelUpdate()));
  }

  Future<void> discard() async {
    if (system.isIOS) {
      _iosReadyPath = null;
      _setIosState(const AppUpdateStateIdle());
      await discardIosUpdatePackage();
      return;
    }
    await _quietly(host.client.dismissUpdate());
  }

  /// What it did shows in the state, so where it did nothing that stays.
  Future<void> _quietly(Future<void> asked) async {
    try {
      await asked;
    } catch (error) {
      commonPrint.log(
        'The update did not change: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> install() async {
    final ready = _state;
    if (_isAsking || ready is! AppUpdateStateReady) return;
    if (system.isIOS) {
      final path = _iosReadyPath ?? await iosUpdatePackagePath;
      if (!await shareUpdatePackage(path)) {
        dialogs.showBanner(
          currentAppLocalizations.updateShareFailed,
          level: BannerLevel.error,
        );
      }
      return;
    }
    final UpdateInstall installed;
    try {
      // The installer's question would open behind this window.
      await windowPort?.yieldForeground();
      installed = await host.client.installUpdate(
        pid: system.isDesktop ? pid : null,
      );
    } catch (error) {
      _logInstallFailure(error);
      // Another call is at it, or the update is gone.
      if (error case CoreMethodException(kind: 'conflict')) return;
      return _showInstallFailure(ready.tag);
    }
    switch (installed) {
      case UpdateInstall.started:
        await ref.read(systemActionProvider.notifier).handleExit();
      case UpdateInstall.needsPermission:
        await _askForPermission(ready.tag);
      case UpdateInstall.notStarted:
        await _showInstallFailure(ready.tag);
      case UpdateInstall.stopped || UpdateInstall.settled:
    }
  }

  Future<void> _askForPermission(String tag) async {
    if (_isAsking) return;
    try {
      final open = await _hold(
        () => _ask(
          title: currentAppLocalizations.updateInstallPermissionRequired,
          message: TextSpan(
            text: currentAppLocalizations.updateInstallPermissionDesc,
          ),
          confirmText: currentAppLocalizations.openSettings,
        ),
      );
      if (open != true) return;
      if (await permissions!.openInstallSettings()) return;
    } catch (error) {
      _logInstallFailure(error);
    }
    await _showInstallFailure(tag);
  }

  void _logInstallFailure(Object error) {
    commonPrint.log(
      'Update install failed: ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
  }

  Future<void> _showFailure(AppUpdateFailure failure) async {
    final AppUpdateFailure(:tag, :error) = failure;
    if (error.code == 'update_file_missing') {
      unawaited(openReleasePage(tag));
      dialogs.showBanner(currentAppLocalizations.updateFileMissing);
    } else {
      await _showUpdateFailure(
        tag,
        userFacingErrorMessage(error, currentAppLocalizations),
      );
    }
    // Another download cleared it, and would be dropped itself.
    if (ref.read(appUpdatesProvider).failure != null) {
      await discard();
    }
  }

  Future<void> _showInstallFailure(String tag) =>
      _showUpdateFailure(tag, currentAppLocalizations.updateInstallFailed);

  Future<void> _showUpdateFailure(String tag, String message) async {
    final res = await _ask(
      title: currentAppLocalizations.updateFailed,
      message: TextSpan(text: message),
      confirmText: currentAppLocalizations.goDownload,
    );
    if (res == true) {
      unawaited(openReleasePage(tag));
    }
  }

  /// On a remote, opens on confirm: cancel on an automatic check stops checks.
  Future<bool?> _ask({
    required String title,
    required InlineSpan message,
    required String confirmText,
    String? cancelText,
  }) {
    return dialogs.showMessage(
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
      autofocusConfirm: true,
    );
  }
}
