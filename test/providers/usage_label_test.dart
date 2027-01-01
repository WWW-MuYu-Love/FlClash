import 'package:fl_clash/host/generated/host_api.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/usage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a label is shown trimmed', () {
    expect(usableLabel('Mail'), 'Mail');
    expect(usableLabel('  Mail  '), 'Mail');
  });

  test('a label with nothing to show is no label, so the package name '
      'stands', () {
    expect(usableLabel(''), isNull);
    expect(usableLabel(' \u3000\n'), isNull);
    expect(usableLabel(null), isNull);
  });

  test('the app itself ranks under its name, not its bundle id', () {
    final l = lookupAppLocalizations(const Locale('zh'));
    for (final id in ['love.muyu.flclash', 'com.follow.clash']) {
      expect(usageShownName(l, UsageDimension.app, id), 'FlClash');
    }
    expect(
      usageShownName(l, UsageDimension.domain, 'love.muyu.flclash'),
      'love.muyu.flclash',
    );
    expect(usageShownName(l, UsageDimension.app, ''), '其他应用');
    expect(usageShownName(l, UsageDimension.rule, ''), 'Match');
  });
}
