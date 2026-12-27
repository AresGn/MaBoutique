import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/voice/lecteur.dart';

import '../../debug/voice_bench/voice_bench_config.dart';
import '../../debug/voice_bench/voice_bench_page.dart';
import '../../features/backup/presentation/pages/backup_page.dart';
import '../../features/credits/presentation/pages/credits_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/invoices/presentation/pages/invoice_detail_page.dart';
import '../../features/invoices/presentation/pages/invoices_page.dart';
import '../../features/pos/presentation/pages/pos_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/shell/presentation/pages/app_shell_page.dart';
import '../app_dependencies.dart';

/// Pas de connexion ni de rôles : l'application s'ouvre directement.
/// Chaque écran est un enfant de l'accueil : le retour du téléphone y ramène.
class AppRouter {
  AppRouter(this.dependencies)
      : router = GoRouter(
          navigatorKey: dependencies.rootNavigatorKey,
          initialLocation: '/',
          observers: [_TaireAuChangement(dependencies.lecteur)],
          routes: [
            ShellRoute(
              observers: [_TaireAuChangement(dependencies.lecteur)],
              builder: (context, state, child) {
                return AppShellPage(currentPath: state.uri.path, child: child);
              },
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, state) => const HomePage(),
                  routes: [
                    GoRoute(
                      path: 'pos',
                      builder: (context, state) => const PosPage(),
                    ),
                    GoRoute(
                      path: 'invoices',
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
                      path: 'products',
                      builder: (context, state) => const ProductsPage(),
                    ),
                    GoRoute(
                      path: 'credits',
                      builder: (context, state) => const CreditsPage(),
                    ),
                    GoRoute(
                      path: 'reports',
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
                      path: 'settings',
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
            ),
          ],
        );

  final AppDependencies dependencies;
  final GoRouter router;
}

/// Un écran ou une feuille s'ouvre ou se ferme : la voix de celui d'avant se
/// tait, même s'il reste monté dessous.
class _TaireAuChangement extends NavigatorObserver {
  _TaireAuChangement(this.lecteur);

  final Lecteur lecteur;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => lecteur.arreter();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => lecteur.arreter();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => lecteur.arreter();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => lecteur.arreter();
}
