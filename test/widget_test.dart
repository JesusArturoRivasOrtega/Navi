import 'package:flutter_test/flutter_test.dart';

import 'package:navi/core/theme/app_theme.dart';

void main() {
  test('AppTheme expone una configuracion base valida', () {
    final theme = AppTheme.lightTheme;

    expect(theme.colorScheme.primary.toARGB32(), isNonZero);
    expect(theme.scaffoldBackgroundColor, isNotNull);
  });
}
