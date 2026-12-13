import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/commande_vocale.dart';
import 'package:ma_boutique/debug/voice_bench/transcription_scorer.dart';

void main() {
  final parser = CommandeVocaleParser(
    produits: const [ProduitConnu(nom: 'piment', aliases: [])],
    clients: const ['Maman Afi'],
  );
  final scorer = TranscriptionScorer(parser);

  final phrase = PhraseAttendue(
    id: 'p06',
    spoken: 'Vendu trois… non, quatre sachets de piment',
    voice: 'manon',
    speechType: 'correction',
    expected: const CommandeVocale(
      action: ActionVocale.vendre,
      produit: 'piment',
      quantite: 4,
      unite: 'sachet',
    ),
  );

  test('compris du premier coup si la dernière quantité est la bonne', () {
    final score = scorer.score(
      phrase: phrase,
      transcript: 'vendu trois non quatre sachets de piment',
    );
    expect(score.understood, isTrue);
  });

  test('échec si Deepgram garde la première quantité', () {
    final score = scorer.score(
      phrase: phrase,
      transcript: 'vendu trois sachets de piment',
    );
    expect(score.understood, isFalse);
    expect(score.mismatches, contains('quantite'));
  });
}
