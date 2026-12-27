import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/voice/lecture_ecran.dart';
import '../../app/theme/app_theme.dart';
import 'transcription_scorer.dart';
import 'voice_bench_cubit.dart';

class VoiceBenchPage extends StatelessWidget {
  const VoiceBenchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceBenchCubit()..load(),
      child: const _VoiceBenchView(),
    );
  }
}

class _VoiceBenchView extends StatefulWidget {
  const _VoiceBenchView();

  @override
  State<_VoiceBenchView> createState() => _VoiceBenchViewState();
}

class _VoiceBenchViewState extends State<_VoiceBenchView> {
  final _player = AudioPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(VoiceBenchCubit cubit, String id) async {
    final file = cubit.audioFile(id);
    if (!file.existsSync()) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Audio manquant : ${file.path}')));
      return;
    }
    await _player.stop();
    await _player.play(DeviceFileSource(file.path));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VoiceBenchCubit, VoiceBenchState>(
      builder: (context, state) {
        final cubit = context.read<VoiceBenchCubit>();
        return LectureEcran(
          texte: () => 'Banc d’essai voix.',
          child: Scaffold(
          appBar: AppBar(title: const Text('Banc d’essai voix')),
          body: state.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    if (state.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          state.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    if (state.corpusDir != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text('Dossier : ${state.corpusDir}'),
                      ),
                    if (state.corpus == null) ...[
                      OutlinedButton(
                        onPressed: state.running ? null : cubit.load,
                        child: const Text('Réessayer'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (state.report != null)
                      _ScoreHeader(report: state.report!),
                    FilledButton(
                      onPressed: state.running || state.corpus == null
                          ? null
                          : cubit.runAll,
                      child: Text(
                        state.running ? 'Transcription…' : 'Tout transcrire',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (state.corpus != null)
                      for (final phrase in state.corpus!.phrases)
                        _PhraseTile(
                          phrase: phrase,
                          score: state.scoreFor(phrase.id),
                          onPlay: () => _play(cubit, phrase.id),
                        ),
                  ],
                ),
        ),
        );
      },
    );
  }
}

class _ScoreHeader extends StatelessWidget {
  const _ScoreHeader({required this.report});

  final BenchReport report;

  @override
  Widget build(BuildContext context) {
    final pct = (report.understoodFirstTry * 100).toStringAsFixed(0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compris du premier coup : $pct %',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (report.understoodControl != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Contrôle (phrases neuves) : ${(report.understoodControl! * 100).toStringAsFixed(0)} %',
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            for (final entry in report.bySpeechType.entries)
              Text(
                '${entry.key} : ${(entry.value * 100).toStringAsFixed(0)} %',
              ),
          ],
        ),
      ),
    );
  }
}

class _PhraseTile extends StatelessWidget {
  const _PhraseTile({
    required this.phrase,
    required this.score,
    required this.onPlay,
  });

  final PhraseAttendue phrase;
  final PhraseScore? score;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final ok = score?.understood;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(phrase.id, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(width: AppSpacing.sm),
                Chip(
                  label: Text(phrase.speechType),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onPlay,
                  icon: const Icon(Icons.volume_up),
                ),
                if (ok != null)
                  Icon(
                    ok ? Icons.check_circle : Icons.cancel,
                    color: ok ? Colors.green : Colors.red,
                  ),
              ],
            ),
            Text('Prononcé : ${phrase.spoken}'),
            Text(
              'Attendu : ${phrase.expected.actionName}'
              '${phrase.expected.produit != null ? ', ${phrase.expected.produit}' : ''}'
              '${phrase.expected.quantite != null ? ', qté ${phrase.expected.quantite}' : ''}'
              '${phrase.expected.prix != null ? ', ${phrase.expected.prix} F' : ''}'
              '${phrase.expected.montant != null ? ', ${phrase.expected.montant} F' : ''}'
              '${phrase.expected.client != null ? ', ${phrase.expected.client}' : ''}'
              '${phrase.expected.quantiteManquante ? ', quantité à demander' : ''}',
            ),
            if (score != null) Text('Compris : ${score!.transcript}'),
          ],
        ),
      ),
    );
  }
}
