import 'french_number_parser.dart';

/// Action comprise dans une commande vocale (PRD §5).
enum ActionVocale {
  nouveauProduit,
  vendre,
  reapprovisionner,
  changerPrix,
  demanderPrix,
  evolution,
  demanderStock,
  credit,
  paiement,
  dettes,
  pointDuJour,
  annuler,
}

/// Résultat attendu ou compris d'une phrase.
class CommandeVocale {
  const CommandeVocale({
    required this.action,
    this.produit,
    this.quantite,
    this.unite,
    this.prix,
    this.client,
    this.montant,
    this.quantiteManquante = false,
  });

  final ActionVocale action;
  final String? produit;
  final int? quantite;
  final String? unite;
  final int? prix;
  final String? client;
  final int? montant;
  final bool quantiteManquante;

  static ActionVocale? actionFromName(String name) {
    switch (name) {
      case 'nouveau_produit':
        return ActionVocale.nouveauProduit;
      case 'vendre':
        return ActionVocale.vendre;
      case 'reapprovisionner':
        return ActionVocale.reapprovisionner;
      case 'changer_prix':
        return ActionVocale.changerPrix;
      case 'demander_prix':
        return ActionVocale.demanderPrix;
      case 'evolution':
        return ActionVocale.evolution;
      case 'demander_stock':
        return ActionVocale.demanderStock;
      case 'credit':
        return ActionVocale.credit;
      case 'paiement':
        return ActionVocale.paiement;
      case 'dettes':
        return ActionVocale.dettes;
      case 'point_du_jour':
        return ActionVocale.pointDuJour;
      case 'annuler':
        return ActionVocale.annuler;
      default:
        return null;
    }
  }

  String get actionName {
    switch (action) {
      case ActionVocale.nouveauProduit:
        return 'nouveau_produit';
      case ActionVocale.vendre:
        return 'vendre';
      case ActionVocale.reapprovisionner:
        return 'reapprovisionner';
      case ActionVocale.changerPrix:
        return 'changer_prix';
      case ActionVocale.demanderPrix:
        return 'demander_prix';
      case ActionVocale.evolution:
        return 'evolution';
      case ActionVocale.demanderStock:
        return 'demander_stock';
      case ActionVocale.credit:
        return 'credit';
      case ActionVocale.paiement:
        return 'paiement';
      case ActionVocale.dettes:
        return 'dettes';
      case ActionVocale.pointDuJour:
        return 'point_du_jour';
      case ActionVocale.annuler:
        return 'annuler';
    }
  }
}

class ProduitConnu {
  const ProduitConnu({required this.nom, required this.aliases});

  final String nom;
  final List<String> aliases;
}

/// Interprète une transcription : mots-clés, listes, nombres. Pas de LLM.
class CommandeVocaleParser {
  CommandeVocaleParser({required this.produits, required this.clients});

  final List<ProduitConnu> produits;
  final List<String> clients;

  static const unites = [
    'sachet',
    'sachets',
    'mesure',
    'mesures',
    'tas',
    'kilo',
    'kilos',
  ];

  CommandeVocale? parse(String transcript) {
    final text = _normalize(transcript);
    if (text.isEmpty) return null;

    final action = _action(text);
    if (action == null) return null;

    final produit = _produit(text);
    final client = _client(text);
    final numbers = FrenchNumberParser.parseAll(text);
    final unite = _unite(text);

    switch (action) {
      case ActionVocale.vendre:
        final qty = _quantitePourVenteOuStock(text, numbers);
        final price =
            _prixApresA(text) ?? (numbers.length >= 2 ? numbers.last : null);
        return CommandeVocale(
          action: action,
          produit: produit,
          quantite: qty,
          unite: unite,
          prix: qty != null && price == qty ? null : price,
          quantiteManquante: qty == null,
        );
      case ActionVocale.reapprovisionner:
        return CommandeVocale(
          action: action,
          produit: produit,
          quantite:
              _quantiteLieeAUnite(text, numbers) ??
              (numbers.isEmpty ? null : numbers.first),
          unite: unite,
        );
      case ActionVocale.changerPrix:
        return CommandeVocale(
          action: action,
          produit: produit,
          prix: numbers.isEmpty ? null : numbers.last,
        );
      case ActionVocale.credit:
      case ActionVocale.paiement:
        return CommandeVocale(
          action: action,
          client: client,
          montant: numbers.isEmpty ? null : numbers.last,
        );
      case ActionVocale.nouveauProduit:
      case ActionVocale.demanderPrix:
      case ActionVocale.evolution:
      case ActionVocale.demanderStock:
        return CommandeVocale(action: action, produit: produit);
      case ActionVocale.dettes:
      case ActionVocale.pointDuJour:
      case ActionVocale.annuler:
        return CommandeVocale(action: action);
    }
  }

  ActionVocale? _action(String text) {
    if (_hasAny(text, ['annule', 'annuler']) || text == 'non') {
      return ActionVocale.annuler;
    }
    if (_hasAny(text, ['nouveau produit', 'nouvelle marchandise'])) {
      return ActionVocale.nouveauProduit;
    }
    if (_hasAny(text, ['evolution', 'évolution'])) {
      return ActionVocale.evolution;
    }
    if (_hasAny(text, ['point du jour', 'faire le point'])) {
      return ActionVocale.pointDuJour;
    }
    if (_hasAny(text, ['qui me doit'])) {
      return ActionVocale.dettes;
    }
    if (_hasAny(text, ['a paye', 'a payé']) ||
        ((text.contains('paye') || text.contains('payé')) &&
            _client(text) != null)) {
      return ActionVocale.paiement;
    }
    if (text.contains('credit') || text.contains('crédit')) {
      return ActionVocale.credit;
    }
    if (_hasAny(text, ['passe a', 'passe à', 'le prix'])) {
      return ActionVocale.changerPrix;
    }
    if (text.startsWith('prix') ||
        text.contains('prix du') ||
        text.contains('prix de') ||
        text.contains('pris du') ||
        text.contains('pris de')) {
      return ActionVocale.demanderPrix;
    }
    if (text.contains('stock')) {
      return ActionVocale.demanderStock;
    }
    if (_hasAny(text, ['recu', 'reçu', 'reçu', 'approvision'])) {
      return ActionVocale.reapprovisionner;
    }
    if (_hasAny(text, ['vendu', 'vendre', 'vente']) ||
        text.contains('vent du') ||
        text.contains('vent de')) {
      return ActionVocale.vendre;
    }
    return null;
  }

  String? _produit(String text) {
    ProduitConnu? best;
    var bestLen = 0;
    for (final produit in produits) {
      for (final alias in [produit.nom, ...produit.aliases]) {
        final needle = _normalize(alias);
        if (needle.isEmpty) continue;
        if (text.contains(needle) && needle.length >= bestLen) {
          best = produit;
          bestLen = needle.length;
        }
      }
    }
    return best?.nom;
  }

  String? _client(String text) {
    String? best;
    var bestLen = 0;
    for (final client in clients) {
      final needle = _normalize(client);
      if (text.contains(needle) && needle.length > bestLen) {
        best = client;
        bestLen = needle.length;
      }
    }
    return best;
  }

  String? _unite(String text) {
    for (final unite in unites) {
      if (text.contains(unite)) {
        if (unite.endsWith('s') && unite != 'tas') {
          return unite.substring(0, unite.length - 1);
        }
        return unite;
      }
    }
    return null;
  }

  int? _quantitePourVenteOuStock(String text, List<int> numbers) {
    if (numbers.isEmpty) return null;
    final price = _prixApresA(text);
    if (numbers.length == 1) return numbers.first;
    if (price != null) {
      final withoutPrice = numbers.where((n) => n != price).toList();
      return withoutPrice.isEmpty ? numbers.first : withoutPrice.last;
    }
    return numbers.last;
  }

  int? _quantiteLieeAUnite(String text, List<int> numbers) {
    if (numbers.isEmpty) return null;
    final tokens = text.split(RegExp(r'\s+'));
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (!unites.contains(token)) continue;
      for (var j = i - 1; j >= 0; j--) {
        final n = int.tryParse(tokens[j]);
        if (n != null) return n;
        final parsed = FrenchNumberParser.last(tokens[j]);
        if (parsed != null) return parsed;
      }
    }
    return numbers.first;
  }

  int? _prixApresA(String text) {
    final match = RegExp(r'\ba\s+(.+)$').firstMatch(text);
    if (match == null) return null;
    return FrenchNumberParser.last(match.group(1)!);
  }

  bool _hasAny(String text, List<String> needles) {
    return needles.any(text.contains);
  }

  static String _normalize(String input) {
    var text = input.toLowerCase();
    const from = 'àáâäçèéêëìíîïòóôöùúûüÿ';
    const to = 'aaaaceeeeiiiioooouuuuy';
    for (var i = 0; i < from.length; i++) {
      text = text.replaceAll(from[i], to[i]);
    }
    text = text.replaceAll("'", ' ').replaceAll('’', ' ');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
