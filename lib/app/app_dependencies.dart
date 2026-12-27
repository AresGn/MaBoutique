import 'package:flutter/material.dart';

import '../core/voice/lecteur.dart';
import '../core/voice/lecture_ecran.dart';
import '../core/annulation/annulation_cubit.dart';
import '../core/reseau/reseau_cubit.dart';
import '../core/state/app_cubit.dart';
import '../data/backup/backup_service.dart';
import '../data/local/db/app_database.dart';
import '../data/local/seed/seed_data.dart';
import '../data/repositories/local_annulation_repository.dart';
import '../data/repositories/local_repositories.dart';
import '../domain/repositories/repositories.dart';

class AppDependencies {
  AppDependencies._({
    required this.rootNavigatorKey,
    required this.database,
    required this.settingsRepository,
    required this.productRepository,
    required this.salesRepository,
    required this.reportsRepository,
    required this.partyRepository,
    required this.backupService,
    required this.appCubit,
    required this.reseauCubit,
    required this.annulationCubit,
    required this.lecteur,
  });

  final GlobalKey<NavigatorState> rootNavigatorKey;
  final AppDatabase database;

  final SettingsRepository settingsRepository;
  final ProductRepository productRepository;
  final SalesRepository salesRepository;
  final ReportsRepository reportsRepository;
  final PartyRepository partyRepository;

  final BackupService backupService;

  final AppCubit appCubit;
  final ReseauCubit reseauCubit;
  final AnnulationCubit annulationCubit;
  final Lecteur lecteur;
  final Lectures lectures = Lectures();

  static Future<AppDependencies> create({
    AppDatabase? database,
    ReseauCubit? reseauCubit,
    Lecteur? lecteur,
  }) async {
    final rootNavigatorKey = GlobalKey<NavigatorState>();
    final db = database ?? AppDatabase();
    await SeedData(db).ensureSeeded();

    final settingsRepository = LocalSettingsRepository(db);
    final productRepository = LocalProductRepository(db);
    final salesRepository = LocalSalesRepository(db);
    final partyRepository = LocalPartyRepository(db);
    final reportsRepository = LocalReportsRepository(db, productRepository);
    final backupService = BackupService(db);
    final appCubit = AppCubit(settingsRepository: settingsRepository)..initialize();

    return AppDependencies._(
      rootNavigatorKey: rootNavigatorKey,
      database: db,
      settingsRepository: settingsRepository,
      productRepository: productRepository,
      salesRepository: salesRepository,
      reportsRepository: reportsRepository,
      partyRepository: partyRepository,
      backupService: backupService,
      appCubit: appCubit,
      reseauCubit: reseauCubit ?? ReseauCubit(),
      lecteur: lecteur ?? LecteurTts(),
      annulationCubit: AnnulationCubit(LocalAnnulationRepository(db, salesRepository)),
    );
  }

  Future<void> dispose() async {
    await lecteur.arreter();
    await appCubit.close();
    await reseauCubit.close();
    await annulationCubit.close();
    await database.close();
  }
}
