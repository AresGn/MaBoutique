import 'package:go_router/go_router.dart';

import '../../debug/voice_bench/voice_bench_config.dart';
import '../../debug/voice_bench/voice_bench_page.dart';
import '../../features/backup/presentation/pages/backup_page.dart';
import '../../features/invoices/presentation/pages/invoice_detail_page.dart';
import '../../features/invoices/presentation/pages/invoices_page.dart';
import '../../features/pos/presentation/pages/pos_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/shell/presentation/pages/app_shell_page.dart';
import '../app_dependencies.dart';

/// Pas de connexion ni de rôles : l'application s'ouvre directement.
/// L'accueil à gros boutons du PRD arrive avec E0-S2.
class AppRouter {
  AppRouter(this.dependencies)
      : router = GoRouter(
          navigatorKey: dependencies.rootNavigatorKey,
          initialLocation: '/pos',
          routes: [
            ShellRoute(
              builder: (context, state, child) {
                return AppShellPage(currentPath: state.uri.path, child: child);
              },
              routes: [
                GoRoute(
                  path: '/pos',
                  builder: (context, state) => const PosPage(),
                ),
                GoRoute(
                  path: '/invoices',
                  builder: (context, state) => const InvoicesPage(),
                  routes: [
                    GoRoute(
                      path: 'invoice/:id',
                      builder: (context, state) {
                        final id = int.tryParse(state.pathParameters['id'] ?? '');
                        return InvoiceDetailPage(saleId: id ?? 0);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: '/products',
                  builder: (context, state) => const ProductsPage(),
                ),
                GoRoute(
                  path: '/reports',
                  builder: (context, state) => const ReportsPage(),
                  routes: [
                    GoRoute(
                      path: 'invoice/:id',
                      builder: (context, state) {
                        final id = int.tryParse(state.pathParameters['id'] ?? '');
                        return InvoiceDetailPage(saleId: id ?? 0);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsPage(),
                  routes: [
                    GoRoute(
                      path: 'backup',
                      builder: (context, state) => const BackupPage(),
                    ),
                    if (voiceBenchEnabled)
                      GoRoute(
                        path: 'voice-bench',
                        builder: (context, state) => const VoiceBenchPage(),
                      ),
                  ],
                ),
              ],
            ),
          ],
        );

  final AppDependencies dependencies;
  final GoRouter router;
}
