// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:Admin
// SPDX-License-Identifier: Apache-2.0

// Lend8:Admin SDUI page host - thin wrapper around the shared
// Sentin8SduiPage.
//
// The console carries zero compile-time knowledge of a service's admin pages:
// each Lend8 service publishes its page definitions at
// `GET /v1/admin/ui/{page}` and its data at `GET /v1/admin/{resource}`. This
// wrapper only resolves the BFF client for the service subdomain and maps
// admin-relative navigation back onto the app's hash routes.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../services.dart';

/// Renders one remote admin UI page for a Lend8 service.
class Lend8SduiPage extends StatelessWidget {
  /// The service subdomain (`lend8-accounts`, `lend8-mortgages`, ...).
  final String service;

  /// The admin page route published by the service.
  final String page;

  /// Navigates to another route within this service (admin-relative).
  final void Function(String route) onNavigate;

  /// Extra props merged into the form values (e.g. `?type=` query params).
  final Map<String, dynamic>? extraProps;

  /// Build the SDUI host for [service]/[page].
  const Lend8SduiPage({
    super.key,
    required this.service,
    required this.page,
    required this.onNavigate,
    this.extraProps,
  });

  @override
  Widget build(BuildContext context) {
    final appContext = Lend8ContextProvider.of(context);
    final services = appContext?.services;
    if (appContext == null || services == null) {
      return const Center(child: Text('Not initialized'));
    }
    final client = _clientFor(services, service);
    if (client == null) {
      return Center(child: Text('Unknown service: $service'));
    }
    return Sentin8SduiPage(
      key: ValueKey('$service/$page/${extraProps?['type'] ?? ''}'),
      service: service,
      page: page,
      bffClient: client,
      onNavigate: (route) => onNavigate('/$service/$route'),
      extraProps: extraProps,
    );
  }

  /// Resolve the BFF client for a service subdomain.
  static BffApiClient? _clientFor(Lend8Services services, String subdomain) {
    switch (subdomain) {
      case 'lend8-accounts':
        return services.accounts;
      case 'lend8-mortgages':
        return services.mortgages;
      case 'lend8-offers':
        return services.offers;
      case 'lend8-criteria':
        return services.criteria;
      case 'lend8-amendments':
        return services.amendments;
      case 'lend8-sharing':
        return services.sharing;
      case 'lend8-messaging':
        return services.messaging;
      default:
        return null;
    }
  }
}
