/// Données **SIMULÉES** (E8-S4, #54) : tout est inventé. Rien ici ne vient de
/// l'utilisatrice ni d'une personne réelle. Le relevé terrain les remplacera ;
/// le dépôt est public, les vrais noms de clients n'y entrent jamais.
///
/// Les noms à dire et les clients reprennent ceux du corpus de test voix
/// (`tool/voice_bench/corpus/phrases.json`) : un test le vérifie.
library;

class ProduitSimule {
  const ProduitSimule({
    required this.nom,
    required this.nomADire,
    required this.unite,
    required this.prix,
    required this.stock,
    required this.seuil,
    this.ancienPrix,
  });

  final String nom;

  /// Le mot français qu'elle emploie, envoyé à Deepgram.
  final String nomADire;
  final String unite;

  /// En FCFA.
  final int prix;

  /// Prix d'avant, pour avoir un historique.
  final int? ancienPrix;

  /// Quantité reçue avant les ventes simulées.
  final int stock;
  final int seuil;
}

const produitsSimules = [
  ProduitSimule(
    nom: 'Piment',
    nomADire: 'piment',
    unite: 'tas',
    prix: 200,
    ancienPrix: 150,
    stock: 30,
    seuil: 5,
  ),
  ProduitSimule(
    nom: 'Gingembre',
    nomADire: 'gingembre',
    unite: 'tas',
    prix: 150,
    stock: 20,
    seuil: 5,
  ),
  ProduitSimule(
    nom: 'Ail',
    nomADire: 'ail',
    unite: 'tas',
    prix: 100,
    stock: 25,
    seuil: 5,
  ),
  ProduitSimule(
    nom: 'Oignon',
    nomADire: 'oignon',
    unite: 'kilo',
    prix: 600,
    ancienPrix: 500,
    stock: 15,
    seuil: 3,
  ),
  ProduitSimule(
    nom: 'Huile',
    nomADire: 'huile',
    unite: 'mesure',
    prix: 300,
    stock: 12,
    seuil: 4,
  ),
  ProduitSimule(
    nom: 'Sel',
    nomADire: 'sel',
    unite: 'sachet',
    prix: 50,
    stock: 40,
    seuil: 10,
  ),
  ProduitSimule(
    nom: 'Cube',
    nomADire: 'cube',
    unite: 'sachet',
    prix: 25,
    stock: 100,
    seuil: 20,
  ),
  ProduitSimule(
    nom: 'Poivre',
    nomADire: 'poivre',
    unite: 'sachet',
    prix: 100,
    stock: 8,
    seuil: 5,
  ),
  ProduitSimule(
    nom: 'Soumbala',
    nomADire: 'soumbala',
    unite: 'mesure',
    prix: 250,
    stock: 10,
    seuil: 4,
  ),
];

/// Clients habituels à crédit, tels qu'elle les appellerait.
const clientsSimules = ['Maman Afi', 'Tante Koffi', 'Madame Adjovi'];

class VenteSimulee {
  const VenteSimulee(
    this.ilYaJours,
    this.lignes, {
    this.client,
    this.paye,
    this.rappelDansJours,
  });

  final int ilYaJours;

  /// Nom du produit et quantité.
  final Map<String, int> lignes;

  /// Pour une vente à crédit : [paye] est alors la somme déjà versée.
  final String? client;
  final int? paye;
  final int? rappelDansJours;
}

const ventesSimulees = [
  VenteSimulee(6, {'Piment': 3, 'Sel': 2}),
  VenteSimulee(
    5,
    {'Oignon': 2},
    client: 'Maman Afi',
    paye: 500,
    rappelDansJours: 0,
  ),
  VenteSimulee(3, {'Huile': 4, 'Cube': 10}),
  VenteSimulee(
    2,
    {'Soumbala': 2, 'Ail': 3},
    client: 'Tante Koffi',
    paye: 0,
    rappelDansJours: 4,
  ),
  VenteSimulee(1, {'Poivre': 4, 'Gingembre': 2}),
  VenteSimulee(0, {'Piment': 2, 'Cube': 5}),
  VenteSimulee(
    0,
    {'Huile': 5},
    client: 'Madame Adjovi',
    paye: 1000,
    rappelDansJours: 7,
  ),
];
