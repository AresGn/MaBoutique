import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/voice/lecteur.dart';
import '../core/voice/lecture_ecran.dart';
import '../core/l10n/app_localizations.dart';
import '../core/state/app_cubit.dart';
import 'app_dependencies.dart';
import 'app_scope.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class MaBoutiqueRoot extends StatefulWidget {
  const MaBoutiqueRoot({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<MaBoutiqueRoot> createState() => _MaBoutiqueRootState();
}

class _MaBoutiqueRootState extends State<MaBoutiqueRoot> {
  late final AppRouter _appRouter = AppRouter(widget.dependencies);

  /// Écran verrouillé ou application quittée : la voix se tait.
  late final AppLifecycleListener _cycle;

  @override
  void initState() {
    super.initState();
    _cycle = AppLifecycleListener(onHide: widget.dependencies.lecteur.arreter);
  }

  @override
  void dispose() {
    _cycle.dispose();
    widget.dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: widget.dependencies,
      child: MultiBlocProvider(
        providers: [
          RepositoryProvider<Lecteur>.value(value: widget.dependencies.lecteur),
          RepositoryProvider<Lectures>.value(value: widget.dependencies.lectures),
          BlocProvider.value(value: widget.dependencies.appCubit),
          BlocProvider.value(value: widget.dependencies.reseauCubit),
          BlocProvider.value(value: widget.dependencies.annulationCubit),
        ],
        child: BlocBuilder<AppCubit, AppState>(
          builder: (context, state) {
            final locale = Locale(state.settings.language);
            return MaterialApp.router(
              onGenerateTitle: (context) => AppLocalizations.of(context).tr('appTitle'),
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: _appRouter.router,
            );
          },
        ),
      ),
    );
  }
}
