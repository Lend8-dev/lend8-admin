// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:Admin
// SPDX-License-Identifier: Apache-2.0

// Lend8:Admin shell - sidebar navigation and hash routing.
//
// The console is a rendering host: every service page is defined by the
// owning Lend8 service and painted through the shared Sentin8SduiPage
// (DESIGN.md §2). Hash routes address `#/{service}/{page}`, e.g.
// `#/lend8-mortgages/mortgages`. The sidebar carries the tenant brand and the
// signed-in operator menu.

import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../app_context.dart';
import '../auth_provider.dart';
import '../sdui/sdui_page.dart';
import '../theme.dart';
import 'settings_page.dart';

/// The Lend8 operator shell.
class Lend8Shell extends StatefulWidget {
  /// Build the shell.
  const Lend8Shell({super.key});

  @override
  State<Lend8Shell> createState() => _Lend8ShellState();
}

class _Lend8ShellState extends State<Lend8Shell> {
  String _route = '/';
  bool _railCollapsed = false;

  @override
  void initState() {
    super.initState();
    final hash = web.window.location.hash;
    final route = hash.replaceFirst('#', '');
    _route = route.isEmpty ? _Lend8Nav.defaultRoute : route;
    web.window.addEventListener(
      'hashchange',
      ((web.Event event) {
        final next = web.window.location.hash.replaceFirst('#', '');
        if (next.isNotEmpty && next != _route) {
          setState(() {
            _route = next;
          });
        }
      }).toJS,
    );
  }

  void _navigate(String route) {
    final target = route.isEmpty ? _Lend8Nav.defaultRoute : route;
    web.window.history.replaceState(null, '', '#$target');
    setState(() {
      _route = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appContext = Lend8ContextProvider.of(context);
    final auth = appContext?.auth;
    final isSignedIn = auth?.state.isSignedIn ?? false;
    final runtime = appContext?.runtimeContext;
    final appName = (runtime?.appName.isNotEmpty ?? false)
        ? runtime!.appName
        : 'Lend8:Admin';
    final displayName = runtime?.displayName ?? appName;
    final logoUrl = runtime?.brandLogoUrl ?? '';

    if (appContext == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!isSignedIn) {
      return _SignInPage(
        auth: auth,
        displayName: displayName,
        logoUrl: logoUrl,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _railCollapsed ? 72 : 260,
            child: _Sidebar(
              route: _route,
              onNavigate: _navigate,
              appName: appName,
              logoUrl: logoUrl,
              auth: auth,
              collapsed: _railCollapsed,
              onToggleRail: () => setState(() {
                _railCollapsed = !_railCollapsed;
              }),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _PageContent(route: _route, onNavigate: _navigate)),
        ],
      ),
    );
  }
}

class _SignInPage extends StatelessWidget {
  final BffAuthProvider? auth;
  final String displayName;
  final String logoUrl;

  const _SignInPage({
    required this.auth,
    required this.displayName,
    required this.logoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlassPanel(
          child: Padding(
            padding: const EdgeInsets.all(Sentin8Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoUrl.isNotEmpty)
                  Image.network(
                    logoUrl,
                    height: 96,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.account_balance,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                else
                  Icon(
                    Icons.account_balance,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                const SizedBox(height: Sentin8Spacing.lg),
                Text(displayName, style: Sentin8Text.headlineLarge),
                const SizedBox(height: Sentin8Spacing.sm),
                const Text('Staff access only', style: Sentin8Text.bodyMedium),
                const SizedBox(height: Sentin8Spacing.xl),
                FilledButton.icon(
                  onPressed: () => auth?.signInWithAuth(),
                  icon: const Icon(Icons.login),
                  label: const Text('Staff Sign In'),
                ),
                const SizedBox(height: Sentin8Spacing.md),
                const Text(
                  'Staff access only - single sign-on',
                  style: Sentin8Text.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One navigation entry: a service section (with pages) or a single page.
class _NavItem {
  final String label;
  final IconData icon;
  final String route;
  final List<_NavItem>? children;

  const _NavItem(this.label, this.icon, this.route, {this.children});
}

/// The published page tree of the Lend8 services.
///
/// The labels and routes mirror what each service publishes through `admin_ui`
/// in its registration; `GET /v1/admin/ui/{page}` serves the definition
/// itself, so the app carries no page definition. The page list is compiled
/// here because the application BFF deliberately blocks the `sys` discovery
/// service; a page appears in the console the moment its registration
/// publishes it.
class _Lend8Nav {
  /// Landing route for the console.
  static const String defaultRoute = '/lend8-mortgages/overview';

  /// The service sections in sidebar order.
  static const List<_NavItem> items = [
    _NavItem(
      'Mortgages',
      Icons.account_balance,
      '/lend8-mortgages',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-mortgages/overview'),
        _NavItem('Mortgages', Icons.list, '/lend8-mortgages/mortgages'),
        _NavItem(
          'New mortgage',
          Icons.add_home_work,
          '/lend8-mortgages/mortgages/new',
        ),
        _NavItem('Settings', Icons.settings, '/lend8-mortgages/settings'),
      ],
    ),
    _NavItem(
      'Criteria',
      Icons.rule,
      '/lend8-criteria',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-criteria/overview'),
        _NavItem('Criteria', Icons.rule, '/lend8-criteria/criteria'),
        _NavItem(
          'New criterion',
          Icons.add_task,
          '/lend8-criteria/criteria/new',
        ),
        _NavItem('Settings', Icons.settings, '/lend8-criteria/settings'),
      ],
    ),
    _NavItem(
      'Offers',
      Icons.handshake,
      '/lend8-offers',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-offers/overview'),
        _NavItem('Offers', Icons.handshake, '/lend8-offers/offers'),
        _NavItem('New offer', Icons.add_card, '/lend8-offers/offers/new'),
        _NavItem('Settings', Icons.settings, '/lend8-offers/settings'),
      ],
    ),
    _NavItem(
      'Amendments',
      Icons.edit_document,
      '/lend8-amendments',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-amendments/overview'),
        _NavItem('Amendments', Icons.edit_document, '/lend8-amendments/amendments'),
        _NavItem(
          'New amendment',
          Icons.add_comment,
          '/lend8-amendments/amendments/new',
        ),
        _NavItem('Settings', Icons.settings, '/lend8-amendments/settings'),
      ],
    ),
    _NavItem(
      'Messaging',
      Icons.forum,
      '/lend8-messaging',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-messaging/overview'),
        _NavItem('Messages', Icons.forum, '/lend8-messaging/messages'),
        _NavItem('New message', Icons.add_comment, '/lend8-messaging/messages/new'),
        _NavItem('Settings', Icons.settings, '/lend8-messaging/settings'),
      ],
    ),
    _NavItem(
      'Sharing',
      Icons.share,
      '/lend8-sharing',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-sharing/overview'),
        _NavItem('Shares', Icons.share, '/lend8-sharing/shares'),
        _NavItem('New share', Icons.add_link, '/lend8-sharing/shares/new'),
        _NavItem('Settings', Icons.settings, '/lend8-sharing/settings'),
      ],
    ),
    _NavItem(
      'Accounts',
      Icons.people,
      '/lend8-accounts',
      children: [
        _NavItem('Overview', Icons.dashboard, '/lend8-accounts/overview'),
        _NavItem('Persons', Icons.person, '/lend8-accounts/persons'),
        _NavItem('New person', Icons.person_add, '/lend8-accounts/persons/new'),
        _NavItem('Licences', Icons.badge, '/lend8-accounts/licences'),
        _NavItem(
          'New licence',
          Icons.add_moderator,
          '/lend8-accounts/licences/new',
        ),
        _NavItem('Settings', Icons.settings, '/lend8-accounts/settings'),
      ],
    ),
    _NavItem('Settings', Icons.settings, '/settings'),
  ];
}

class _Sidebar extends StatelessWidget {
  final String route;
  final void Function(String) onNavigate;
  final String appName;
  final String logoUrl;
  final BffAuthProvider? auth;
  final bool collapsed;
  final VoidCallback onToggleRail;

  const _Sidebar({
    required this.route,
    required this.onNavigate,
    required this.appName,
    required this.logoUrl,
    required this.auth,
    required this.collapsed,
    required this.onToggleRail,
  });

  @override
  Widget build(BuildContext context) {
    final rail = Theme.of(context).colorScheme.surface;
    if (collapsed) {
      return Material(
        color: rail,
        child: Column(
          children: [
            SidebarBrand(
              logoUrl: logoUrl,
              appName: appName,
              fallbackIcon: Icons.account_balance,
              collapsed: true,
              onToggle: onToggleRail,
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.sm),
                children: [
                  for (final item in _Lend8Nav.items)
                    _SimpleNavItem(
                      item: item,
                      route: route,
                      onNavigate: onNavigate,
                      collapsed: true,
                      sectionActive: route.startsWith(item.route),
                    ),
                ],
              ),
            ),
            if (auth != null) ...[
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.xs),
                child: UserMenu(auth: auth!, collapsed: true),
              ),
            ],
          ],
        ),
      );
    }
    return Material(
      color: rail,
      child: Column(
        children: [
          SidebarBrand(
            logoUrl: logoUrl,
            appName: appName,
            fallbackIcon: Icons.account_balance,
            onToggle: onToggleRail,
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: Sentin8Spacing.lg),
              children: [
                for (final item in _Lend8Nav.items)
                  if (item.children != null)
                    _ExpansionNavItem(
                      item: item,
                      route: route,
                      onNavigate: onNavigate,
                    )
                  else
                    _SimpleNavItem(
                      item: item,
                      route: route,
                      onNavigate: onNavigate,
                    ),
              ],
            ),
          ),
          const Divider(),
          if (auth != null) UserMenu(auth: auth!),
        ],
      ),
    );
  }
}

class _SimpleNavItem extends StatelessWidget {
  final _NavItem item;
  final String route;
  final void Function(String) onNavigate;
  final bool collapsed;
  final bool sectionActive;

  const _SimpleNavItem({
    required this.item,
    required this.route,
    required this.onNavigate,
    this.collapsed = false,
    this.sectionActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final selected = route == item.route || sectionActive;
    if (collapsed) {
      return Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Center(
          child: IconButton(
            icon: Icon(
              item.icon,
              size: 22,
              color: selected ? Theme.of(context).colorScheme.primary : null,
            ),
            tooltip: item.label,
            onPressed: () => onNavigate(item.route),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: ListTile(
        leading: Icon(
          item.icon,
          size: 20,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: selected,
        onTap: () => onNavigate(item.route),
      ),
    );
  }
}

class _ExpansionNavItem extends StatefulWidget {
  final _NavItem item;
  final String route;
  final void Function(String) onNavigate;

  const _ExpansionNavItem({
    required this.item,
    required this.route,
    required this.onNavigate,
  });

  @override
  State<_ExpansionNavItem> createState() => _ExpansionNavItemState();
}

class _ExpansionNavItemState extends State<_ExpansionNavItem> {
  bool? _expanded;

  @override
  Widget build(BuildContext context) {
    final expanded = _expanded ?? widget.route.startsWith(widget.item.route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(widget.item.icon, size: 20),
                const SizedBox(width: 12),
                Text(widget.item.label, style: Sentin8Text.bodyMedium),
                const Spacer(),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          for (final child in widget.item.children!)
            Semantics(
              button: true,
              selected: widget.route == child.route,
              label: child.label,
              child: InkWell(
                onTap: () => widget.onNavigate(child.route),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 56,
                    right: 16,
                    top: 8,
                    bottom: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(child.icon, size: 16),
                      const SizedBox(width: 8),
                      Text(child.label, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _PageContent extends StatelessWidget {
  final String route;
  final void Function(String) onNavigate;

  const _PageContent({required this.route, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    if (route == '/settings' || route == '/') {
      return const SettingsPage();
    }
    // The route is `/{service}/{page}`; the first segment is the service
    // proxy subdomain and the rest is the admin page route the service
    // publishes.
    final trimmed = route.replaceFirst('/', '');
    final slash = trimmed.indexOf('/');
    if (slash <= 0) {
      return const Center(child: Text('Page not found'));
    }
    final service = trimmed.substring(0, slash);
    var page = trimmed.substring(slash + 1);
    Map<String, dynamic>? extraProps;
    if (page.contains('?')) {
      final uri = Uri.parse(page);
      page = uri.path;
      for (final entry in uri.queryParameters.entries) {
        extraProps ??= <String, dynamic>{};
        extraProps[entry.key] = entry.value;
      }
    }
    return Lend8SduiPage(
      service: service,
      page: page,
      onNavigate: onNavigate,
      extraProps: extraProps,
    );
  }
}
