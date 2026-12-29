// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:Admin
// SPDX-License-Identifier: Apache-2.0

// Lend8:Admin settings page - tenant and app posture.
//
// Read-only view of the runtime context and the console posture (DESIGN.md
// §4). The tenant, environment and signing boundary are runtime data; nothing
// on this page changes them from the client. This is the only console page
// the app renders itself: every service page is defined by the owning service
// and painted through Sentin8SduiPage.

import 'package:flutter/material.dart';

import '../app_context.dart';
import '../theme.dart';

/// Tenant and app posture.
class SettingsPage extends StatelessWidget {
  /// Build the settings page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appContext = Lend8ContextProvider.of(context);
    final runtime = appContext?.runtimeContext;
    final auth = appContext?.auth;
    final scopes = auth?.state.scopes ?? const <String>[];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.xs),
          const Text(
            'The tenant this console serves and the operator posture derived '
            'from the runtime context and session.',
            style: Sentin8Text.labelSmall,
          ),
          const SizedBox(height: Sentin8Spacing.lg),
          GlassPanel(
            child: Padding(
              padding: const EdgeInsets.all(Sentin8Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('organization_id', runtime?.organizationId ?? '-'),
                  _row('environment_id', runtime?.environmentId ?? '-'),
                  _row('app_slug', runtime?.appSlug ?? '-'),
                  _row('hostname', runtime?.hostname ?? '-'),
                  _row('auth_domain', runtime?.authDomain ?? '-'),
                  _row('bff_domain', runtime?.bffBaseUrl ?? '-'),
                  _row('theme_mode', runtime?.themeMode ?? '-'),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sentin8Spacing.lg),
          const Text('Session scopes', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          GlassPanel(
            child: Padding(
              padding: const EdgeInsets.all(Sentin8Spacing.md),
              child: scopes.isEmpty
                  ? const Text(
                      'No scopes in the current session.',
                      style: Sentin8Text.bodyMedium,
                    )
                  : Wrap(
                      spacing: Sentin8Spacing.sm,
                      runSpacing: Sentin8Spacing.sm,
                      children: [
                        for (final scope in scopes) Chip(label: Text(scope)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sentin8Spacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 200,
            child: Text(key, style: Sentin8Text.labelSmall),
          ),
          // `Text` inside a `SelectionArea`: the value must be readable by
          // the semantics tree (the e2e console journey asserts the bound
          // tenant IS the provisioned one). `SelectableText` renders on the
          // canvas without publishing its text to semantics, so the row
          // showed a label with no value - for assistive tech and for the
          // operator trying to prove which tenant the console is bound to.
          Expanded(child: SelectionArea(child: Text(value))),
        ],
      ),
    );
  }
}
