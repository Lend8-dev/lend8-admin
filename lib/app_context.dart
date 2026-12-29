// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:Admin
// SPDX-License-Identifier: Apache-2.0

// Lend8:Admin app context - central runtime state.
//
// Holds the AppRuntimeContext, the BFF auth provider and the per-service
// clients, and provides them to the widget tree through an InheritedNotifier
// so the shell follows sign-in and sign-out without any polling.

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'auth_provider.dart';
import 'bootstrap.dart';
import 'services.dart';

/// Central app context tying runtime context, auth and services together.
class Lend8Context extends ChangeNotifier {
  /// Singleton instance for the one console window.
  static Lend8Context? instance;

  final AppRuntimeContext runtimeContext;
  final AuthProvider auth;
  final String correlationId;

  Lend8Context._({
    required this.runtimeContext,
    required this.auth,
    required this.correlationId,
  }) {
    Lend8Context.instance = this;
    auth.addListener(_onAuthChanged);
    _updateServices();
  }

  /// Create the app context after bootstrap.
  static Future<Lend8Context> create(AppRuntimeContext runtimeContext) async {
    final correlationId = generateCorrelationId(prefix: 'lend8-admin');
    final auth = AuthProvider(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      authDomain: runtimeContext.authDomain,
    );
    auth.onRedirect = (String url) {
      web.window.location.href = url;
    };
    await auth.init();
    return Lend8Context._(
      runtimeContext: runtimeContext,
      auth: auth,
      correlationId: correlationId,
    );
  }

  Lend8Services? _services;

  /// Typed per-service clients, rebuilt when the session changes.
  Lend8Services? get services => _services;

  void _onAuthChanged() {
    _updateServices();
    notifyListeners();
  }

  void _updateServices() {
    _services = Lend8Services(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      csrfToken: auth.csrfToken,
      correlationId: correlationId,
    );
  }

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    auth.dispose();
    Lend8Context.instance = null;
    super.dispose();
  }
}

/// Provides the [Lend8Context] to the widget tree.
class Lend8ContextProvider extends StatefulWidget {
  /// The resolved runtime context.
  final AppRuntimeContext runtimeContext;

  /// The subtree that reads the context.
  final Widget child;

  /// Build the provider around [child].
  const Lend8ContextProvider({
    super.key,
    required this.runtimeContext,
    required this.child,
  });

  /// Read the context from the nearest provider, or null outside one.
  static Lend8Context? of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<Lend8ContextInherited>();
    return inherited?.context;
  }

  @override
  State<Lend8ContextProvider> createState() => _Lend8ContextProviderState();
}

class _Lend8ContextProviderState extends State<Lend8ContextProvider> {
  Lend8Context? _context;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final created = await Lend8Context.create(widget.runtimeContext);
    if (mounted) {
      setState(() {
        _context = created;
      });
    }
  }

  @override
  void dispose() {
    _context?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_context == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Lend8ContextInherited(
      context: _context!,
      child: widget.child,
    );
  }
}

/// The inherited holder for [Lend8Context].
///
/// Extends [InheritedNotifier] so a descendant that reads the context through
/// `dependOnInheritedWidgetOfExactType` rebuilds whenever the auth session
/// changes - the shell follows sign-in and sign-out without any polling.
class Lend8ContextInherited extends InheritedNotifier<Lend8Context> {
  /// Wrap [child] with the app [context].
  const Lend8ContextInherited({
    super.key,
    required Lend8Context context,
    required super.child,
  }) : super(notifier: context);

  /// The app context value.
  Lend8Context get context => notifier!;
}
