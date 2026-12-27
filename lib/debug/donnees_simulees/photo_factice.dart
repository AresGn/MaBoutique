import 'dart:io';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'donnees.dart';

/// Image de remplacement, dessinée sur le téléphone et marquée « SIMULÉ » :
/// aucune photo n'est embarquée dans l'application.
Future<String> photoFactice(ProduitSimule produit) async {
  const cote = 300.0;
  final enregistreur = ui.PictureRecorder();
  final toile = ui.Canvas(enregistreur);
  final teinte = 40.0 * produitsSimules.indexOf(produit);
  toile.drawRect(
    const ui.Rect.fromLTWH(0, 0, cote, cote),
    ui.Paint()..color = _couleur(teinte),
  );

  void ecrire(String texte, double taille, double haut) {
    final bloc =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(textAlign: ui.TextAlign.center, fontSize: taille),
          )
          ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF000000)))
          ..addText(texte);
    final paragraphe = bloc.build()
      ..layout(const ui.ParagraphConstraints(width: cote));
    toile.drawParagraph(paragraphe, ui.Offset(0, haut));
  }

  ecrire(produit.nom, 56, 90);
  ecrire('SIMULÉ', 32, 210);

  final image = await enregistreur.endRecording().toImage(
    cote.toInt(),
    cote.toInt(),
  );
  final octets = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();

  final docs = await getApplicationDocumentsDirectory();
  final dossier = await Directory(
    p.join(docs.path, 'photos_simulees'),
  ).create(recursive: true);
  final fichier = File(p.join(dossier.path, '${produit.nomADire}.png'));
  await fichier.writeAsBytes(octets!.buffer.asUint8List());
  return fichier.path;
}

/// Teintes claires, pour que le nom reste lisible.
ui.Color _couleur(double teinte) {
  const claires = [
    0xFFFFCDD2,
    0xFFFFE0B2,
    0xFFFFF9C4,
    0xFFC8E6C9,
    0xFFBBDEFB,
    0xFFD1C4E9,
  ];
  return ui.Color(claires[(teinte ~/ 40) % claires.length]);
}
