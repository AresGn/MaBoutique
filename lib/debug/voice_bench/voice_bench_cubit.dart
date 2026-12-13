import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'corpus_loader.dart';
import 'deepgram_client.dart';
import 'transcription_scorer.dart';
import 'voice_bench_config.dart';

class VoiceBenchState extends Equatable {
  const VoiceBenchState({
    this.loading = false,
    this.running = false,
    this.corpus,
    this.scores = const [],
    this.report,
    this.error,
    this.playingId,
  });

  final bool loading;
  final bool running;
  final VoiceBenchCorpus? corpus;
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
    try {
      final corpus = VoiceBenchCorpus.load();
      emit(state.copyWith(loading: false, corpus: corpus));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  File audioFile(String id) => File('tool/voice_bench/corpus/audio/$id.mp3');

  Future<void> runAll() async {
    final corpus = state.corpus;
    if (corpus == null) return;
    final key = _deepgramKey();
    if (key == null || key.isEmpty) {
      emit(
        state.copyWith(
          error:
              'DEEPGRAM_API_KEY manquante. --dart-define=DEEPGRAM_API_KEY=… ou fichier .env à la racine.',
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
            'Audio manquant: ${file.path}. Lancez tool/voice_bench/generate_audio.dart',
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

  String? _deepgramKey() {
    if (deepgramKeyFromDefine.isNotEmpty) return deepgramKeyFromDefine;
    try {
      final env = File('.env');
      if (!env.existsSync()) return null;
      for (final line in env.readAsLinesSync()) {
        final trimmed = line.trim();
        if (!trimmed.startsWith('DEEPGRAM_API_KEY=')) continue;
        return trimmed.substring('DEEPGRAM_API_KEY='.length).trim();
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
