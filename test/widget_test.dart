// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:Admin
// SPDX-License-Identifier: Apache-2.0

// Admin widget tests - the shared theme applies and the console brand renders.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentin8/sentin8.dart';

void main() {
  test('sentin8Theme builds a Material 3 theme', () {
    final theme = sentin8Theme();
    expect(theme.useMaterial3, isTrue);
  });

  testWidgets('GlassPanel renders its child under the sentin8 theme',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: sentin8Theme(),
        home: const Scaffold(body: GlassPanel(child: Text('Lend8'))),
      ),
    );
    expect(find.text('Lend8'), findsOneWidget);
  });
}
