import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'corpus_loader.dart';
import 'deepgram_client.dart';
import 'transcription_scorer.dart';
import 'voice_bench_config.dart';

const missingCorpusHelp =
    'Corpus introuvable sur le téléphone. Copiez tool/voice_bench/corpus '
    '(adb push vers Téléchargements) puis appuyez sur Choisir le dossier. '
    'La clé Deepgram se passe uniquement avec --dart-define=DEEPGRAM_API_KEY=…';

class VoiceBenchState extends Equatable {
  const VoiceBenchState({
    this.loading = false,
    this.running = false,
    this.corpus,
    this.corpusDir,
    this.scores = const [],
    this.report,
    this.error,
    this.playingId,
  });

  final bool loading;
  final bool running;
  final VoiceBenchCorpus? corpus;
  final String? corpusDir;
  final List<PhraseScore> scores;
  final BenchReport? report;
  final String? error;
  final String? playingId;

  PhraseScore? scoreFor(String id) {
    for (final score in scores) {
      if (score.phrase.id == id) return score;
    }
    return null;
  }

  VoiceBenchState copyWith({
    bool? loading,
    bool? running,
    VoiceBenchCorpus? corpus,
    String? corpusDir,
    List<PhraseScore>? scores,
    BenchReport? report,
    String? error,
    bool clearError = false,
    String? playingId,
    bool clearPlaying = false,
  }) {
    return VoiceBenchState(
      loading: loading ?? this.loading,
      running: running ?? this.running,
      corpus: corpus ?? this.corpus,
      corpusDir: corpusDir ?? this.corpusDir,
      scores: scores ?? this.scores,
      report: report ?? this.report,
      error: clearError ? null : error ?? this.error,
      playingId: clearPlaying ? null : playingId ?? this.playingId,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    running,
    corpus,
    corpusDir,
    scores,
    report,
    error,
    playingId,
  ];
}

class VoiceBenchCubit extends Cubit<VoiceBenchState> {
  VoiceBenchCubit({DeepgramClient? client})
    : _injectedClient = client,
      super(const VoiceBenchState());

  final DeepgramClient? _injectedClient;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final dir = await _firstExistingCorpusDir();
    if (dir == null) {
      emit(state.copyWith(loading: false, error: missingCorpusHelp));
      return;
    }
    _emitCorpus(dir);
  }

  Future<void> pickCorpusDir() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Dossier du corpus (phrases.json et audio/)',
    );
    if (path == null) return;
    final phrases = VoiceBenchCorpus.phrasesFileIn(Directory(path));
    if (phrases == null) {
      emit(state.copyWith(error: missingCorpusHelp));
      return;
    }
    _emitCorpus(phrases.parent);
  }

  void _emitCorpus(Directory dir) {
    try {
      final phrases = File(p.join(dir.path, 'phrases.json'));
      final corpus = VoiceBenchCorpus.load(phrases);
      emit(
        state.copyWith(
          loading: false,
          corpus: corpus,
          corpusDir: dir.path,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<Directory?> _firstExistingCorpusDir() async {
    final candidates = <Directory>[Directory('tool/voice_bench/corpus')];
    try {
      final docs = await getApplicationDocumentsDirectory();
      candidates.add(Directory(p.join(docs.path, 'voice_bench', 'corpus')));
    } catch (_) {
      // Tests ou plateforme sans path_provider.
    }
    for (final dir in candidates) {
      if (VoiceBenchCorpus.phrasesFileIn(dir) != null) return dir;
    }
    return null;
  }

  File audioFile(String id) {
    final dir = state.corpusDir ?? 'tool/voice_bench/corpus';
    return File(p.join(dir, 'audio', '$id.mp3'));
  }

  Future<void> runAll() async {
    final corpus = state.corpus;
    if (corpus == null) return;
    final key = deepgramKeyFromDefine;
    if (key.isEmpty) {
      emit(
        state.copyWith(
          error:
              'DEEPGRAM_API_KEY manquante. Relancez avec --dart-define=DEEPGRAM_API_KEY=…',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        running: true,
        scores: const [],
        report: null,
        clearError: true,
      ),
    );
    final client = _injectedClient ?? DeepgramClient(apiKey: key);
    final scorer = TranscriptionScorer(corpus.parser());
    final scores = <PhraseScore>[];
    try {
      for (final phrase in corpus.phrases) {
        final file = audioFile(phrase.id);
        if (!file.existsSync()) {
          throw StateError(
            'Audio manquant: ${file.path}. Copiez le dossier audio/ à côté de phrases.json.',
          );
        }
        final transcript = await client.transcribe(
          file.readAsBytesSync(),
          keyterms: corpus.keyterms,
        );
        scores.add(scorer.score(phrase: phrase, transcript: transcript));
        emit(state.copyWith(scores: List.of(scores)));
      }
      emit(
        state.copyWith(
          running: false,
          report: scorer.report(scores),
          scores: scores,
        ),
      );
    } catch (e) {
      emit(state.copyWith(running: false, scores: scores, error: e.toString()));
    } finally {
      if (_injectedClient == null) client.close();
    }
  }
}
