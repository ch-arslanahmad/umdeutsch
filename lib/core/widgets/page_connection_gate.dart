import 'dart:async';

import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:umdeutsch/core/theme/app_theme.dart';
import 'package:umdeutsch/core/widgets/page_recovery_view.dart';
import 'package:umdeutsch/l10n/app_localizations.dart';

/// Blocks ready local-data views when connectivity is lost without disposing
/// their drafts or scroll position. The player and Home already own recovery.
class PageConnectionGate extends StatefulWidget {
  const PageConnectionGate({super.key, required this.child});

  final Widget child;

  @override
  State<PageConnectionGate> createState() => _PageConnectionGateState();
}

class _PageConnectionGateState extends State<PageConnectionGate> {
  final _connection = InternetConnection();
  StreamSubscription<InternetStatus>? _subscription;
  bool? _online;
  bool _checking = false;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _subscription = _connection.onStatusChange.listen((status) {
      if (!mounted) return;
      _revision++;
      setState(() {
        _online = status == InternetStatus.connected;
        _checking = false;
      });
    });
    _check();
  }

  Future<void> _check() async {
    if (_checking) return;
    final revision = ++_revision;
    setState(() => _checking = true);
    var connected = false;
    try {
      connected = await _connection.hasInternetAccess;
    } catch (_) {
      // No assumed offline mode. Retry performs a fresh check.
    }
    if (!mounted || revision != _revision) return;
    setState(() {
      _online = connected;
      _checking = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return IndexedStack(
      index: _online == false ? 1 : 0,
      sizing: StackFit.expand,
      children: [
        AbsorbPointer(absorbing: _online == null, child: widget.child),
        PageRecoveryView(
          title: strings.homeOfflineTitle,
          description: strings.homeOfflineDescription,
          icon: const IconData(0xe4f2, fontFamily: 'PhosphorRegular'),
          iconColor: AppTheme.feedbackWarningEdge,
          retryLabel: strings.homeRetry,
          onRetry: _check,
          isRetrying: _checking,
        ),
      ],
    );
  }
}
