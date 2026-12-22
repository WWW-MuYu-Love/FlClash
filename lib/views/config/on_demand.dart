import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/wifi_ssid.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class OnDemandView extends ConsumerStatefulWidget {
  const OnDemandView({
    super.key,
    this.isAndroid,
    this.isMacOS,
    this.isWindows,
    this.isIOS,
  });

  final bool? isAndroid;
  final bool? isMacOS;
  final bool? isWindows;
  final bool? isIOS;

  @override
  ConsumerState createState() => _OnDemandViewState();
}

class _OnDemandViewState extends ConsumerState<OnDemandView>
    with UniqueKeyStateMixin {
  static const _authorizeButtonPadding = 12.0;
  static const _minAuthorizeButtonWidth = 80.0;

  bool get _isAndroid => widget.isAndroid ?? system.isAndroid;

  bool get _isMacOS => widget.isMacOS ?? system.isMacOS;

  bool get _isWindows => widget.isWindows ?? system.isWindows;

  bool get _isIOS => widget.isIOS ?? system.isIOS;

  final _domainSelectionKey = uniqueId;

  bool get _needsLocationPermission =>
      _isAndroid || _isMacOS || _isWindows || _isIOS;

  void _handlePermanentlyDeniedLocationPermission() {
    if (_isMacOS) {
      final appLocalizations = context.appLocalizations;
      dialogs.showAlert(
        title: appLocalizations.locationPermissionRequired,
        message: TextSpan(
          style: AppTextStyle.subheadline.of(context),
          text: appLocalizations.locationPermissionGuide(appName),
        ),
      );
    } else if (_isAndroid || _isIOS) {
      unawaited(ref.read(systemActionProvider.notifier).openAppSettings());
    } else if (_isWindows) {
      unawaited(_promptLocationSettings());
    }
  }

  Future<void> _promptLocationSettings() async {
    final appLocalizations = context.appLocalizations;
    final systemAction = ref.read(systemActionProvider.notifier);
    final needGo = await dialogs.showMessage(
      title: appLocalizations.locationPermissionRequired,
      message: TextSpan(text: appLocalizations.locationPermissionDeniedMessage),
      confirmText: appLocalizations.go,
    );
    if (needGo != true) {
      return;
    }
    if (_isWindows) {
      unawaited(launchUrl(Uri.parse('ms-settings:privacy-location')));
    } else {
      unawaited(systemAction.openAppSettings());
    }
  }

  Future<void> _handleRequestLocationPermission() async {
    final permission = ref.read(locationPermissionsProvider);
    if (permission == WifiSsidPermission.granted) {
      return;
    }
    if (permission == WifiSsidPermission.permanentlyDenied) {
      _handlePermanentlyDeniedLocationPermission();
      return;
    }
    final WifiSsidPermission? res;
    try {
      res = await ref.read(locationPermissionsProvider.notifier).request();
    } on PlatformException catch (e) {
      commonPrint.log('requestPermission error $e', logLevel: LogLevel.warning);
      return;
    }
    if (res == null || !mounted) {
      return;
    }
    switch (res) {
      case WifiSsidPermission.granted:
        return;
      case WifiSsidPermission.permanentlyDenied:
        _handlePermanentlyDeniedLocationPermission();
        return;
      case WifiSsidPermission.denied:
        await _promptLocationSettings();
    }
  }

  void _handleRequestIgnoreBatteryOptimization() {
    if (ref.read(batteryOptimizationIgnoredProvider).value == true) {
      return;
    }
    unawaited(ref.read(batteryOptimizationIgnoredProvider.notifier).request());
  }

  Future<void> _handleAddOrUpdate([String? ssid]) async {
    final ssids = ref.read(excludeSSIDsProvider);
    final appLocalizations = context.appLocalizations;
    final newSSID = await dialogs.showCommonDialog<String>(
      child: InputDialog(
        title: ssid == null
            ? appLocalizations.addSsid
            : appLocalizations.editSsid,
        value: ssid ?? '',
        maxLength: 32,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip('SSID').trim();
          }
          if (ssids.contains(value) && ssid != value) {
            return appLocalizations.existsTip('SSID').trim();
          }
          return null;
        },
      ),
    );
    if (newSSID == null || ssid == newSSID) {
      return;
    }
    ref.read(excludeSSIDsProvider.notifier).update((state) {
      final newSSIDS = state.toSet();
      if (ssid != null) {
        newSSIDS.remove(ssid);
      }
      return [...newSSIDS, newSSID];
    });
  }

  void _handleReorder(int oldIndex, newIndex) {
    ref.read(excludeSSIDsProvider.notifier).update((value) {
      return value.copyAndReorder(oldIndex, newIndex);
    });
  }

  Widget _buildItem({
    required String ssid,
    required int index,
    required int length,
    required bool isSelected,
    required bool isEditing,
  }) {
    final position = ItemPosition.get(index, length);
    return ReorderDragStartListener(
      key: ValueKey(ssid),
      index: index,
      child: Padding(
        padding: context.listInsets.page(),
        child: ItemPositionProvider(
          position: position,
          child: SelectedDecorationListItem(
            isEditing: isEditing,
            title: TooltipText(
              text: Text(ssid, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            isSelected: isSelected,
            onSelected: () {
              ref.read(itemsProvider(key).notifier).update((state) {
                final newState = Set<String>.from(state)..addOrRemove(ssid);
                return newState;
              });
            },
            onPressed: () {
              _handleAddOrUpdate(ssid);
            },
          ),
        ),
      ),
    );
  }

  void _handleSelectAll() {
    final excludeSSIDs = ref.read(excludeSSIDsProvider).toSet();
    ref.read(itemsProvider(key).notifier).update((selected) {
      return selected.containsAll(excludeSSIDs) ? {} : excludeSSIDs;
    });
  }

  void _handleDelete() {
    final selectedItems = ref.read(itemsProvider(key));
    ref.read(excludeSSIDsProvider.notifier).update((excludeSSIDs) {
      return excludeSSIDs
          .where((item) => !selectedItems.contains(item))
          .toList();
    });
    ref.read(itemsProvider(key).notifier).value = {};
  }

  List<OnDemandDomainRule> get _domainRules =>
      ref.read(vpnSettingProvider).iosOnDemandDomainRules;

  void _saveDomainRules(List<OnDemandDomainRule> rules) {
    ref
        .read(vpnSettingProvider.notifier)
        .update((state) => state.copyWith(iosOnDemandDomainRules: rules));
  }

  Future<void> _handleAddOrUpdateDomainRule([OnDemandDomainRule? rule]) async {
    final res = await showFormSheet<OnDemandDomainRule>(
      context: context,
      builder: (_) => _DomainRuleForm(
        rule: rule,
        reservedDomains: {
          for (final item in _domainRules)
            if (item.domain != rule?.domain) item.domain,
        },
      ),
    );
    if (res == null || !mounted) {
      return;
    }
    final rules = _domainRules;
    _saveDomainRules(
      rule == null
          ? [...rules, res]
          : [
              for (final item in rules)
                item.domain == rule.domain ? res : item,
            ],
    );
  }

  void _handleSelectAllDomainRules() {
    final domains = _domainRules.map((rule) => rule.domain).toSet();
    ref.read(itemsProvider(_domainSelectionKey).notifier).update((selected) {
      return selected.containsAll(domains) ? {} : domains;
    });
  }

  void _handleDeleteDomainRules() {
    final selectedItems = ref.read(itemsProvider(_domainSelectionKey));
    _saveDomainRules(
      _domainRules
          .where((rule) => !selectedItems.contains(rule.domain))
          .toList(),
    );
    ref.read(itemsProvider(_domainSelectionKey).notifier).value = {};
  }

  Widget _buildAuthorizeButton({
    required bool authorized,
    required VoidCallback onPressed,
  }) {
    final appLocalizations = context.appLocalizations;
    return MinFilledButtonTheme(
      child: ElasticButton(
        child: FilledButton(
          style: ButtonStyle.from(
            backgroundColor: authorized ? null : context.colorScheme.errorFill,
            foregroundColor: authorized
                ? null
                : context.colorScheme.onErrorFill,
            padding: const EdgeInsets.symmetric(
              horizontal: _authorizeButtonPadding,
            ),
            minimumSize: const Size(_minAuthorizeButtonWidth, 40),
          ),
          onPressed: onPressed,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: Opacity(
                  opacity: 0,
                  child: Text(
                    authorized
                        ? appLocalizations.tapToAuthorize
                        : appLocalizations.authorized,
                  ),
                ),
              ),
              Text(
                authorized
                    ? appLocalizations.authorized
                    : appLocalizations.tapToAuthorize,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrerequisiteItem({
    required String title,
    required Widget action,
  }) {
    return DecorationListItem(title: TooltipLabel(title), trailing: action);
  }

  Widget _buildBatteryOptimizationItem() {
    final appLocalizations = context.appLocalizations;
    final ignored = ref.watch(batteryOptimizationIgnoredProvider);
    final isLoading = ignored.isLoading;
    return _buildPrerequisiteItem(
      title: appLocalizations.ignoreBatteryOptimization,
      action: Stack(
        alignment: Alignment.centerRight,
        children: [
          Visibility(
            visible: !isLoading,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _buildAuthorizeButton(
              authorized: ignored.value ?? false,
              onPressed: _handleRequestIgnoreBatteryOptimization,
            ),
          ),
          if (isLoading) const ActivityIndicator(size: 24),
        ],
      ),
    );
  }

  Widget _buildLocationPermissionItem() {
    final appLocalizations = context.appLocalizations;
    final granted = ref.watch(
      locationPermissionsProvider.select(
        (state) => state == WifiSsidPermission.granted,
      ),
    );
    return _buildPrerequisiteItem(
      title: appLocalizations.locationPermission,
      action: _buildAuthorizeButton(
        authorized: granted,
        onPressed: _handleRequestLocationPermission,
      ),
    );
  }

  Widget _buildPrerequisites() {
    final appLocalizations = context.appLocalizations;
    return generateSection(
      title: appLocalizations.prerequisites,
      items: [
        if (_isAndroid) _buildBatteryOptimizationItem(),
        if (_needsLocationPermission) _buildLocationPermissionItem(),
      ],
      footer: _needsLocationPermission && !_isIOS
          ? appLocalizations.locationPermissionDesc
          : null,
    );
  }

  Widget _buildExcludeSsidsHeader() {
    final appLocalizations = context.appLocalizations;
    final hasSelection = ref.watch(itemsProvider(key)).isNotEmpty;
    return ListHeader(
      title: appLocalizations.excludeSsids,
      actions: [
        if (hasSelection) ...[
          IconButtonData(
            glyph: AppGlyphs.delete,
            tooltip: appLocalizations.delete,
            onPressed: _handleDelete,
          ),
          IconButtonData(
            glyph: AppGlyphs.selectAll,
            tooltip: appLocalizations.selectAll,
            onPressed: _handleSelectAll,
          ),
        ] else
          IconButtonData(
            glyph: AppGlyphs.addCircle,
            tooltip: appLocalizations.add,
            onPressed: _handleAddOrUpdate,
          ),
      ],
    );
  }

  Widget _buildExcludeSsidsList(
    List<String> excludeSSIDs,
    Set<dynamic> selectedItems,
  ) {
    if (excludeSSIDs.isEmpty) {
      return SliverPadding(
        padding: context.listInsets.page().copyWith(top: 12),
        sliver: SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 24),
            child: NullStatus(
              label: context.appLocalizations.ssidsEmpty,
              illustration: NullStatusIllustration.wifi,
            ),
          ),
        ),
      );
    }
    Widget itemAt(int index) => _buildItem(
      isEditing: selectedItems.isNotEmpty,
      ssid: excludeSSIDs[index],
      index: index,
      isSelected: selectedItems.contains(excludeSSIDs[index]),
      length: excludeSSIDs.length,
    );
    return SliverPadding(
      padding: const EdgeInsets.only(top: 12),
      sliver: SliverPrismReorderableList(
        itemBuilder: (_, index) => itemAt(index),
        proxyDecorator: (child, index, animation) =>
            commonProxyDecorator(itemAt(index), index, animation),
        itemCount: excludeSSIDs.length,
        onReorderItem: _handleReorder,
      ),
    );
  }

  Widget _buildInterfaceRules() {
    final appLocalizations = context.appLocalizations;
    return generateSection(
      title: appLocalizations.onDemandInterfaceRules,
      items: [
        ConfigOptionsItem<OnDemandInterfaceAction>(
          title: (l) => l.onDemandWifi,
          selector: vpnSettingProvider.select(
            (state) => state.iosOnDemandWifiAction,
          ),
          options: OnDemandInterfaceAction.values,
          textBuilder: (action) => action.label,
          onChanged: (ref, value) => ref
              .read(vpnSettingProvider.notifier)
              .update(
                (state) => state.copyWith(iosOnDemandWifiAction: value),
              ),
        ),
        ConfigOptionsItem<OnDemandInterfaceAction>(
          title: (l) => l.onDemandCellular,
          selector: vpnSettingProvider.select(
            (state) => state.iosOnDemandCellularAction,
          ),
          options: OnDemandInterfaceAction.values,
          textBuilder: (action) => action.label,
          onChanged: (ref, value) => ref
              .read(vpnSettingProvider.notifier)
              .update(
                (state) => state.copyWith(iosOnDemandCellularAction: value),
              ),
        ),
      ],
      footer: appLocalizations.onDemandInterfaceRulesDesc,
    );
  }

  Widget _buildDomainRulesHeader() {
    final appLocalizations = context.appLocalizations;
    final hasSelection =
        ref.watch(itemsProvider(_domainSelectionKey)).isNotEmpty;
    return ListHeader(
      title: appLocalizations.onDemandDomainRules,
      actions: [
        if (hasSelection) ...[
          IconButtonData(
            glyph: AppGlyphs.delete,
            tooltip: appLocalizations.delete,
            onPressed: _handleDeleteDomainRules,
          ),
          IconButtonData(
            glyph: AppGlyphs.selectAll,
            tooltip: appLocalizations.selectAll,
            onPressed: _handleSelectAllDomainRules,
          ),
        ] else
          IconButtonData(
            glyph: AppGlyphs.addCircle,
            tooltip: appLocalizations.add,
            onPressed: _handleAddOrUpdateDomainRule,
          ),
      ],
    );
  }

  Widget _buildDomainRulesList(
    List<OnDemandDomainRule> rules,
    Set<dynamic> selectedItems,
  ) {
    if (rules.isEmpty) {
      return SliverPadding(
        padding: context.listInsets.page().copyWith(top: 12),
        sliver: SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 24),
            child: NullStatus(
              label: context.appLocalizations.onDemandDomainRulesEmpty,
              illustration: NullStatusIllustration.wifi,
            ),
          ),
        ),
      );
    }
    Widget itemAt(int index) {
      final rule = rules[index];
      return ReorderDragStartListener(
        key: ValueKey(rule.domain),
        index: index,
        child: Padding(
          padding: context.listInsets.page(),
          child: ItemPositionProvider(
            position: ItemPosition.get(index, rules.length),
            child: SelectedDecorationListItem(
              isEditing: selectedItems.isNotEmpty,
              title: TooltipText(
                text: Text(
                  rule.domain,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              subtitle: Text(rule.action.label),
              isSelected: selectedItems.contains(rule.domain),
              onSelected: () {
                ref.read(itemsProvider(_domainSelectionKey).notifier).update((
                  state,
                ) {
                  final newState = Set<String>.from(state)
                    ..addOrRemove(rule.domain);
                  return newState;
                });
              },
              onPressed: () {
                _handleAddOrUpdateDomainRule(rule);
              },
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(top: 12),
      sliver: SliverPrismReorderableList(
        itemBuilder: (_, index) => itemAt(index),
        proxyDecorator: (child, index, animation) =>
            commonProxyDecorator(itemAt(index), index, animation),
        itemCount: rules.length,
        onReorderItem: (oldIndex, newIndex) {
          _saveDomainRules(rules.copyAndReorder(oldIndex, newIndex));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final excludeSSIDs = ref.watch(excludeSSIDsProvider);
    final selectedItems = ref.watch(itemsProvider(key));
    final domainRules = _isIOS
        ? ref.watch(
            vpnSettingProvider.select(
              (state) => state.iosOnDemandDomainRules,
            ),
          )
        : const <OnDemandDomainRule>[];
    final selectedDomainItems = ref.watch(itemsProvider(_domainSelectionKey));
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // One SliverSections for the page: its bar inset belongs at the
          // top once, not repeated mid-page or skipped by the first section.
          SliverSections(
            padded: false,
            slivers: [
              if (_isAndroid || _needsLocationPermission)
                SliverPadding(
                  padding: context.listInsets.page(),
                  sliver: SliverToBoxAdapter(child: _buildPrerequisites()),
                ),
              SliverPadding(
                padding: context.listInsets.page(),
                sliver: SliverToBoxAdapter(child: _buildExcludeSsidsHeader()),
              ),
              _buildExcludeSsidsList(excludeSSIDs, selectedItems),
              if (_isIOS) ...[
                SliverPadding(
                  padding: context.listInsets.page(),
                  sliver: SliverToBoxAdapter(child: _buildInterfaceRules()),
                ),
                SliverPadding(
                  padding: context.listInsets.page(),
                  sliver: SliverToBoxAdapter(
                    child: _buildDomainRulesHeader(),
                  ),
                ),
                _buildDomainRulesList(domainRules, selectedDomainItems),
              ],
              SliverPadding(
                padding: context.listInsets.page().copyWith(
                  bottom: 16 + context.bottomInset,
                ),
                sliver: SliverToBoxAdapter(
                  child: ListFooter(
                    text: _isIOS
                        ? '${context.appLocalizations.onDemandIosDesc}\n'
                              '${context.appLocalizations.onDemandDomainRulesDesc}'
                        : context.appLocalizations.excludeSsidsDesc,
                    last: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      title: context.appLocalizations.onDemand,
    );
  }
}

class _DomainRuleForm extends StatefulWidget {
  final OnDemandDomainRule? rule;
  final Set<String> reservedDomains;

  const _DomainRuleForm({required this.rule, required this.reservedDomains});

  @override
  State<_DomainRuleForm> createState() => _DomainRuleFormState();
}

class _DomainRuleFormState extends State<_DomainRuleForm> {
  late final TextEditingController _domainController;
  late OnDemandDomainAction _action;
  bool _attempted = false;

  @override
  void initState() {
    super.initState();
    _domainController = TextEditingController(text: widget.rule?.domain);
    _action = widget.rule?.action ?? OnDemandDomainAction.connectIfNeeded;
  }

  @override
  void dispose() {
    _domainController.dispose();
    super.dispose();
  }

  String get _domain => normalizeOnDemandDomain(_domainController.text);

  String? _issue() {
    final appLocalizations = context.appLocalizations;
    if (_domain.isEmpty) {
      return appLocalizations.emptyTip(appLocalizations.domain).trim();
    }
    if (!isValidOnDemandDomain(_domain)) {
      return appLocalizations.invalidHostContent;
    }
    if (widget.reservedDomains.contains(_domain)) {
      return appLocalizations.existsTip(appLocalizations.domain).trim();
    }
    return null;
  }

  void _handleSubmit() {
    if (_issue() != null) {
      setState(() {
        _attempted = true;
      });
      return;
    }
    Navigator.of(
      context,
    ).pop(OnDemandDomainRule(domain: _domain, action: _action));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final issue = _attempted ? _issue() : null;
    return FormPage(
      title: widget.rule == null
          ? appLocalizations.addDomainRule
          : appLocalizations.editDomainRule,
      onSave: _handleSubmit,
      error: issue,
      children: [
        generateSection(
          items: [
            FormRow(
              title: appLocalizations.domain,
              invalid: issue != null,
              trailing: FormRowTextField(
                controller: _domainController,
                autofocus: widget.rule == null,
                hintText: 'example.com',
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_attempted) {
                    setState(() {});
                  }
                },
                onFieldSubmitted: (_) => _handleSubmit(),
              ),
            ),
            ListItem<OnDemandDomainAction>.options(
              title: Text(appLocalizations.action),
              options: OnDemandDomainAction.values,
              value: _action,
              textBuilder: (action) => action.label,
              onChanged: (action) {
                setState(() {
                  _action = action;
                });
              },
            ),
          ],
          footer: appLocalizations.onDemandDomainRulesDesc,
        ),
      ],
    );
  }
}
