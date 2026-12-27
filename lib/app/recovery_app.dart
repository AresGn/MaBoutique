import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/l10n/app_localizations.dart';
import '../core/voice/lecteur.dart';
import '../core/voice/phrases.dart';
import '../core/widgets/haut_parleur.dart';
import '../data/backup/backup_service.dart';
import 'theme/app_theme.dart';

/// Affiché à la place de l'application quand elle ne peut pas démarrer
/// (base illisible, par exemple). Permet de restaurer une sauvegarde.
class RecoveryApp extends StatefulWidget {
  const RecoveryApp({super.key, required this.error, this.lecteur});

  final Object error;
  final Lecteur? lecteur;

  @override
  State<RecoveryApp> createState() => _RecoveryAppState();
}

class _RecoveryAppState extends State<RecoveryApp> {
  late final Lecteur _lecteur = widget.lecteur ?? LecteurTts();
  final _backupPassword = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _backupPassword.dispose();
    super.dispose();
  }

  Future<void> _restoreBackup() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    String message;
    try {
      await BackupService.stageRestore(File(path), _backupPassword.text);
      message = 'Sauvegarde prête. Fermez puis rouvrez l’application.';
    } catch (e) {
      message = e is BackupException && e.code == 'WRONG_PASSWORD'
          ? 'Mot de passe incorrect ou fichier abîmé.'
          : 'Ce fichier n’est pas une sauvegarde valide.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BoutonHautParleur(
                  lecteur: _lecteur,
                  // Le détail technique de l'erreur n'est pas lu.
                  texte: () => phrase([
                    'L’application ne peut pas s’ouvrir',
                    'Demandez à un proche de restaurer une sauvegarde',
                    _message,
                  ]),
                ),
              ),
              const Icon(Icons.error_outline, size: 96, color: AppColors.rouge),
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'L’application ne peut pas s’ouvrir.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('${widget.error}', textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xl),
              TextField(
                controller: _backupPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe de la sauvegarde'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: _busy ? null : _restoreBackup,
                icon: const Icon(Icons.restore),
                label: const Text('Restaurer une sauvegarde'),
              ),
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_message!, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
