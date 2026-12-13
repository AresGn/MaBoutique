import '../../core/voice/commande_vocale.dart';

class PhraseAttendue {
  const PhraseAttendue({
    required this.id,
    required this.spoken,
    required this.voice,
    required this.speechType,
    required this.expected,
  });

  final String id;
  final String spoken;
  final String voice;
  final String speechType;
  final CommandeVocale expected;
}

class PhraseScore {
  const PhraseScore({
    required this.phrase,
    required this.transcript,
    required this.parsed,
    required this.understood,
    required this.mismatches,
  });

  final PhraseAttendue phrase;
  final String transcript;
  final CommandeVocale? parsed;
  final bool understood;
  final List<String> mismatches;
}

class BenchReport {
  const BenchReport({
    required this.scores,
    required this.understoodFirstTry,
    required this.bySpeechType,
  });

  final List<PhraseScore> scores;
  final double understoodFirstTry;
  final Map<String, double> bySpeechType;

  List<PhraseScore> get failures => scores.where((s) => !s.understood).toList();
}

class TranscriptionScorer {
  TranscriptionScorer(this.parser);

  final CommandeVocaleParser parser;

  PhraseScore score({
    required PhraseAttendue phrase,
    required String transcript,
  }) {
    final parsed = parser.parse(transcript);
    final mismatches = <String>[];
    final expected = phrase.expected;

    if (parsed == null) {
      mismatches.add('action');
      return PhraseScore(
        phrase: phrase,
        transcript: transcript,
        parsed: null,
        understood: false,
        mismatches: mismatches,
      );
    }

    if (parsed.action != expected.action) mismatches.add('action');
    if (expected.produit != null && parsed.produit != expected.produit) {
      mismatches.add('produit');
    }
    if (expected.client != null && parsed.client != expected.client) {
      mismatches.add('client');
    }
    if (expected.unite != null && parsed.unite != expected.unite) {
      mismatches.add('unite');
    }
    if (expected.quantiteManquante) {
      if (parsed.quantite != null) mismatches.add('quantite');
    } else if (expected.quantite != null &&
        parsed.quantite != expected.quantite) {
      mismatches.add('quantite');
    }
    if (expected.prix != null && parsed.prix != expected.prix) {
      mismatches.add('prix');
    }
    if (expected.montant != null && parsed.montant != expected.montant) {
      mismatches.add('montant');
    }

    return PhraseScore(
      phrase: phrase,
      transcript: transcript,
      parsed: parsed,
      understood: mismatches.isEmpty,
      mismatches: mismatches,
    );
  }

  BenchReport report(List<PhraseScore> scores) {
    if (scores.isEmpty) {
      return const BenchReport(
        scores: [],
        understoodFirstTry: 0,
        bySpeechType: {},
      );
    }
    final ok = scores.where((s) => s.understood).length;
    final byType = <String, List<PhraseScore>>{};
    for (final score in scores) {
      byType.putIfAbsent(score.phrase.speechType, () => []).add(score);
    }
    return BenchReport(
      scores: scores,
      understoodFirstTry: ok / scores.length,
      bySpeechType: {
        for (final entry in byType.entries)
          entry.key:
              entry.value.where((s) => s.understood).length /
              entry.value.length,
      },
    );
  }
}
