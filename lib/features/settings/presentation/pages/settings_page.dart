import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/voice/lecture_ecran.dart';
import '../../../../core/voice/phrases.dart';
import '../../../../app/app_scope.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/state/app_cubit.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/confirmation.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../debug/donnees_simulees/chargeur.dart';
import '../../../../debug/donnees_simulees/donnees.dart';
import '../../../../debug/donnees_simulees/photo_factice.dart';
import '../../../../debug/voice_bench/voice_bench_config.dart';

/// Réglages de la boutique. Pas de TVA, de seconde devise, d'imprimante, de
/// comptes ni de synchronisation : hors version 1 (ADR 0001). Les montants
/// sont en FCFA.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _storeNameController;
  late final TextEditingController _storePhoneController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<AppCubit>().state.settings;
    _storeNameController = TextEditingController(text: settings.storeName);
    _storePhoneController = TextEditingController(text: settings.storePhone ?? '');
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storePhoneController.dispose();
    super.dispose();
  }

  /// En debug seulement : remplit une base vide avec des données inventées.
  Future<void> _chargerSimulees() async {
    final db = AppScope.of(context).database;
    final messager = ScaffoldMessenger.of(context);
    final oui = await confirmer(
      context,
      DemandeConfirmation(
        geste: Geste.donneesSimulees,
        lignes: [
          for (final p in produitsSimules)
            LigneConfirmation(nom: p.nom, quantite: p.stock, unite: p.unite),
        ],
      ),
    );
    if (!oui) return;
    String message;
    try {
      message = await chargerDonneesSimulees(db, photo: photoFactice)
          ? 'Données simulées chargées'
          : 'La base contient déjà des données : rien n’a été chargé';
    } catch (e) {
      message = 'Chargement impossible : $e';
    }
    messager.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<AppCubit, AppState>(
      builder: (context, state) {
        final settings = state.settings;
        return LectureEcran(
          texte: () => phrase([
            l10n.tr('settings'),
            settings.storeName,
            // Un numéro se lit chiffre par chiffre.
            settings.storePhone?.split('').join(' '),
          ]),
          child: Scaffold(
          appBar: AppBar(title: Text(l10n.tr('settings'))),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.tr('storeSettings'), style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(controller: _storeNameController, label: l10n.tr('storeName')),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        controller: _storePhoneController,
                        label: l10n.tr('storePhone'),
                        keyboardType: TextInputType.phone,
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.tr('allowNegativeStock')),
                        value: settings.allowNegativeStock,
                        onChanged: state.loading
                            ? null
                            : (value) => context
                                .read<AppCubit>()
                                .updateSettings(settings.copyWith(allowNegativeStock: value)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(l10n.tr('invoiceHistory')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/invoices'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l10n.tr('backup')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/backup'),
                ),
              ),
              if (voiceBenchEnabled) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.mic_none),
                    title: const Text('Banc d’essai voix'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/settings/voice-bench'),
                  ),
                ),
              ],
              if (kDebugMode) ...[
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.science_outlined),
                    title: const Text('Charger les données simulées'),
                    subtitle: const Text('Données inventées, sur une base vide'),
                    onTap: _chargerSimulees,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.tr('save'),
                onPressed: state.loading
                    ? null
                    : () async {
                        final name = _storeNameController.text.trim();
                        final phone = _storePhoneController.text.trim();
                        final updated = settings.copyWith(
                          storeName: name.isEmpty ? settings.storeName : name,
                          storePhone: phone,
                          clearStorePhone: phone.isEmpty,
                        );
                        await context.read<AppCubit>().updateSettings(updated);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.tr('saved'))),
                        );
                      },
              ),
              if (state.error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ErreurTexte(state.error!),
              ],
            ],
          ),
        ),
        );
      },
    );
  }
}
