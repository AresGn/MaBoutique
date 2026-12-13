import 'package:flutter_test/flutter_test.dart';
import 'package:ma_boutique/core/voice/commande_vocale.dart';

void main() {
  final parser = CommandeVocaleParser(
    produits: const [
      ProduitConnu(nom: 'piment', aliases: ['piment sec']),
      ProduitConnu(nom: 'gingembre', aliases: []),
      ProduitConnu(nom: 'huile', aliases: []),
      ProduitConnu(nom: 'cube', aliases: []),
      ProduitConnu(nom: 'sel', aliases: []),
      ProduitConnu(nom: 'soumbala', aliases: ['sumbala']),
    ],
    clients: const ['Maman Afi', 'Tante Koffi'],
  );

  test('vendu trois sachets de piment à deux cents', () {
    final parsed = parser.parse('Vendu trois sachets de piment à deux cents');
    expect(parsed?.action, ActionVocale.vendre);
    expect(parsed?.produit, 'piment');
    expect(parsed?.quantite, 3);
    expect(parsed?.unite, 'sachet');
    expect(parsed?.prix, 200);
  });

  test('correction : la dernière quantité gagne', () {
    final parsed = parser.parse('Vendu trois… non, quatre sachets de piment');
    expect(parsed?.quantite, 4);
    expect(parsed?.produit, 'piment');
  });

  test('phrase incomplète : quantité manquante', () {
    final parsed = parser.parse('Vendu piment');
    expect(parsed?.action, ActionVocale.vendre);
    expect(parsed?.produit, 'piment');
    expect(parsed?.quantiteManquante, isTrue);
    expect(parsed?.quantite, isNull);
  });

  test('crédit avec pause et montant', () {
    final parsed = parser.parse('Crédit Maman Afi… … deux mille');
    expect(parsed?.action, ActionVocale.credit);
    expect(parsed?.client, 'Maman Afi');
    expect(parsed?.montant, 2000);
  });

  test('paiement', () {
    final parsed = parser.parse('Maman Afi a payé cinq cents');
    expect(parsed?.action, ActionVocale.paiement);
    expect(parsed?.montant, 500);
  });

  test('soumbala mal orthographié par Deepgram', () {
    final parsed = parser.parse('nouveau produit sumbala');
    expect(parsed?.action, ActionVocale.nouveauProduit);
    expect(parsed?.produit, 'soumbala');
  });

  test('prix entendu « pris de »', () {
    final parsed = parser.parse("alors pris de l'huile voilà");
    expect(parsed?.action, ActionVocale.demanderPrix);
    expect(parsed?.produit, 'huile');
  });

  test('hein transcrit « un » ne vole pas la quantité', () {
    final parsed = parser.parse('bon reçu 20 mesures de soumbala un');
    expect(parsed?.action, ActionVocale.reapprovisionner);
    expect(parsed?.quantite, 20);
  });

  test('vendu entendu « vent du »', () {
    final parsed = parser.parse('vent du piment');
    expect(parsed?.action, ActionVocale.vendre);
    expect(parsed?.produit, 'piment');
    expect(parsed?.quantiteManquante, isTrue);
  });

  test('prix difficile quatre-vingt-quinze', () {
    final parsed = parser.parse('Le cube passe à soixante-quinze');
    expect(parsed?.action, ActionVocale.changerPrix);
    expect(parsed?.produit, 'cube');
    expect(parsed?.prix, 75);
  });
}
