import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';

class AppShellPage extends StatelessWidget {
  const AppShellPage({
    super.key,
    required this.currentPath,
    required this.child,
  });

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <_Tab>[
      _Tab('/pos', Icons.point_of_sale, l10n.tr('pos')),
      _Tab('/invoices', Icons.receipt_long_outlined, l10n.tr('invoices')),
      _Tab('/products', Icons.inventory_2_outlined, l10n.tr('products')),
      _Tab('/reports', Icons.assessment_outlined, l10n.tr('reports')),
      _Tab('/settings', Icons.settings_outlined, l10n.tr('settings')),
    ];

    var currentIndex = 0;
    for (var i = 0; i < tabs.length; i++) {
      if (currentPath.startsWith(tabs[i].path)) {
        currentIndex = i;
        break;
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: [
          for (final tab in tabs) NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
        onDestinationSelected: (index) {
          if (index == currentIndex) return;
          context.go(tabs[index].path);
        },
      ),
    );
  }
}

class _Tab {
  const _Tab(this.path, this.icon, this.label);

  final String path;
  final IconData icon;
  final String label;
}
