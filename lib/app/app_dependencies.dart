import 'package:flutter/material.dart';

import '../core/state/app_cubit.dart';
import '../data/backup/backup_service.dart';
import '../data/local/db/app_database.dart';
import '../data/local/seed/seed_data.dart';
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

  static Future<AppDependencies> create() async {
    final rootNavigatorKey = GlobalKey<NavigatorState>();
    final db = AppDatabase();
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
    );
  }

  Future<void> dispose() async {
    await appCubit.close();
    await database.close();
  }
}
