import 'dart:convert';
import 'dart:io';

import '../../core/voice/commande_vocale.dart';
import 'transcription_scorer.dart';

class VoiceBenchCorpus {
  const VoiceBenchCorpus({
    required this.produits,
    required this.clients,
    required this.voices,
    required this.phrases,
  });

  final List<String> produits;
  final List<String> clients;
  final List<VoiceSpec> voices;
  final List<PhraseAttendue> phrases;

  List<String> get keyterms {
    return [...produits, ...clients];
  }

  static const relativePath = 'tool/voice_bench/corpus/phrases.json';

  /// `phrases.json` dans [dir], ou dans `dir/corpus`.
  static File? phrasesFileIn(Directory dir) {
    final direct = File('${dir.path}/phrases.json');
    if (direct.existsSync()) return direct;
    final nested = File('${dir.path}/corpus/phrases.json');
    if (nested.existsSync()) return nested;
    return null;
  }

  static VoiceBenchCorpus load([File? file]) {
    final source = file ?? File(relativePath);
    if (!source.existsSync()) {
      throw StateError(
        'Corpus introuvable ($relativePath). Lancez depuis la racine du dépôt.',
      );
    }
    return fromJson(
      jsonDecode(source.readAsStringSync()) as Map<String, dynamic>,
    );
  }

  static VoiceBenchCorpus fromJson(Map<String, dynamic> json) {
    final produits = (json['produits'] as List).cast<String>();
    final clients = (json['clients'] as List).cast<String>();
    final voices = (json['voices'] as List)
        .cast<Map<String, dynamic>>()
        .map(VoiceSpec.fromJson)
        .toList();
    final phrases = (json['phrases'] as List).cast<Map<String, dynamic>>().map((
      raw,
    ) {
      final expectedRaw = raw['expected'] as Map<String, dynamic>;
      final action = CommandeVocale.actionFromName(
        expectedRaw['action'] as String,
      );
      if (action == null) {
        throw FormatException('Action inconnue: ${expectedRaw['action']}');
      }
      return PhraseAttendue(
        id: raw['id'] as String,
        spoken: raw['spoken'] as String,
        voice: raw['voice'] as String,
        speechType: raw['speech_type'] as String,
        expected: CommandeVocale(
          action: action,
          produit: expectedRaw['produit'] as String?,
          quantite: expectedRaw['quantite'] as int?,
          unite: expectedRaw['unite'] as String?,
          prix: expectedRaw['prix'] as int?,
          client: expectedRaw['client'] as String?,
          montant: expectedRaw['montant'] as int?,
          quantiteManquante:
              expectedRaw['quantite_manquante'] as bool? ?? false,
        ),
      );
    }).toList();
    return VoiceBenchCorpus(
      produits: produits,
      clients: clients,
      voices: voices,
      phrases: phrases,
    );
  }

  CommandeVocaleParser parser() {
    return CommandeVocaleParser(
      produits: [
        for (final nom in produits)
          ProduitConnu(nom: nom, aliases: _aliases(nom)),
      ],
      clients: clients,
    );
  }

  static List<String> _aliases(String nom) {
    switch (nom) {
      case 'piment':
        return ['piment sec'];
      case 'soumbala':
        return ['sumbala', 'soumbala'];
      default:
        return const [];
    }
  }
}

class VoiceSpec {
  const VoiceSpec({
    required this.id,
    required this.label,
    required this.gender,
    required this.referenceId,
    required this.speed,
  });

  final String id;
  final String label;
  final String gender;
  final String referenceId;
  final double speed;

  factory VoiceSpec.fromJson(Map<String, dynamic> json) {
    return VoiceSpec(
      id: json['id'] as String,
      label: json['label'] as String,
      gender: json['gender'] as String,
      referenceId: json['reference_id'] as String,
      speed: (json['speed'] as num).toDouble(),
    );
  }
}
