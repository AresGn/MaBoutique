/// Les phrases lues par le haut-parleur : montants et quantités en toutes
/// lettres.
library;

import 'nombre_en_lettres.dart';

/// « deux cent vingt-cinq francs », « un million de francs ».
String francs(int montant) {
  final nombre = enLettres(montant);
  final millions = montant != 0 && montant % 1000000 == 0;
  final nom = montant.abs() <= 1 ? 'franc' : 'francs';
  return millions ? '$nombre de $nom' : '$nombre $nom';
}

/// « trois sachets », « une mesure ». Sans unité : « trois ».
String quantite(int nombre, [String? unite]) {
  final u = unite?.trim().toLowerCase() ?? '';
  if (u.isEmpty) return enLettres(nombre);
  final singulier = nombre.abs() <= 1 || u.endsWith('s') || u.endsWith('x');
  return '${enLettres(nombre, feminin: u == 'mesure')} $u${singulier ? '' : 's'}';
}

/// « aucune vente », « une vente », « deux ventes ».
String ventes(int nombre) => switch (nombre) {
  0 => 'aucune vente',
  1 => 'une vente',
  _ => '${enLettres(nombre, feminin: true)} ventes',
};

/// Assemble des bouts de phrase, en laissant la voix marquer les pauses.
String phrase(Iterable<String?> bouts) {
  final gardes = [
    for (final bout in bouts)
      if (bout != null && bout.trim().isNotEmpty)
        bout.trim().replaceAll(RegExp(r'[.\s]+$'), ''),
  ];
  return gardes.isEmpty ? '' : '${gardes.join('. ')}.';
}

/// Au-delà, la lecture serait trop longue pour l'écouter (et pour le moteur).
const maxElementsLus = 30;
