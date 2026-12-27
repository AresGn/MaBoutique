import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../data/backup/backup_service.dart';
import '../../../../core/widgets/etat_visuel.dart';

/// Sauvegarde protégée par mot de passe et restauration (E7-S2 la complétera
/// avec les photos et les audios).
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  bool _busy = false;
  String? _message;
  bool _isError = false;
  bool _restoreStaged = false;

  String _describe(Object e) {
    if (e is BackupException) {
      switch (e.code) {
        case 'SHORT_PASSWORD':
          return 'Le mot de passe doit avoir au moins 6 caractères.';
        case 'WRONG_PASSWORD':
          return 'Mot de passe incorrect ou fichier abîmé.';
        case 'NOT_A_BACKUP':
          return 'Ce fichier n’est pas une sauvegarde valide.';
      }
    }
    return e.toString();
  }

  Future<String?> _askPassword({required bool confirm}) async {
    final first = TextEditingController();
    final second = TextEditingController();
    String? error;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Mot de passe de la sauvegarde'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: first,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),
              if (confirm)
                TextField(
                  controller: second,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Encore une fois'),
                ),
              if (confirm)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    'Gardez-le bien : sans lui, la sauvegarde ne peut pas être restaurée.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ),
              if (error != null) ErreurTexte(error!),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
            FilledButton(
              onPressed: () {
                if (first.text.length < 6 && confirm) {
                  setLocal(() => error = 'Au moins 6 caractères');
                  return;
                }
                if (confirm && first.text != second.text) {
                  setLocal(() => error = 'Les deux ne sont pas pareils');
                  return;
                }
                Navigator.of(ctx).pop(first.text);
              },
              child: const Text('Continuer'),
            ),
          ],
        ),
      ),
    );
    first.dispose();
    second.dispose();
    return result;
  }

  Future<void> _backup() async {
    final service = AppScope.of(context).backupService;
    final password = await _askPassword(confirm: true);
    if (password == null || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final file = await service.createBackup(password);
      await service.shareBackup(file);
      setState(() {
        _isError = false;
        _message = 'Sauvegarde prête.';
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _message = _describe(e);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null || !mounted) return;
    final password = await _askPassword(confirm: false);
    if (password == null || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurer la sauvegarde ?'),
        content: const Text('Toutes les données actuelles seront remplacées. La restauration se fait à la prochaine ouverture de l’application.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Restaurer')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await BackupService.stageRestore(File(path), password);
      setState(() {
        _isError = false;
        _restoreStaged = true;
        _message = 'C’est prêt. Fermez puis rouvrez l’application pour terminer.';
      });
    } catch (e) {
      setState(() {
        _isError = true;
        _message = _describe(e);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LectureEcran(
      texte: () => phrase(['Sauvegarde', _message]),
      child: Scaffold(
      appBar: AppBar(title: const Text('Sauvegarde')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sauvegarde', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Un fichier avec tous les produits, ventes et réglages, protégé par un mot de passe. Envoyez-le hors du téléphone (WhatsApp, e-mail). Il se restaure sur n’importe quel téléphone.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: _busy ? null : _backup,
                        icon: const Icon(Icons.backup_outlined),
                        label: const Text('Créer une sauvegarde'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _restore,
                        icon: const Icon(Icons.restore),
                        label: const Text('Restaurer une sauvegarde'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_busy) ...[
            const SizedBox(height: AppSpacing.md),
            const LinearProgressIndicator(),
          ],
          if (_message != null) ...[
            const SizedBox(height: AppSpacing.md),
            if (_isError)
              ErreurTexte(_message!)
            else
              Text(
                _message!,
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
          ],
          if (_restoreStaged) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: () => SystemNavigator.pop(),
              child: const Text('Fermer l’application'),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
