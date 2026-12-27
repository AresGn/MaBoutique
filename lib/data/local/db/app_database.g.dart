// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Categorie> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _stickerMeta = const VerificationMeta(
    'sticker',
  );
  @override
  late final GeneratedColumn<String> sticker = GeneratedColumn<String>(
    'sticker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom, sticker];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorie';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categorie> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('sticker')) {
      context.handle(
        _stickerMeta,
        sticker.isAcceptableOrUnknown(data['sticker']!, _stickerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categorie map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categorie(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      sticker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sticker'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Categorie extends DataClass implements Insertable<Categorie> {
  final int id;
  final String nom;

  /// Dessin qui représente la catégorie (E1-S1).
  final String? sticker;
  const Categorie({required this.id, required this.nom, this.sticker});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || sticker != null) {
      map['sticker'] = Variable<String>(sticker);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      nom: Value(nom),
      sticker: sticker == null && nullToAbsent
          ? const Value.absent()
          : Value(sticker),
    );
  }

  factory Categorie.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categorie(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      sticker: serializer.fromJson<String?>(json['sticker']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'sticker': serializer.toJson<String?>(sticker),
    };
  }

  Categorie copyWith({
    int? id,
    String? nom,
    Value<String?> sticker = const Value.absent(),
  }) => Categorie(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    sticker: sticker.present ? sticker.value : this.sticker,
  );
  Categorie copyWithCompanion(CategoriesCompanion data) {
    return Categorie(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      sticker: data.sticker.present ? data.sticker.value : this.sticker,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categorie(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('sticker: $sticker')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, sticker);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categorie &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.sticker == this.sticker);
}

class CategoriesCompanion extends UpdateCompanion<Categorie> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> sticker;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.sticker = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.sticker = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Categorie> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? sticker,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (sticker != null) 'sticker': sticker,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String?>? sticker,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      sticker: sticker ?? this.sticker,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (sticker.present) {
      map['sticker'] = Variable<String>(sticker.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('sticker: $sticker')
          ..write(')'))
        .toString();
  }
}

class $ProduitsTable extends Produits with TableInfo<$ProduitsTable, Produit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomADireMeta = const VerificationMeta(
    'nomADire',
  );
  @override
  late final GeneratedColumn<String> nomADire = GeneratedColumn<String>(
    'nom_a_dire',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioNomMeta = const VerificationMeta(
    'audioNom',
  );
  @override
  late final GeneratedColumn<String> audioNom = GeneratedColumn<String>(
    'audio_nom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categorieIdMeta = const VerificationMeta(
    'categorieId',
  );
  @override
  late final GeneratedColumn<int> categorieId = GeneratedColumn<int>(
    'categorie_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categorie (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sachet'),
  );
  static const VerificationMeta _seuilMeta = const VerificationMeta('seuil');
  @override
  late final GeneratedColumn<int> seuil = GeneratedColumn<int>(
    'seuil',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
    'cree_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _archiveLeMeta = const VerificationMeta(
    'archiveLe',
  );
  @override
  late final GeneratedColumn<DateTime> archiveLe = GeneratedColumn<DateTime>(
    'archive_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nom,
    nomADire,
    audioNom,
    categorieId,
    unite,
    seuil,
    creeLe,
    archiveLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produit';
  @override
  VerificationContext validateIntegrity(
    Insertable<Produit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('nom_a_dire')) {
      context.handle(
        _nomADireMeta,
        nomADire.isAcceptableOrUnknown(data['nom_a_dire']!, _nomADireMeta),
      );
    }
    if (data.containsKey('audio_nom')) {
      context.handle(
        _audioNomMeta,
        audioNom.isAcceptableOrUnknown(data['audio_nom']!, _audioNomMeta),
      );
    }
    if (data.containsKey('categorie_id')) {
      context.handle(
        _categorieIdMeta,
        categorieId.isAcceptableOrUnknown(
          data['categorie_id']!,
          _categorieIdMeta,
        ),
      );
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    }
    if (data.containsKey('seuil')) {
      context.handle(
        _seuilMeta,
        seuil.isAcceptableOrUnknown(data['seuil']!, _seuilMeta),
      );
    }
    if (data.containsKey('cree_le')) {
      context.handle(
        _creeLeMeta,
        creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta),
      );
    }
    if (data.containsKey('archive_le')) {
      context.handle(
        _archiveLeMeta,
        archiveLe.isAcceptableOrUnknown(data['archive_le']!, _archiveLeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      nomADire: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_a_dire'],
      ),
      audioNom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_nom'],
      ),
      categorieId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categorie_id'],
      ),
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      )!,
      seuil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seuil'],
      )!,
      creeLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cree_le'],
      )!,
      archiveLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archive_le'],
      ),
    );
  }

  @override
  $ProduitsTable createAlias(String alias) {
    return $ProduitsTable(attachedDatabase, alias);
  }
}

class Produit extends DataClass implements Insertable<Produit> {
  final int id;
  final String nom;

  /// Nom français envoyé à Deepgram quand le nom local est mal reconnu.
  final String? nomADire;

  /// Enregistrement du nom, rejoué par le haut-parleur.
  final String? audioNom;
  final int? categorieId;

  /// tas, mesure, sachet, kilo.
  final String unite;

  /// En dessous ou à ce niveau, le stock est bas.
  final int seuil;
  final DateTime creeLe;

  /// Un produit ne se supprime pas : archivé, il garde son historique.
  final DateTime? archiveLe;
  const Produit({
    required this.id,
    required this.nom,
    this.nomADire,
    this.audioNom,
    this.categorieId,
    required this.unite,
    required this.seuil,
    required this.creeLe,
    this.archiveLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || nomADire != null) {
      map['nom_a_dire'] = Variable<String>(nomADire);
    }
    if (!nullToAbsent || audioNom != null) {
      map['audio_nom'] = Variable<String>(audioNom);
    }
    if (!nullToAbsent || categorieId != null) {
      map['categorie_id'] = Variable<int>(categorieId);
    }
    map['unite'] = Variable<String>(unite);
    map['seuil'] = Variable<int>(seuil);
    map['cree_le'] = Variable<DateTime>(creeLe);
    if (!nullToAbsent || archiveLe != null) {
      map['archive_le'] = Variable<DateTime>(archiveLe);
    }
    return map;
  }

  ProduitsCompanion toCompanion(bool nullToAbsent) {
    return ProduitsCompanion(
      id: Value(id),
      nom: Value(nom),
      nomADire: nomADire == null && nullToAbsent
          ? const Value.absent()
          : Value(nomADire),
      audioNom: audioNom == null && nullToAbsent
          ? const Value.absent()
          : Value(audioNom),
      categorieId: categorieId == null && nullToAbsent
          ? const Value.absent()
          : Value(categorieId),
      unite: Value(unite),
      seuil: Value(seuil),
      creeLe: Value(creeLe),
      archiveLe: archiveLe == null && nullToAbsent
          ? const Value.absent()
          : Value(archiveLe),
    );
  }

  factory Produit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produit(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      nomADire: serializer.fromJson<String?>(json['nomADire']),
      audioNom: serializer.fromJson<String?>(json['audioNom']),
      categorieId: serializer.fromJson<int?>(json['categorieId']),
      unite: serializer.fromJson<String>(json['unite']),
      seuil: serializer.fromJson<int>(json['seuil']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
      archiveLe: serializer.fromJson<DateTime?>(json['archiveLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'nomADire': serializer.toJson<String?>(nomADire),
      'audioNom': serializer.toJson<String?>(audioNom),
      'categorieId': serializer.toJson<int?>(categorieId),
      'unite': serializer.toJson<String>(unite),
      'seuil': serializer.toJson<int>(seuil),
      'creeLe': serializer.toJson<DateTime>(creeLe),
      'archiveLe': serializer.toJson<DateTime?>(archiveLe),
    };
  }

  Produit copyWith({
    int? id,
    String? nom,
    Value<String?> nomADire = const Value.absent(),
    Value<String?> audioNom = const Value.absent(),
    Value<int?> categorieId = const Value.absent(),
    String? unite,
    int? seuil,
    DateTime? creeLe,
    Value<DateTime?> archiveLe = const Value.absent(),
  }) => Produit(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    nomADire: nomADire.present ? nomADire.value : this.nomADire,
    audioNom: audioNom.present ? audioNom.value : this.audioNom,
    categorieId: categorieId.present ? categorieId.value : this.categorieId,
    unite: unite ?? this.unite,
    seuil: seuil ?? this.seuil,
    creeLe: creeLe ?? this.creeLe,
    archiveLe: archiveLe.present ? archiveLe.value : this.archiveLe,
  );
  Produit copyWithCompanion(ProduitsCompanion data) {
    return Produit(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      nomADire: data.nomADire.present ? data.nomADire.value : this.nomADire,
      audioNom: data.audioNom.present ? data.audioNom.value : this.audioNom,
      categorieId: data.categorieId.present
          ? data.categorieId.value
          : this.categorieId,
      unite: data.unite.present ? data.unite.value : this.unite,
      seuil: data.seuil.present ? data.seuil.value : this.seuil,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
      archiveLe: data.archiveLe.present ? data.archiveLe.value : this.archiveLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produit(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('nomADire: $nomADire, ')
          ..write('audioNom: $audioNom, ')
          ..write('categorieId: $categorieId, ')
          ..write('unite: $unite, ')
          ..write('seuil: $seuil, ')
          ..write('creeLe: $creeLe, ')
          ..write('archiveLe: $archiveLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nom,
    nomADire,
    audioNom,
    categorieId,
    unite,
    seuil,
    creeLe,
    archiveLe,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produit &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.nomADire == this.nomADire &&
          other.audioNom == this.audioNom &&
          other.categorieId == this.categorieId &&
          other.unite == this.unite &&
          other.seuil == this.seuil &&
          other.creeLe == this.creeLe &&
          other.archiveLe == this.archiveLe);
}

class ProduitsCompanion extends UpdateCompanion<Produit> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> nomADire;
  final Value<String?> audioNom;
  final Value<int?> categorieId;
  final Value<String> unite;
  final Value<int> seuil;
  final Value<DateTime> creeLe;
  final Value<DateTime?> archiveLe;
  const ProduitsCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.nomADire = const Value.absent(),
    this.audioNom = const Value.absent(),
    this.categorieId = const Value.absent(),
    this.unite = const Value.absent(),
    this.seuil = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.archiveLe = const Value.absent(),
  });
  ProduitsCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.nomADire = const Value.absent(),
    this.audioNom = const Value.absent(),
    this.categorieId = const Value.absent(),
    this.unite = const Value.absent(),
    this.seuil = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.archiveLe = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Produit> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? nomADire,
    Expression<String>? audioNom,
    Expression<int>? categorieId,
    Expression<String>? unite,
    Expression<int>? seuil,
    Expression<DateTime>? creeLe,
    Expression<DateTime>? archiveLe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (nomADire != null) 'nom_a_dire': nomADire,
      if (audioNom != null) 'audio_nom': audioNom,
      if (categorieId != null) 'categorie_id': categorieId,
      if (unite != null) 'unite': unite,
      if (seuil != null) 'seuil': seuil,
      if (creeLe != null) 'cree_le': creeLe,
      if (archiveLe != null) 'archive_le': archiveLe,
    });
  }

  ProduitsCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String?>? nomADire,
    Value<String?>? audioNom,
    Value<int?>? categorieId,
    Value<String>? unite,
    Value<int>? seuil,
    Value<DateTime>? creeLe,
    Value<DateTime?>? archiveLe,
  }) {
    return ProduitsCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      nomADire: nomADire ?? this.nomADire,
      audioNom: audioNom ?? this.audioNom,
      categorieId: categorieId ?? this.categorieId,
      unite: unite ?? this.unite,
      seuil: seuil ?? this.seuil,
      creeLe: creeLe ?? this.creeLe,
      archiveLe: archiveLe ?? this.archiveLe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (nomADire.present) {
      map['nom_a_dire'] = Variable<String>(nomADire.value);
    }
    if (audioNom.present) {
      map['audio_nom'] = Variable<String>(audioNom.value);
    }
    if (categorieId.present) {
      map['categorie_id'] = Variable<int>(categorieId.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (seuil.present) {
      map['seuil'] = Variable<int>(seuil.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    if (archiveLe.present) {
      map['archive_le'] = Variable<DateTime>(archiveLe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduitsCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('nomADire: $nomADire, ')
          ..write('audioNom: $audioNom, ')
          ..write('categorieId: $categorieId, ')
          ..write('unite: $unite, ')
          ..write('seuil: $seuil, ')
          ..write('creeLe: $creeLe, ')
          ..write('archiveLe: $archiveLe')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, Photo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produit (id)',
    ),
  );
  static const VerificationMeta _cheminMeta = const VerificationMeta('chemin');
  @override
  late final GeneratedColumn<String> chemin = GeneratedColumn<String>(
    'chemin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, produitId, chemin, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo';
  @override
  VerificationContext validateIntegrity(
    Insertable<Photo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('chemin')) {
      context.handle(
        _cheminMeta,
        chemin.isAcceptableOrUnknown(data['chemin']!, _cheminMeta),
      );
    } else if (isInserting) {
      context.missing(_cheminMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {produitId, position},
  ];
  @override
  Photo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Photo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      chemin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chemin'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class Photo extends DataClass implements Insertable<Photo> {
  final int id;
  final int produitId;
  final String chemin;

  /// De 1 à 3 : la plus petite position est la photo principale.
  final int position;
  const Photo({
    required this.id,
    required this.produitId,
    required this.chemin,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produit_id'] = Variable<int>(produitId);
    map['chemin'] = Variable<String>(chemin);
    map['position'] = Variable<int>(position);
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      id: Value(id),
      produitId: Value(produitId),
      chemin: Value(chemin),
      position: Value(position),
    );
  }

  factory Photo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Photo(
      id: serializer.fromJson<int>(json['id']),
      produitId: serializer.fromJson<int>(json['produitId']),
      chemin: serializer.fromJson<String>(json['chemin']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produitId': serializer.toJson<int>(produitId),
      'chemin': serializer.toJson<String>(chemin),
      'position': serializer.toJson<int>(position),
    };
  }

  Photo copyWith({int? id, int? produitId, String? chemin, int? position}) =>
      Photo(
        id: id ?? this.id,
        produitId: produitId ?? this.produitId,
        chemin: chemin ?? this.chemin,
        position: position ?? this.position,
      );
  Photo copyWithCompanion(PhotosCompanion data) {
    return Photo(
      id: data.id.present ? data.id.value : this.id,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      chemin: data.chemin.present ? data.chemin.value : this.chemin,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Photo(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('chemin: $chemin, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, produitId, chemin, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Photo &&
          other.id == this.id &&
          other.produitId == this.produitId &&
          other.chemin == this.chemin &&
          other.position == this.position);
}

class PhotosCompanion extends UpdateCompanion<Photo> {
  final Value<int> id;
  final Value<int> produitId;
  final Value<String> chemin;
  final Value<int> position;
  const PhotosCompanion({
    this.id = const Value.absent(),
    this.produitId = const Value.absent(),
    this.chemin = const Value.absent(),
    this.position = const Value.absent(),
  });
  PhotosCompanion.insert({
    this.id = const Value.absent(),
    required int produitId,
    required String chemin,
    required int position,
  }) : produitId = Value(produitId),
       chemin = Value(chemin),
       position = Value(position);
  static Insertable<Photo> custom({
    Expression<int>? id,
    Expression<int>? produitId,
    Expression<String>? chemin,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produitId != null) 'produit_id': produitId,
      if (chemin != null) 'chemin': chemin,
      if (position != null) 'position': position,
    });
  }

  PhotosCompanion copyWith({
    Value<int>? id,
    Value<int>? produitId,
    Value<String>? chemin,
    Value<int>? position,
  }) {
    return PhotosCompanion(
      id: id ?? this.id,
      produitId: produitId ?? this.produitId,
      chemin: chemin ?? this.chemin,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (chemin.present) {
      map['chemin'] = Variable<String>(chemin.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotosCompanion(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('chemin: $chemin, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $PrixTable extends Prix with TableInfo<$PrixTable, PrixDate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrixTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produit (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, produitId, montant, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prix';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrixDate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrixDate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrixDate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $PrixTable createAlias(String alias) {
    return $PrixTable(attachedDatabase, alias);
  }
}

class PrixDate extends DataClass implements Insertable<PrixDate> {
  final int id;
  final int produitId;
  final int montant;
  final DateTime date;
  const PrixDate({
    required this.id,
    required this.produitId,
    required this.montant,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produit_id'] = Variable<int>(produitId);
    map['montant'] = Variable<int>(montant);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  PrixCompanion toCompanion(bool nullToAbsent) {
    return PrixCompanion(
      id: Value(id),
      produitId: Value(produitId),
      montant: Value(montant),
      date: Value(date),
    );
  }

  factory PrixDate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrixDate(
      id: serializer.fromJson<int>(json['id']),
      produitId: serializer.fromJson<int>(json['produitId']),
      montant: serializer.fromJson<int>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produitId': serializer.toJson<int>(produitId),
      'montant': serializer.toJson<int>(montant),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  PrixDate copyWith({int? id, int? produitId, int? montant, DateTime? date}) =>
      PrixDate(
        id: id ?? this.id,
        produitId: produitId ?? this.produitId,
        montant: montant ?? this.montant,
        date: date ?? this.date,
      );
  PrixDate copyWithCompanion(PrixCompanion data) {
    return PrixDate(
      id: data.id.present ? data.id.value : this.id,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrixDate(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('montant: $montant, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, produitId, montant, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrixDate &&
          other.id == this.id &&
          other.produitId == this.produitId &&
          other.montant == this.montant &&
          other.date == this.date);
}

class PrixCompanion extends UpdateCompanion<PrixDate> {
  final Value<int> id;
  final Value<int> produitId;
  final Value<int> montant;
  final Value<DateTime> date;
  const PrixCompanion({
    this.id = const Value.absent(),
    this.produitId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
  });
  PrixCompanion.insert({
    this.id = const Value.absent(),
    required int produitId,
    required int montant,
    this.date = const Value.absent(),
  }) : produitId = Value(produitId),
       montant = Value(montant);
  static Insertable<PrixDate> custom({
    Expression<int>? id,
    Expression<int>? produitId,
    Expression<int>? montant,
    Expression<DateTime>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produitId != null) 'produit_id': produitId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
    });
  }

  PrixCompanion copyWith({
    Value<int>? id,
    Value<int>? produitId,
    Value<int>? montant,
    Value<DateTime>? date,
  }) {
    return PrixCompanion(
      id: id ?? this.id,
      produitId: produitId ?? this.produitId,
      montant: montant ?? this.montant,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrixCompanion(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('montant: $montant, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $VentesTable extends Ventes with TableInfo<$VentesTable, Vente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _annuleeLeMeta = const VerificationMeta(
    'annuleeLe',
  );
  @override
  late final GeneratedColumn<DateTime> annuleeLe = GeneratedColumn<DateTime>(
    'annulee_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, annuleeLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vente';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('annulee_le')) {
      context.handle(
        _annuleeLeMeta,
        annuleeLe.isAcceptableOrUnknown(data['annulee_le']!, _annuleeLeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      annuleeLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}annulee_le'],
      ),
    );
  }

  @override
  $VentesTable createAlias(String alias) {
    return $VentesTable(attachedDatabase, alias);
  }
}

class Vente extends DataClass implements Insertable<Vente> {
  final int id;
  final DateTime date;
  final DateTime? annuleeLe;
  const Vente({required this.id, required this.date, this.annuleeLe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || annuleeLe != null) {
      map['annulee_le'] = Variable<DateTime>(annuleeLe);
    }
    return map;
  }

  VentesCompanion toCompanion(bool nullToAbsent) {
    return VentesCompanion(
      id: Value(id),
      date: Value(date),
      annuleeLe: annuleeLe == null && nullToAbsent
          ? const Value.absent()
          : Value(annuleeLe),
    );
  }

  factory Vente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vente(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      annuleeLe: serializer.fromJson<DateTime?>(json['annuleeLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'annuleeLe': serializer.toJson<DateTime?>(annuleeLe),
    };
  }

  Vente copyWith({
    int? id,
    DateTime? date,
    Value<DateTime?> annuleeLe = const Value.absent(),
  }) => Vente(
    id: id ?? this.id,
    date: date ?? this.date,
    annuleeLe: annuleeLe.present ? annuleeLe.value : this.annuleeLe,
  );
  Vente copyWithCompanion(VentesCompanion data) {
    return Vente(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      annuleeLe: data.annuleeLe.present ? data.annuleeLe.value : this.annuleeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vente(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('annuleeLe: $annuleeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, annuleeLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vente &&
          other.id == this.id &&
          other.date == this.date &&
          other.annuleeLe == this.annuleeLe);
}

class VentesCompanion extends UpdateCompanion<Vente> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<DateTime?> annuleeLe;
  const VentesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.annuleeLe = const Value.absent(),
  });
  VentesCompanion.insert({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.annuleeLe = const Value.absent(),
  });
  static Insertable<Vente> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<DateTime>? annuleeLe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (annuleeLe != null) 'annulee_le': annuleeLe,
    });
  }

  VentesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<DateTime?>? annuleeLe,
  }) {
    return VentesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      annuleeLe: annuleeLe ?? this.annuleeLe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (annuleeLe.present) {
      map['annulee_le'] = Variable<DateTime>(annuleeLe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VentesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('annuleeLe: $annuleeLe')
          ..write(')'))
        .toString();
  }
}

class $LignesVenteTable extends LignesVente
    with TableInfo<$LignesVenteTable, LigneVente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LignesVenteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _venteIdMeta = const VerificationMeta(
    'venteId',
  );
  @override
  late final GeneratedColumn<int> venteId = GeneratedColumn<int>(
    'vente_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vente (id)',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produit (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
    'prix_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    venteId,
    produitId,
    quantite,
    prixUnitaire,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ligne_vente';
  @override
  VerificationContext validateIntegrity(
    Insertable<LigneVente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vente_id')) {
      context.handle(
        _venteIdMeta,
        venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_venteIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LigneVente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LigneVente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      venteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vente_id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_unitaire'],
      )!,
    );
  }

  @override
  $LignesVenteTable createAlias(String alias) {
    return $LignesVenteTable(attachedDatabase, alias);
  }
}

class LigneVente extends DataClass implements Insertable<LigneVente> {
  final int id;
  final int venteId;
  final int produitId;
  final int quantite;

  /// Prix du jour de la vente : un changement de prix ne le touche pas.
  final int prixUnitaire;
  const LigneVente({
    required this.id,
    required this.venteId,
    required this.produitId,
    required this.quantite,
    required this.prixUnitaire,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vente_id'] = Variable<int>(venteId);
    map['produit_id'] = Variable<int>(produitId);
    map['quantite'] = Variable<int>(quantite);
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    return map;
  }

  LignesVenteCompanion toCompanion(bool nullToAbsent) {
    return LignesVenteCompanion(
      id: Value(id),
      venteId: Value(venteId),
      produitId: Value(produitId),
      quantite: Value(quantite),
      prixUnitaire: Value(prixUnitaire),
    );
  }

  factory LigneVente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LigneVente(
      id: serializer.fromJson<int>(json['id']),
      venteId: serializer.fromJson<int>(json['venteId']),
      produitId: serializer.fromJson<int>(json['produitId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixUnitaire: serializer.fromJson<int>(json['prixUnitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'venteId': serializer.toJson<int>(venteId),
      'produitId': serializer.toJson<int>(produitId),
      'quantite': serializer.toJson<int>(quantite),
      'prixUnitaire': serializer.toJson<int>(prixUnitaire),
    };
  }

  LigneVente copyWith({
    int? id,
    int? venteId,
    int? produitId,
    int? quantite,
    int? prixUnitaire,
  }) => LigneVente(
    id: id ?? this.id,
    venteId: venteId ?? this.venteId,
    produitId: produitId ?? this.produitId,
    quantite: quantite ?? this.quantite,
    prixUnitaire: prixUnitaire ?? this.prixUnitaire,
  );
  LigneVente copyWithCompanion(LignesVenteCompanion data) {
    return LigneVente(
      id: data.id.present ? data.id.value : this.id,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LigneVente(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, venteId, produitId, quantite, prixUnitaire);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LigneVente &&
          other.id == this.id &&
          other.venteId == this.venteId &&
          other.produitId == this.produitId &&
          other.quantite == this.quantite &&
          other.prixUnitaire == this.prixUnitaire);
}

class LignesVenteCompanion extends UpdateCompanion<LigneVente> {
  final Value<int> id;
  final Value<int> venteId;
  final Value<int> produitId;
  final Value<int> quantite;
  final Value<int> prixUnitaire;
  const LignesVenteCompanion({
    this.id = const Value.absent(),
    this.venteId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
  });
  LignesVenteCompanion.insert({
    this.id = const Value.absent(),
    required int venteId,
    required int produitId,
    required int quantite,
    required int prixUnitaire,
  }) : venteId = Value(venteId),
       produitId = Value(produitId),
       quantite = Value(quantite),
       prixUnitaire = Value(prixUnitaire);
  static Insertable<LigneVente> custom({
    Expression<int>? id,
    Expression<int>? venteId,
    Expression<int>? produitId,
    Expression<int>? quantite,
    Expression<int>? prixUnitaire,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (venteId != null) 'vente_id': venteId,
      if (produitId != null) 'produit_id': produitId,
      if (quantite != null) 'quantite': quantite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
    });
  }

  LignesVenteCompanion copyWith({
    Value<int>? id,
    Value<int>? venteId,
    Value<int>? produitId,
    Value<int>? quantite,
    Value<int>? prixUnitaire,
  }) {
    return LignesVenteCompanion(
      id: id ?? this.id,
      venteId: venteId ?? this.venteId,
      produitId: produitId ?? this.produitId,
      quantite: quantite ?? this.quantite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<int>(venteId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LignesVenteCompanion(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }
}

class $MouvementsStockTable extends MouvementsStock
    with TableInfo<$MouvementsStockTable, MouvementStock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MouvementsStockTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<int> produitId = GeneratedColumn<int>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produit (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypeMouvement, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypeMouvement>($MouvementsStockTable.$convertertype);
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ligneVenteIdMeta = const VerificationMeta(
    'ligneVenteId',
  );
  @override
  late final GeneratedColumn<int> ligneVenteId = GeneratedColumn<int>(
    'ligne_vente_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ligne_vente (id)',
    ),
  );
  static const VerificationMeta _prixAchatMeta = const VerificationMeta(
    'prixAchat',
  );
  @override
  late final GeneratedColumn<int> prixAchat = GeneratedColumn<int>(
    'prix_achat',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    produitId,
    type,
    quantite,
    ligneVenteId,
    prixAchat,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mouvement_stock';
  @override
  VerificationContext validateIntegrity(
    Insertable<MouvementStock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('ligne_vente_id')) {
      context.handle(
        _ligneVenteIdMeta,
        ligneVenteId.isAcceptableOrUnknown(
          data['ligne_vente_id']!,
          _ligneVenteIdMeta,
        ),
      );
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ligneVenteId, type},
  ];
  @override
  MouvementStock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MouvementStock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}produit_id'],
      )!,
      type: $MouvementsStockTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      ligneVenteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ligne_vente_id'],
      ),
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $MouvementsStockTable createAlias(String alias) {
    return $MouvementsStockTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypeMouvement, String, String> $convertertype =
      const EnumNameConverter<TypeMouvement>(TypeMouvement.values);
}

class MouvementStock extends DataClass implements Insertable<MouvementStock> {
  final int id;
  final int produitId;
  final TypeMouvement type;

  /// Pour une correction d'inventaire : l'écart, pas la quantité comptée.
  final int quantite;
  final int? ligneVenteId;

  /// Prix d'achat unitaire facultatif d'une entrée.
  final int? prixAchat;
  final DateTime date;
  const MouvementStock({
    required this.id,
    required this.produitId,
    required this.type,
    required this.quantite,
    this.ligneVenteId,
    this.prixAchat,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['produit_id'] = Variable<int>(produitId);
    {
      map['type'] = Variable<String>(
        $MouvementsStockTable.$convertertype.toSql(type),
      );
    }
    map['quantite'] = Variable<int>(quantite);
    if (!nullToAbsent || ligneVenteId != null) {
      map['ligne_vente_id'] = Variable<int>(ligneVenteId);
    }
    if (!nullToAbsent || prixAchat != null) {
      map['prix_achat'] = Variable<int>(prixAchat);
    }
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  MouvementsStockCompanion toCompanion(bool nullToAbsent) {
    return MouvementsStockCompanion(
      id: Value(id),
      produitId: Value(produitId),
      type: Value(type),
      quantite: Value(quantite),
      ligneVenteId: ligneVenteId == null && nullToAbsent
          ? const Value.absent()
          : Value(ligneVenteId),
      prixAchat: prixAchat == null && nullToAbsent
          ? const Value.absent()
          : Value(prixAchat),
      date: Value(date),
    );
  }

  factory MouvementStock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MouvementStock(
      id: serializer.fromJson<int>(json['id']),
      produitId: serializer.fromJson<int>(json['produitId']),
      type: $MouvementsStockTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      quantite: serializer.fromJson<int>(json['quantite']),
      ligneVenteId: serializer.fromJson<int?>(json['ligneVenteId']),
      prixAchat: serializer.fromJson<int?>(json['prixAchat']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'produitId': serializer.toJson<int>(produitId),
      'type': serializer.toJson<String>(
        $MouvementsStockTable.$convertertype.toJson(type),
      ),
      'quantite': serializer.toJson<int>(quantite),
      'ligneVenteId': serializer.toJson<int?>(ligneVenteId),
      'prixAchat': serializer.toJson<int?>(prixAchat),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  MouvementStock copyWith({
    int? id,
    int? produitId,
    TypeMouvement? type,
    int? quantite,
    Value<int?> ligneVenteId = const Value.absent(),
    Value<int?> prixAchat = const Value.absent(),
    DateTime? date,
  }) => MouvementStock(
    id: id ?? this.id,
    produitId: produitId ?? this.produitId,
    type: type ?? this.type,
    quantite: quantite ?? this.quantite,
    ligneVenteId: ligneVenteId.present ? ligneVenteId.value : this.ligneVenteId,
    prixAchat: prixAchat.present ? prixAchat.value : this.prixAchat,
    date: date ?? this.date,
  );
  MouvementStock copyWithCompanion(MouvementsStockCompanion data) {
    return MouvementStock(
      id: data.id.present ? data.id.value : this.id,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      type: data.type.present ? data.type.value : this.type,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      ligneVenteId: data.ligneVenteId.present
          ? data.ligneVenteId.value
          : this.ligneVenteId,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MouvementStock(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('type: $type, ')
          ..write('quantite: $quantite, ')
          ..write('ligneVenteId: $ligneVenteId, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, produitId, type, quantite, ligneVenteId, prixAchat, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MouvementStock &&
          other.id == this.id &&
          other.produitId == this.produitId &&
          other.type == this.type &&
          other.quantite == this.quantite &&
          other.ligneVenteId == this.ligneVenteId &&
          other.prixAchat == this.prixAchat &&
          other.date == this.date);
}

class MouvementsStockCompanion extends UpdateCompanion<MouvementStock> {
  final Value<int> id;
  final Value<int> produitId;
  final Value<TypeMouvement> type;
  final Value<int> quantite;
  final Value<int?> ligneVenteId;
  final Value<int?> prixAchat;
  final Value<DateTime> date;
  const MouvementsStockCompanion({
    this.id = const Value.absent(),
    this.produitId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantite = const Value.absent(),
    this.ligneVenteId = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.date = const Value.absent(),
  });
  MouvementsStockCompanion.insert({
    this.id = const Value.absent(),
    required int produitId,
    required TypeMouvement type,
    required int quantite,
    this.ligneVenteId = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.date = const Value.absent(),
  }) : produitId = Value(produitId),
       type = Value(type),
       quantite = Value(quantite);
  static Insertable<MouvementStock> custom({
    Expression<int>? id,
    Expression<int>? produitId,
    Expression<String>? type,
    Expression<int>? quantite,
    Expression<int>? ligneVenteId,
    Expression<int>? prixAchat,
    Expression<DateTime>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produitId != null) 'produit_id': produitId,
      if (type != null) 'type': type,
      if (quantite != null) 'quantite': quantite,
      if (ligneVenteId != null) 'ligne_vente_id': ligneVenteId,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (date != null) 'date': date,
    });
  }

  MouvementsStockCompanion copyWith({
    Value<int>? id,
    Value<int>? produitId,
    Value<TypeMouvement>? type,
    Value<int>? quantite,
    Value<int?>? ligneVenteId,
    Value<int?>? prixAchat,
    Value<DateTime>? date,
  }) {
    return MouvementsStockCompanion(
      id: id ?? this.id,
      produitId: produitId ?? this.produitId,
      type: type ?? this.type,
      quantite: quantite ?? this.quantite,
      ligneVenteId: ligneVenteId ?? this.ligneVenteId,
      prixAchat: prixAchat ?? this.prixAchat,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<int>(produitId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $MouvementsStockTable.$convertertype.toSql(type.value),
      );
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (ligneVenteId.present) {
      map['ligne_vente_id'] = Variable<int>(ligneVenteId.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<int>(prixAchat.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MouvementsStockCompanion(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('type: $type, ')
          ..write('quantite: $quantite, ')
          ..write('ligneVenteId: $ligneVenteId, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, Client> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioNomMeta = const VerificationMeta(
    'audioNom',
  );
  @override
  late final GeneratedColumn<String> audioNom = GeneratedColumn<String>(
    'audio_nom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom, audioNom, image, telephone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'client';
  @override
  VerificationContext validateIntegrity(
    Insertable<Client> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('audio_nom')) {
      context.handle(
        _audioNomMeta,
        audioNom.isAcceptableOrUnknown(data['audio_nom']!, _audioNomMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Client map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Client(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      audioNom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_nom'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class Client extends DataClass implements Insertable<Client> {
  final int id;
  final String nom;
  final String? audioNom;

  /// Photo ou dessin choisi.
  final String? image;
  final String? telephone;
  const Client({
    required this.id,
    required this.nom,
    this.audioNom,
    this.image,
    this.telephone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || audioNom != null) {
      map['audio_nom'] = Variable<String>(audioNom);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      nom: Value(nom),
      audioNom: audioNom == null && nullToAbsent
          ? const Value.absent()
          : Value(audioNom),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      audioNom: serializer.fromJson<String?>(json['audioNom']),
      image: serializer.fromJson<String?>(json['image']),
      telephone: serializer.fromJson<String?>(json['telephone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'audioNom': serializer.toJson<String?>(audioNom),
      'image': serializer.toJson<String?>(image),
      'telephone': serializer.toJson<String?>(telephone),
    };
  }

  Client copyWith({
    int? id,
    String? nom,
    Value<String?> audioNom = const Value.absent(),
    Value<String?> image = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
  }) => Client(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    audioNom: audioNom.present ? audioNom.value : this.audioNom,
    image: image.present ? image.value : this.image,
    telephone: telephone.present ? telephone.value : this.telephone,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      audioNom: data.audioNom.present ? data.audioNom.value : this.audioNom,
      image: data.image.present ? data.image.value : this.image,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('audioNom: $audioNom, ')
          ..write('image: $image, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, audioNom, image, telephone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.audioNom == this.audioNom &&
          other.image == this.image &&
          other.telephone == this.telephone);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> audioNom;
  final Value<String?> image;
  final Value<String?> telephone;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.audioNom = const Value.absent(),
    this.image = const Value.absent(),
    this.telephone = const Value.absent(),
  });
  ClientsCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.audioNom = const Value.absent(),
    this.image = const Value.absent(),
    this.telephone = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Client> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? audioNom,
    Expression<String>? image,
    Expression<String>? telephone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (audioNom != null) 'audio_nom': audioNom,
      if (image != null) 'image': image,
      if (telephone != null) 'telephone': telephone,
    });
  }

  ClientsCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<String?>? audioNom,
    Value<String?>? image,
    Value<String?>? telephone,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      audioNom: audioNom ?? this.audioNom,
      image: image ?? this.image,
      telephone: telephone ?? this.telephone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (audioNom.present) {
      map['audio_nom'] = Variable<String>(audioNom.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('audioNom: $audioNom, ')
          ..write('image: $image, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }
}

class $CreditsTable extends Credits with TableInfo<$CreditsTable, Credit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<int> clientId = GeneratedColumn<int>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES client (id)',
    ),
  );
  static const VerificationMeta _venteIdMeta = const VerificationMeta(
    'venteId',
  );
  @override
  late final GeneratedColumn<int> venteId = GeneratedColumn<int>(
    'vente_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES vente (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _dateRappelMeta = const VerificationMeta(
    'dateRappel',
  );
  @override
  late final GeneratedColumn<DateTime> dateRappel = GeneratedColumn<DateTime>(
    'date_rappel',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientId,
    venteId,
    montant,
    date,
    dateRappel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit';
  @override
  VerificationContext validateIntegrity(
    Insertable<Credit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('vente_id')) {
      context.handle(
        _venteIdMeta,
        venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta),
      );
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('date_rappel')) {
      context.handle(
        _dateRappelMeta,
        dateRappel.isAcceptableOrUnknown(data['date_rappel']!, _dateRappelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Credit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Credit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_id'],
      )!,
      venteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vente_id'],
      ),
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      dateRappel: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_rappel'],
      ),
    );
  }

  @override
  $CreditsTable createAlias(String alias) {
    return $CreditsTable(attachedDatabase, alias);
  }
}

class Credit extends DataClass implements Insertable<Credit> {
  final int id;
  final int clientId;
  final int? venteId;

  /// Seulement pour un crédit sans vente. Ce n'est pas le reste dû.
  final int? montant;
  final DateTime date;
  final DateTime? dateRappel;
  const Credit({
    required this.id,
    required this.clientId,
    this.venteId,
    this.montant,
    required this.date,
    this.dateRappel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_id'] = Variable<int>(clientId);
    if (!nullToAbsent || venteId != null) {
      map['vente_id'] = Variable<int>(venteId);
    }
    if (!nullToAbsent || montant != null) {
      map['montant'] = Variable<int>(montant);
    }
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || dateRappel != null) {
      map['date_rappel'] = Variable<DateTime>(dateRappel);
    }
    return map;
  }

  CreditsCompanion toCompanion(bool nullToAbsent) {
    return CreditsCompanion(
      id: Value(id),
      clientId: Value(clientId),
      venteId: venteId == null && nullToAbsent
          ? const Value.absent()
          : Value(venteId),
      montant: montant == null && nullToAbsent
          ? const Value.absent()
          : Value(montant),
      date: Value(date),
      dateRappel: dateRappel == null && nullToAbsent
          ? const Value.absent()
          : Value(dateRappel),
    );
  }

  factory Credit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Credit(
      id: serializer.fromJson<int>(json['id']),
      clientId: serializer.fromJson<int>(json['clientId']),
      venteId: serializer.fromJson<int?>(json['venteId']),
      montant: serializer.fromJson<int?>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
      dateRappel: serializer.fromJson<DateTime?>(json['dateRappel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientId': serializer.toJson<int>(clientId),
      'venteId': serializer.toJson<int?>(venteId),
      'montant': serializer.toJson<int?>(montant),
      'date': serializer.toJson<DateTime>(date),
      'dateRappel': serializer.toJson<DateTime?>(dateRappel),
    };
  }

  Credit copyWith({
    int? id,
    int? clientId,
    Value<int?> venteId = const Value.absent(),
    Value<int?> montant = const Value.absent(),
    DateTime? date,
    Value<DateTime?> dateRappel = const Value.absent(),
  }) => Credit(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    venteId: venteId.present ? venteId.value : this.venteId,
    montant: montant.present ? montant.value : this.montant,
    date: date ?? this.date,
    dateRappel: dateRappel.present ? dateRappel.value : this.dateRappel,
  );
  Credit copyWithCompanion(CreditsCompanion data) {
    return Credit(
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
      dateRappel: data.dateRappel.present
          ? data.dateRappel.value
          : this.dateRappel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Credit(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('venteId: $venteId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('dateRappel: $dateRappel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, clientId, venteId, montant, date, dateRappel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Credit &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.venteId == this.venteId &&
          other.montant == this.montant &&
          other.date == this.date &&
          other.dateRappel == this.dateRappel);
}

class CreditsCompanion extends UpdateCompanion<Credit> {
  final Value<int> id;
  final Value<int> clientId;
  final Value<int?> venteId;
  final Value<int?> montant;
  final Value<DateTime> date;
  final Value<DateTime?> dateRappel;
  const CreditsCompanion({
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.venteId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.dateRappel = const Value.absent(),
  });
  CreditsCompanion.insert({
    this.id = const Value.absent(),
    required int clientId,
    this.venteId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.dateRappel = const Value.absent(),
  }) : clientId = Value(clientId);
  static Insertable<Credit> custom({
    Expression<int>? id,
    Expression<int>? clientId,
    Expression<int>? venteId,
    Expression<int>? montant,
    Expression<DateTime>? date,
    Expression<DateTime>? dateRappel,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (venteId != null) 'vente_id': venteId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (dateRappel != null) 'date_rappel': dateRappel,
    });
  }

  CreditsCompanion copyWith({
    Value<int>? id,
    Value<int>? clientId,
    Value<int?>? venteId,
    Value<int?>? montant,
    Value<DateTime>? date,
    Value<DateTime?>? dateRappel,
  }) {
    return CreditsCompanion(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      venteId: venteId ?? this.venteId,
      montant: montant ?? this.montant,
      date: date ?? this.date,
      dateRappel: dateRappel ?? this.dateRappel,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<int>(clientId.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<int>(venteId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (dateRappel.present) {
      map['date_rappel'] = Variable<DateTime>(dateRappel.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditsCompanion(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('venteId: $venteId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('dateRappel: $dateRappel')
          ..write(')'))
        .toString();
  }
}

class $PaiementsTable extends Paiements
    with TableInfo<$PaiementsTable, Paiement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaiementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _creditIdMeta = const VerificationMeta(
    'creditId',
  );
  @override
  late final GeneratedColumn<int> creditId = GeneratedColumn<int>(
    'credit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _annulePaiementIdMeta = const VerificationMeta(
    'annulePaiementId',
  );
  @override
  late final GeneratedColumn<int> annulePaiementId = GeneratedColumn<int>(
    'annule_paiement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES paiement (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creditId,
    montant,
    date,
    annulePaiementId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paiement';
  @override
  VerificationContext validateIntegrity(
    Insertable<Paiement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('credit_id')) {
      context.handle(
        _creditIdMeta,
        creditId.isAcceptableOrUnknown(data['credit_id']!, _creditIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creditIdMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('annule_paiement_id')) {
      context.handle(
        _annulePaiementIdMeta,
        annulePaiementId.isAcceptableOrUnknown(
          data['annule_paiement_id']!,
          _annulePaiementIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paiement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paiement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      creditId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_id'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      annulePaiementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annule_paiement_id'],
      ),
    );
  }

  @override
  $PaiementsTable createAlias(String alias) {
    return $PaiementsTable(attachedDatabase, alias);
  }
}

class Paiement extends DataClass implements Insertable<Paiement> {
  final int id;
  final int creditId;
  final int montant;
  final DateTime date;
  final int? annulePaiementId;
  const Paiement({
    required this.id,
    required this.creditId,
    required this.montant,
    required this.date,
    this.annulePaiementId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['credit_id'] = Variable<int>(creditId);
    map['montant'] = Variable<int>(montant);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || annulePaiementId != null) {
      map['annule_paiement_id'] = Variable<int>(annulePaiementId);
    }
    return map;
  }

  PaiementsCompanion toCompanion(bool nullToAbsent) {
    return PaiementsCompanion(
      id: Value(id),
      creditId: Value(creditId),
      montant: Value(montant),
      date: Value(date),
      annulePaiementId: annulePaiementId == null && nullToAbsent
          ? const Value.absent()
          : Value(annulePaiementId),
    );
  }

  factory Paiement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paiement(
      id: serializer.fromJson<int>(json['id']),
      creditId: serializer.fromJson<int>(json['creditId']),
      montant: serializer.fromJson<int>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
      annulePaiementId: serializer.fromJson<int?>(json['annulePaiementId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'creditId': serializer.toJson<int>(creditId),
      'montant': serializer.toJson<int>(montant),
      'date': serializer.toJson<DateTime>(date),
      'annulePaiementId': serializer.toJson<int?>(annulePaiementId),
    };
  }

  Paiement copyWith({
    int? id,
    int? creditId,
    int? montant,
    DateTime? date,
    Value<int?> annulePaiementId = const Value.absent(),
  }) => Paiement(
    id: id ?? this.id,
    creditId: creditId ?? this.creditId,
    montant: montant ?? this.montant,
    date: date ?? this.date,
    annulePaiementId: annulePaiementId.present
        ? annulePaiementId.value
        : this.annulePaiementId,
  );
  Paiement copyWithCompanion(PaiementsCompanion data) {
    return Paiement(
      id: data.id.present ? data.id.value : this.id,
      creditId: data.creditId.present ? data.creditId.value : this.creditId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
      annulePaiementId: data.annulePaiementId.present
          ? data.annulePaiementId.value
          : this.annulePaiementId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paiement(')
          ..write('id: $id, ')
          ..write('creditId: $creditId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('annulePaiementId: $annulePaiementId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, creditId, montant, date, annulePaiementId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paiement &&
          other.id == this.id &&
          other.creditId == this.creditId &&
          other.montant == this.montant &&
          other.date == this.date &&
          other.annulePaiementId == this.annulePaiementId);
}

class PaiementsCompanion extends UpdateCompanion<Paiement> {
  final Value<int> id;
  final Value<int> creditId;
  final Value<int> montant;
  final Value<DateTime> date;
  final Value<int?> annulePaiementId;
  const PaiementsCompanion({
    this.id = const Value.absent(),
    this.creditId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.annulePaiementId = const Value.absent(),
  });
  PaiementsCompanion.insert({
    this.id = const Value.absent(),
    required int creditId,
    required int montant,
    this.date = const Value.absent(),
    this.annulePaiementId = const Value.absent(),
  }) : creditId = Value(creditId),
       montant = Value(montant);
  static Insertable<Paiement> custom({
    Expression<int>? id,
    Expression<int>? creditId,
    Expression<int>? montant,
    Expression<DateTime>? date,
    Expression<int>? annulePaiementId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creditId != null) 'credit_id': creditId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (annulePaiementId != null) 'annule_paiement_id': annulePaiementId,
    });
  }

  PaiementsCompanion copyWith({
    Value<int>? id,
    Value<int>? creditId,
    Value<int>? montant,
    Value<DateTime>? date,
    Value<int?>? annulePaiementId,
  }) {
    return PaiementsCompanion(
      id: id ?? this.id,
      creditId: creditId ?? this.creditId,
      montant: montant ?? this.montant,
      date: date ?? this.date,
      annulePaiementId: annulePaiementId ?? this.annulePaiementId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (creditId.present) {
      map['credit_id'] = Variable<int>(creditId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (annulePaiementId.present) {
      map['annule_paiement_id'] = Variable<int>(annulePaiementId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaiementsCompanion(')
          ..write('id: $id, ')
          ..write('creditId: $creditId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('annulePaiementId: $annulePaiementId')
          ..write(')'))
        .toString();
  }
}

class $CommandesVocalesTable extends CommandesVocales
    with TableInfo<$CommandesVocalesTable, CommandeVocaleNotee> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommandesVocalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _audioMeta = const VerificationMeta('audio');
  @override
  late final GeneratedColumn<String> audio = GeneratedColumn<String>(
    'audio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _texteMeta = const VerificationMeta('texte');
  @override
  late final GeneratedColumn<String> texte = GeneratedColumn<String>(
    'texte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decisionMeta = const VerificationMeta(
    'decision',
  );
  @override
  late final GeneratedColumn<String> decision = GeneratedColumn<String>(
    'decision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, audio, texte, decision];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commande_vocale';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommandeVocaleNotee> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('audio')) {
      context.handle(
        _audioMeta,
        audio.isAcceptableOrUnknown(data['audio']!, _audioMeta),
      );
    }
    if (data.containsKey('texte')) {
      context.handle(
        _texteMeta,
        texte.isAcceptableOrUnknown(data['texte']!, _texteMeta),
      );
    }
    if (data.containsKey('decision')) {
      context.handle(
        _decisionMeta,
        decision.isAcceptableOrUnknown(data['decision']!, _decisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommandeVocaleNotee map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommandeVocaleNotee(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      audio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio'],
      ),
      texte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texte'],
      ),
      decision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decision'],
      ),
    );
  }

  @override
  $CommandesVocalesTable createAlias(String alias) {
    return $CommandesVocalesTable(attachedDatabase, alias);
  }
}

class CommandeVocaleNotee extends DataClass
    implements Insertable<CommandeVocaleNotee> {
  final int id;
  final DateTime date;
  final String? audio;
  final String? texte;

  /// Décision prise, par exemple confirmée ou refusée (fixée par E6-S6).
  final String? decision;
  const CommandeVocaleNotee({
    required this.id,
    required this.date,
    this.audio,
    this.texte,
    this.decision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || audio != null) {
      map['audio'] = Variable<String>(audio);
    }
    if (!nullToAbsent || texte != null) {
      map['texte'] = Variable<String>(texte);
    }
    if (!nullToAbsent || decision != null) {
      map['decision'] = Variable<String>(decision);
    }
    return map;
  }

  CommandesVocalesCompanion toCompanion(bool nullToAbsent) {
    return CommandesVocalesCompanion(
      id: Value(id),
      date: Value(date),
      audio: audio == null && nullToAbsent
          ? const Value.absent()
          : Value(audio),
      texte: texte == null && nullToAbsent
          ? const Value.absent()
          : Value(texte),
      decision: decision == null && nullToAbsent
          ? const Value.absent()
          : Value(decision),
    );
  }

  factory CommandeVocaleNotee.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommandeVocaleNotee(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      audio: serializer.fromJson<String?>(json['audio']),
      texte: serializer.fromJson<String?>(json['texte']),
      decision: serializer.fromJson<String?>(json['decision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'audio': serializer.toJson<String?>(audio),
      'texte': serializer.toJson<String?>(texte),
      'decision': serializer.toJson<String?>(decision),
    };
  }

  CommandeVocaleNotee copyWith({
    int? id,
    DateTime? date,
    Value<String?> audio = const Value.absent(),
    Value<String?> texte = const Value.absent(),
    Value<String?> decision = const Value.absent(),
  }) => CommandeVocaleNotee(
    id: id ?? this.id,
    date: date ?? this.date,
    audio: audio.present ? audio.value : this.audio,
    texte: texte.present ? texte.value : this.texte,
    decision: decision.present ? decision.value : this.decision,
  );
  CommandeVocaleNotee copyWithCompanion(CommandesVocalesCompanion data) {
    return CommandeVocaleNotee(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      audio: data.audio.present ? data.audio.value : this.audio,
      texte: data.texte.present ? data.texte.value : this.texte,
      decision: data.decision.present ? data.decision.value : this.decision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommandeVocaleNotee(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('audio: $audio, ')
          ..write('texte: $texte, ')
          ..write('decision: $decision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, audio, texte, decision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommandeVocaleNotee &&
          other.id == this.id &&
          other.date == this.date &&
          other.audio == this.audio &&
          other.texte == this.texte &&
          other.decision == this.decision);
}

class CommandesVocalesCompanion extends UpdateCompanion<CommandeVocaleNotee> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String?> audio;
  final Value<String?> texte;
  final Value<String?> decision;
  const CommandesVocalesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.audio = const Value.absent(),
    this.texte = const Value.absent(),
    this.decision = const Value.absent(),
  });
  CommandesVocalesCompanion.insert({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.audio = const Value.absent(),
    this.texte = const Value.absent(),
    this.decision = const Value.absent(),
  });
  static Insertable<CommandeVocaleNotee> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? audio,
    Expression<String>? texte,
    Expression<String>? decision,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (audio != null) 'audio': audio,
      if (texte != null) 'texte': texte,
      if (decision != null) 'decision': decision,
    });
  }

  CommandesVocalesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String?>? audio,
    Value<String?>? texte,
    Value<String?>? decision,
  }) {
    return CommandesVocalesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      audio: audio ?? this.audio,
      texte: texte ?? this.texte,
      decision: decision ?? this.decision,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (audio.present) {
      map['audio'] = Variable<String>(audio.value);
    }
    if (texte.present) {
      map['texte'] = Variable<String>(texte.value);
    }
    if (decision.present) {
      map['decision'] = Variable<String>(decision.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandesVocalesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('audio: $audio, ')
          ..write('texte: $texte, ')
          ..write('decision: $decision')
          ..write(')'))
        .toString();
  }
}

class $DernieresActionsTable extends DernieresActions
    with TableInfo<$DernieresActionsTable, DerniereActionNotee> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DernieresActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypeAction, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypeAction>($DernieresActionsTable.$convertertype);
  static const VerificationMeta _donneesMeta = const VerificationMeta(
    'donnees',
  );
  @override
  late final GeneratedColumn<String> donnees = GeneratedColumn<String>(
    'donnees',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, type, donnees];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'derniere_action';
  @override
  VerificationContext validateIntegrity(
    Insertable<DerniereActionNotee> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('donnees')) {
      context.handle(
        _donneesMeta,
        donnees.isAcceptableOrUnknown(data['donnees']!, _donneesMeta),
      );
    } else if (isInserting) {
      context.missing(_donneesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DerniereActionNotee map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DerniereActionNotee(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $DernieresActionsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      donnees: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}donnees'],
      )!,
    );
  }

  @override
  $DernieresActionsTable createAlias(String alias) {
    return $DernieresActionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TypeAction, String, String> $convertertype =
      const EnumNameConverter<TypeAction>(TypeAction.values);
}

class DerniereActionNotee extends DataClass
    implements Insertable<DerniereActionNotee> {
  final int id;
  final TypeAction type;

  /// JSON : ce qu'on montre avant d'annuler et l'événement inverse à écrire.
  final String donnees;
  const DerniereActionNotee({
    required this.id,
    required this.type,
    required this.donnees,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $DernieresActionsTable.$convertertype.toSql(type),
      );
    }
    map['donnees'] = Variable<String>(donnees);
    return map;
  }

  DernieresActionsCompanion toCompanion(bool nullToAbsent) {
    return DernieresActionsCompanion(
      id: Value(id),
      type: Value(type),
      donnees: Value(donnees),
    );
  }

  factory DerniereActionNotee.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DerniereActionNotee(
      id: serializer.fromJson<int>(json['id']),
      type: $DernieresActionsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      donnees: serializer.fromJson<String>(json['donnees']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $DernieresActionsTable.$convertertype.toJson(type),
      ),
      'donnees': serializer.toJson<String>(donnees),
    };
  }

  DerniereActionNotee copyWith({int? id, TypeAction? type, String? donnees}) =>
      DerniereActionNotee(
        id: id ?? this.id,
        type: type ?? this.type,
        donnees: donnees ?? this.donnees,
      );
  DerniereActionNotee copyWithCompanion(DernieresActionsCompanion data) {
    return DerniereActionNotee(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      donnees: data.donnees.present ? data.donnees.value : this.donnees,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DerniereActionNotee(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('donnees: $donnees')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, donnees);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DerniereActionNotee &&
          other.id == this.id &&
          other.type == this.type &&
          other.donnees == this.donnees);
}

class DernieresActionsCompanion extends UpdateCompanion<DerniereActionNotee> {
  final Value<int> id;
  final Value<TypeAction> type;
  final Value<String> donnees;
  const DernieresActionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.donnees = const Value.absent(),
  });
  DernieresActionsCompanion.insert({
    this.id = const Value.absent(),
    required TypeAction type,
    required String donnees,
  }) : type = Value(type),
       donnees = Value(donnees);
  static Insertable<DerniereActionNotee> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? donnees,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (donnees != null) 'donnees': donnees,
    });
  }

  DernieresActionsCompanion copyWith({
    Value<int>? id,
    Value<TypeAction>? type,
    Value<String>? donnees,
  }) {
    return DernieresActionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      donnees: donnees ?? this.donnees,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $DernieresActionsTable.$convertertype.toSql(type.value),
      );
    }
    if (donnees.present) {
      map['donnees'] = Variable<String>(donnees.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DernieresActionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('donnees: $donnees')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storeNameMeta = const VerificationMeta(
    'storeName',
  );
  @override
  late final GeneratedColumn<String> storeName = GeneratedColumn<String>(
    'store_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Ma Boutique'),
  );
  static const VerificationMeta _storePhoneMeta = const VerificationMeta(
    'storePhone',
  );
  @override
  late final GeneratedColumn<String> storePhone = GeneratedColumn<String>(
    'store_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReportResetMeta = const VerificationMeta(
    'lastReportReset',
  );
  @override
  late final GeneratedColumn<DateTime> lastReportReset =
      GeneratedColumn<DateTime>(
        'last_report_reset',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('FCFA'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fr'),
  );
  static const VerificationMeta _allowNegativeStockMeta =
      const VerificationMeta('allowNegativeStock');
  @override
  late final GeneratedColumn<bool> allowNegativeStock = GeneratedColumn<bool>(
    'allow_negative_stock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_negative_stock" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeName,
    storePhone,
    lastReportReset,
    currency,
    language,
    allowNegativeStock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_name')) {
      context.handle(
        _storeNameMeta,
        storeName.isAcceptableOrUnknown(data['store_name']!, _storeNameMeta),
      );
    }
    if (data.containsKey('store_phone')) {
      context.handle(
        _storePhoneMeta,
        storePhone.isAcceptableOrUnknown(data['store_phone']!, _storePhoneMeta),
      );
    }
    if (data.containsKey('last_report_reset')) {
      context.handle(
        _lastReportResetMeta,
        lastReportReset.isAcceptableOrUnknown(
          data['last_report_reset']!,
          _lastReportResetMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('allow_negative_stock')) {
      context.handle(
        _allowNegativeStockMeta,
        allowNegativeStock.isAcceptableOrUnknown(
          data['allow_negative_stock']!,
          _allowNegativeStockMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      storeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_name'],
      )!,
      storePhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_phone'],
      ),
      lastReportReset: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_report_reset'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      allowNegativeStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_negative_stock'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String storeName;
  final String? storePhone;

  /// Début de la période affichée par défaut dans le point.
  final DateTime? lastReportReset;
  final String currency;
  final String language;
  final bool allowNegativeStock;
  const AppSetting({
    required this.id,
    required this.storeName,
    this.storePhone,
    this.lastReportReset,
    required this.currency,
    required this.language,
    required this.allowNegativeStock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['store_name'] = Variable<String>(storeName);
    if (!nullToAbsent || storePhone != null) {
      map['store_phone'] = Variable<String>(storePhone);
    }
    if (!nullToAbsent || lastReportReset != null) {
      map['last_report_reset'] = Variable<DateTime>(lastReportReset);
    }
    map['currency'] = Variable<String>(currency);
    map['language'] = Variable<String>(language);
    map['allow_negative_stock'] = Variable<bool>(allowNegativeStock);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      storeName: Value(storeName),
      storePhone: storePhone == null && nullToAbsent
          ? const Value.absent()
          : Value(storePhone),
      lastReportReset: lastReportReset == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReportReset),
      currency: Value(currency),
      language: Value(language),
      allowNegativeStock: Value(allowNegativeStock),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      storeName: serializer.fromJson<String>(json['storeName']),
      storePhone: serializer.fromJson<String?>(json['storePhone']),
      lastReportReset: serializer.fromJson<DateTime?>(json['lastReportReset']),
      currency: serializer.fromJson<String>(json['currency']),
      language: serializer.fromJson<String>(json['language']),
      allowNegativeStock: serializer.fromJson<bool>(json['allowNegativeStock']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storeName': serializer.toJson<String>(storeName),
      'storePhone': serializer.toJson<String?>(storePhone),
      'lastReportReset': serializer.toJson<DateTime?>(lastReportReset),
      'currency': serializer.toJson<String>(currency),
      'language': serializer.toJson<String>(language),
      'allowNegativeStock': serializer.toJson<bool>(allowNegativeStock),
    };
  }

  AppSetting copyWith({
    int? id,
    String? storeName,
    Value<String?> storePhone = const Value.absent(),
    Value<DateTime?> lastReportReset = const Value.absent(),
    String? currency,
    String? language,
    bool? allowNegativeStock,
  }) => AppSetting(
    id: id ?? this.id,
    storeName: storeName ?? this.storeName,
    storePhone: storePhone.present ? storePhone.value : this.storePhone,
    lastReportReset: lastReportReset.present
        ? lastReportReset.value
        : this.lastReportReset,
    currency: currency ?? this.currency,
    language: language ?? this.language,
    allowNegativeStock: allowNegativeStock ?? this.allowNegativeStock,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      storeName: data.storeName.present ? data.storeName.value : this.storeName,
      storePhone: data.storePhone.present
          ? data.storePhone.value
          : this.storePhone,
      lastReportReset: data.lastReportReset.present
          ? data.lastReportReset.value
          : this.lastReportReset,
      currency: data.currency.present ? data.currency.value : this.currency,
      language: data.language.present ? data.language.value : this.language,
      allowNegativeStock: data.allowNegativeStock.present
          ? data.allowNegativeStock.value
          : this.allowNegativeStock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('storePhone: $storePhone, ')
          ..write('lastReportReset: $lastReportReset, ')
          ..write('currency: $currency, ')
          ..write('language: $language, ')
          ..write('allowNegativeStock: $allowNegativeStock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeName,
    storePhone,
    lastReportReset,
    currency,
    language,
    allowNegativeStock,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.storeName == this.storeName &&
          other.storePhone == this.storePhone &&
          other.lastReportReset == this.lastReportReset &&
          other.currency == this.currency &&
          other.language == this.language &&
          other.allowNegativeStock == this.allowNegativeStock);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String> storeName;
  final Value<String?> storePhone;
  final Value<DateTime?> lastReportReset;
  final Value<String> currency;
  final Value<String> language;
  final Value<bool> allowNegativeStock;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.storePhone = const Value.absent(),
    this.lastReportReset = const Value.absent(),
    this.currency = const Value.absent(),
    this.language = const Value.absent(),
    this.allowNegativeStock = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.storePhone = const Value.absent(),
    this.lastReportReset = const Value.absent(),
    this.currency = const Value.absent(),
    this.language = const Value.absent(),
    this.allowNegativeStock = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? storeName,
    Expression<String>? storePhone,
    Expression<DateTime>? lastReportReset,
    Expression<String>? currency,
    Expression<String>? language,
    Expression<bool>? allowNegativeStock,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeName != null) 'store_name': storeName,
      if (storePhone != null) 'store_phone': storePhone,
      if (lastReportReset != null) 'last_report_reset': lastReportReset,
      if (currency != null) 'currency': currency,
      if (language != null) 'language': language,
      if (allowNegativeStock != null)
        'allow_negative_stock': allowNegativeStock,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? storeName,
    Value<String?>? storePhone,
    Value<DateTime?>? lastReportReset,
    Value<String>? currency,
    Value<String>? language,
    Value<bool>? allowNegativeStock,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      storePhone: storePhone ?? this.storePhone,
      lastReportReset: lastReportReset ?? this.lastReportReset,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      allowNegativeStock: allowNegativeStock ?? this.allowNegativeStock,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storeName.present) {
      map['store_name'] = Variable<String>(storeName.value);
    }
    if (storePhone.present) {
      map['store_phone'] = Variable<String>(storePhone.value);
    }
    if (lastReportReset.present) {
      map['last_report_reset'] = Variable<DateTime>(lastReportReset.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (allowNegativeStock.present) {
      map['allow_negative_stock'] = Variable<bool>(allowNegativeStock.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('storePhone: $storePhone, ')
          ..write('lastReportReset: $lastReportReset, ')
          ..write('currency: $currency, ')
          ..write('language: $language, ')
          ..write('allowNegativeStock: $allowNegativeStock')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProduitsTable produits = $ProduitsTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  late final $PrixTable prix = $PrixTable(this);
  late final $VentesTable ventes = $VentesTable(this);
  late final $LignesVenteTable lignesVente = $LignesVenteTable(this);
  late final $MouvementsStockTable mouvementsStock = $MouvementsStockTable(
    this,
  );
  late final $ClientsTable clients = $ClientsTable(this);
  late final $CreditsTable credits = $CreditsTable(this);
  late final $PaiementsTable paiements = $PaiementsTable(this);
  late final $CommandesVocalesTable commandesVocales = $CommandesVocalesTable(
    this,
  );
  late final $DernieresActionsTable dernieresActions = $DernieresActionsTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    produits,
    photos,
    prix,
    ventes,
    lignesVente,
    mouvementsStock,
    clients,
    credits,
    paiements,
    commandesVocales,
    dernieresActions,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categorie',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('produit', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      required String nom,
      Value<String?> sticker,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      Value<String> nom,
      Value<String?> sticker,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Categorie> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProduitsTable, List<Produit>> _produitsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.produits,
    aliasName: $_aliasNameGenerator(db.categories.id, db.produits.categorieId),
  );

  $$ProduitsTableProcessedTableManager get produitsRefs {
    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.categorieId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_produitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sticker => $composableBuilder(
    column: $table.sticker,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> produitsRefs(
    Expression<bool> Function($$ProduitsTableFilterComposer f) f,
  ) {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.categorieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sticker => $composableBuilder(
    column: $table.sticker,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get sticker =>
      $composableBuilder(column: $table.sticker, builder: (column) => column);

  Expression<T> produitsRefs<T extends Object>(
    Expression<T> Function($$ProduitsTableAnnotationComposer a) f,
  ) {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.categorieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Categorie,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Categorie, $$CategoriesTableReferences),
          Categorie,
          PrefetchHooks Function({bool produitsRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> sticker = const Value.absent(),
              }) => CategoriesCompanion(id: id, nom: nom, sticker: sticker),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String?> sticker = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                nom: nom,
                sticker: sticker,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (produitsRefs) db.produits],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (produitsRefs)
                    await $_getPrefetchedData<
                      Categorie,
                      $CategoriesTable,
                      Produit
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._produitsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).produitsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.categorieId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Categorie,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Categorie, $$CategoriesTableReferences),
      Categorie,
      PrefetchHooks Function({bool produitsRefs})
    >;
typedef $$ProduitsTableCreateCompanionBuilder =
    ProduitsCompanion Function({
      Value<int> id,
      required String nom,
      Value<String?> nomADire,
      Value<String?> audioNom,
      Value<int?> categorieId,
      Value<String> unite,
      Value<int> seuil,
      Value<DateTime> creeLe,
      Value<DateTime?> archiveLe,
    });
typedef $$ProduitsTableUpdateCompanionBuilder =
    ProduitsCompanion Function({
      Value<int> id,
      Value<String> nom,
      Value<String?> nomADire,
      Value<String?> audioNom,
      Value<int?> categorieId,
      Value<String> unite,
      Value<int> seuil,
      Value<DateTime> creeLe,
      Value<DateTime?> archiveLe,
    });

final class $$ProduitsTableReferences
    extends BaseReferences<_$AppDatabase, $ProduitsTable, Produit> {
  $$ProduitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categorieIdTable(_$AppDatabase db) =>
      db.categories.createAlias(
        $_aliasNameGenerator(db.produits.categorieId, db.categories.id),
      );

  $$CategoriesTableProcessedTableManager? get categorieId {
    final $_column = $_itemColumn<int>('categorie_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categorieIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PhotosTable, List<Photo>> _photosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.photos,
    aliasName: $_aliasNameGenerator(db.produits.id, db.photos.produitId),
  );

  $$PhotosTableProcessedTableManager get photosRefs {
    final manager = $$PhotosTableTableManager(
      $_db,
      $_db.photos,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_photosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrixTable, List<PrixDate>> _prixRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prix,
    aliasName: $_aliasNameGenerator(db.produits.id, db.prix.produitId),
  );

  $$PrixTableProcessedTableManager get prixRefs {
    final manager = $$PrixTableTableManager(
      $_db,
      $_db.prix,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_prixRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LignesVenteTable, List<LigneVente>>
  _lignesVenteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesVente,
    aliasName: $_aliasNameGenerator(db.produits.id, db.lignesVente.produitId),
  );

  $$LignesVenteTableProcessedTableManager get lignesVenteRefs {
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesVenteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MouvementsStockTable, List<MouvementStock>>
  _mouvementsStockRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mouvementsStock,
    aliasName: $_aliasNameGenerator(
      db.produits.id,
      db.mouvementsStock.produitId,
    ),
  );

  $$MouvementsStockTableProcessedTableManager get mouvementsStockRefs {
    final manager = $$MouvementsStockTableTableManager(
      $_db,
      $_db.mouvementsStock,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _mouvementsStockRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProduitsTableFilterComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomADire => $composableBuilder(
    column: $table.nomADire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioNom => $composableBuilder(
    column: $table.audioNom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seuil => $composableBuilder(
    column: $table.seuil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archiveLe => $composableBuilder(
    column: $table.archiveLe,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categorieId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> photosRefs(
    Expression<bool> Function($$PhotosTableFilterComposer f) f,
  ) {
    final $$PhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableFilterComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prixRefs(
    Expression<bool> Function($$PrixTableFilterComposer f) f,
  ) {
    final $$PrixTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prix,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrixTableFilterComposer(
            $db: $db,
            $table: $db.prix,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lignesVenteRefs(
    Expression<bool> Function($$LignesVenteTableFilterComposer f) f,
  ) {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mouvementsStockRefs(
    Expression<bool> Function($$MouvementsStockTableFilterComposer f) f,
  ) {
    final $$MouvementsStockTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsStock,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsStockTableFilterComposer(
            $db: $db,
            $table: $db.mouvementsStock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomADire => $composableBuilder(
    column: $table.nomADire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioNom => $composableBuilder(
    column: $table.audioNom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seuil => $composableBuilder(
    column: $table.seuil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creeLe => $composableBuilder(
    column: $table.creeLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archiveLe => $composableBuilder(
    column: $table.archiveLe,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categorieId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProduitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get nomADire =>
      $composableBuilder(column: $table.nomADire, builder: (column) => column);

  GeneratedColumn<String> get audioNom =>
      $composableBuilder(column: $table.audioNom, builder: (column) => column);

  GeneratedColumn<String> get unite =>
      $composableBuilder(column: $table.unite, builder: (column) => column);

  GeneratedColumn<int> get seuil =>
      $composableBuilder(column: $table.seuil, builder: (column) => column);

  GeneratedColumn<DateTime> get creeLe =>
      $composableBuilder(column: $table.creeLe, builder: (column) => column);

  GeneratedColumn<DateTime> get archiveLe =>
      $composableBuilder(column: $table.archiveLe, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categorieId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> photosRefs<T extends Object>(
    Expression<T> Function($$PhotosTableAnnotationComposer a) f,
  ) {
    final $$PhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prixRefs<T extends Object>(
    Expression<T> Function($$PrixTableAnnotationComposer a) f,
  ) {
    final $$PrixTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prix,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrixTableAnnotationComposer(
            $db: $db,
            $table: $db.prix,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lignesVenteRefs<T extends Object>(
    Expression<T> Function($$LignesVenteTableAnnotationComposer a) f,
  ) {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mouvementsStockRefs<T extends Object>(
    Expression<T> Function($$MouvementsStockTableAnnotationComposer a) f,
  ) {
    final $$MouvementsStockTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsStock,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsStockTableAnnotationComposer(
            $db: $db,
            $table: $db.mouvementsStock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProduitsTable,
          Produit,
          $$ProduitsTableFilterComposer,
          $$ProduitsTableOrderingComposer,
          $$ProduitsTableAnnotationComposer,
          $$ProduitsTableCreateCompanionBuilder,
          $$ProduitsTableUpdateCompanionBuilder,
          (Produit, $$ProduitsTableReferences),
          Produit,
          PrefetchHooks Function({
            bool categorieId,
            bool photosRefs,
            bool prixRefs,
            bool lignesVenteRefs,
            bool mouvementsStockRefs,
          })
        > {
  $$ProduitsTableTableManager(_$AppDatabase db, $ProduitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> nomADire = const Value.absent(),
                Value<String?> audioNom = const Value.absent(),
                Value<int?> categorieId = const Value.absent(),
                Value<String> unite = const Value.absent(),
                Value<int> seuil = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
                Value<DateTime?> archiveLe = const Value.absent(),
              }) => ProduitsCompanion(
                id: id,
                nom: nom,
                nomADire: nomADire,
                audioNom: audioNom,
                categorieId: categorieId,
                unite: unite,
                seuil: seuil,
                creeLe: creeLe,
                archiveLe: archiveLe,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String?> nomADire = const Value.absent(),
                Value<String?> audioNom = const Value.absent(),
                Value<int?> categorieId = const Value.absent(),
                Value<String> unite = const Value.absent(),
                Value<int> seuil = const Value.absent(),
                Value<DateTime> creeLe = const Value.absent(),
                Value<DateTime?> archiveLe = const Value.absent(),
              }) => ProduitsCompanion.insert(
                id: id,
                nom: nom,
                nomADire: nomADire,
                audioNom: audioNom,
                categorieId: categorieId,
                unite: unite,
                seuil: seuil,
                creeLe: creeLe,
                archiveLe: archiveLe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProduitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categorieId = false,
                photosRefs = false,
                prixRefs = false,
                lignesVenteRefs = false,
                mouvementsStockRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (photosRefs) db.photos,
                    if (prixRefs) db.prix,
                    if (lignesVenteRefs) db.lignesVente,
                    if (mouvementsStockRefs) db.mouvementsStock,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categorieId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categorieId,
                                    referencedTable: $$ProduitsTableReferences
                                        ._categorieIdTable(db),
                                    referencedColumn: $$ProduitsTableReferences
                                        ._categorieIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (photosRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          Photo
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._photosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).photosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (prixRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          PrixDate
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._prixRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(db, table, p0).prixRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (lignesVenteRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          LigneVente
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._lignesVenteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesVenteRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (mouvementsStockRefs)
                        await $_getPrefetchedData<
                          Produit,
                          $ProduitsTable,
                          MouvementStock
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._mouvementsStockRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).mouvementsStockRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.produitId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProduitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProduitsTable,
      Produit,
      $$ProduitsTableFilterComposer,
      $$ProduitsTableOrderingComposer,
      $$ProduitsTableAnnotationComposer,
      $$ProduitsTableCreateCompanionBuilder,
      $$ProduitsTableUpdateCompanionBuilder,
      (Produit, $$ProduitsTableReferences),
      Produit,
      PrefetchHooks Function({
        bool categorieId,
        bool photosRefs,
        bool prixRefs,
        bool lignesVenteRefs,
        bool mouvementsStockRefs,
      })
    >;
typedef $$PhotosTableCreateCompanionBuilder =
    PhotosCompanion Function({
      Value<int> id,
      required int produitId,
      required String chemin,
      required int position,
    });
typedef $$PhotosTableUpdateCompanionBuilder =
    PhotosCompanion Function({
      Value<int> id,
      Value<int> produitId,
      Value<String> chemin,
      Value<int> position,
    });

final class $$PhotosTableReferences
    extends BaseReferences<_$AppDatabase, $PhotosTable, Photo> {
  $$PhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProduitsTable _produitIdTable(_$AppDatabase db) => db.produits
      .createAlias($_aliasNameGenerator(db.photos.produitId, db.produits.id));

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chemin => $composableBuilder(
    column: $table.chemin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chemin => $composableBuilder(
    column: $table.chemin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chemin =>
      $composableBuilder(column: $table.chemin, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotosTable,
          Photo,
          $$PhotosTableFilterComposer,
          $$PhotosTableOrderingComposer,
          $$PhotosTableAnnotationComposer,
          $$PhotosTableCreateCompanionBuilder,
          $$PhotosTableUpdateCompanionBuilder,
          (Photo, $$PhotosTableReferences),
          Photo,
          PrefetchHooks Function({bool produitId})
        > {
  $$PhotosTableTableManager(_$AppDatabase db, $PhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<String> chemin = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => PhotosCompanion(
                id: id,
                produitId: produitId,
                chemin: chemin,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produitId,
                required String chemin,
                required int position,
              }) => PhotosCompanion.insert(
                id: id,
                produitId: produitId,
                chemin: chemin,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PhotosTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({produitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (produitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produitId,
                                referencedTable: $$PhotosTableReferences
                                    ._produitIdTable(db),
                                referencedColumn: $$PhotosTableReferences
                                    ._produitIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotosTable,
      Photo,
      $$PhotosTableFilterComposer,
      $$PhotosTableOrderingComposer,
      $$PhotosTableAnnotationComposer,
      $$PhotosTableCreateCompanionBuilder,
      $$PhotosTableUpdateCompanionBuilder,
      (Photo, $$PhotosTableReferences),
      Photo,
      PrefetchHooks Function({bool produitId})
    >;
typedef $$PrixTableCreateCompanionBuilder =
    PrixCompanion Function({
      Value<int> id,
      required int produitId,
      required int montant,
      Value<DateTime> date,
    });
typedef $$PrixTableUpdateCompanionBuilder =
    PrixCompanion Function({
      Value<int> id,
      Value<int> produitId,
      Value<int> montant,
      Value<DateTime> date,
    });

final class $$PrixTableReferences
    extends BaseReferences<_$AppDatabase, $PrixTable, PrixDate> {
  $$PrixTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProduitsTable _produitIdTable(_$AppDatabase db) => db.produits
      .createAlias($_aliasNameGenerator(db.prix.produitId, db.produits.id));

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrixTableFilterComposer extends Composer<_$AppDatabase, $PrixTable> {
  $$PrixTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrixTableOrderingComposer extends Composer<_$AppDatabase, $PrixTable> {
  $$PrixTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrixTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrixTable> {
  $$PrixTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrixTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrixTable,
          PrixDate,
          $$PrixTableFilterComposer,
          $$PrixTableOrderingComposer,
          $$PrixTableAnnotationComposer,
          $$PrixTableCreateCompanionBuilder,
          $$PrixTableUpdateCompanionBuilder,
          (PrixDate, $$PrixTableReferences),
          PrixDate,
          PrefetchHooks Function({bool produitId})
        > {
  $$PrixTableTableManager(_$AppDatabase db, $PrixTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrixTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrixTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrixTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => PrixCompanion(
                id: id,
                produitId: produitId,
                montant: montant,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produitId,
                required int montant,
                Value<DateTime> date = const Value.absent(),
              }) => PrixCompanion.insert(
                id: id,
                produitId: produitId,
                montant: montant,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PrixTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({produitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (produitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produitId,
                                referencedTable: $$PrixTableReferences
                                    ._produitIdTable(db),
                                referencedColumn: $$PrixTableReferences
                                    ._produitIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PrixTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrixTable,
      PrixDate,
      $$PrixTableFilterComposer,
      $$PrixTableOrderingComposer,
      $$PrixTableAnnotationComposer,
      $$PrixTableCreateCompanionBuilder,
      $$PrixTableUpdateCompanionBuilder,
      (PrixDate, $$PrixTableReferences),
      PrixDate,
      PrefetchHooks Function({bool produitId})
    >;
typedef $$VentesTableCreateCompanionBuilder =
    VentesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<DateTime?> annuleeLe,
    });
typedef $$VentesTableUpdateCompanionBuilder =
    VentesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<DateTime?> annuleeLe,
    });

final class $$VentesTableReferences
    extends BaseReferences<_$AppDatabase, $VentesTable, Vente> {
  $$VentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LignesVenteTable, List<LigneVente>>
  _lignesVenteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesVente,
    aliasName: $_aliasNameGenerator(db.ventes.id, db.lignesVente.venteId),
  );

  $$LignesVenteTableProcessedTableManager get lignesVenteRefs {
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.venteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesVenteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CreditsTable, List<Credit>> _creditsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.credits,
    aliasName: $_aliasNameGenerator(db.ventes.id, db.credits.venteId),
  );

  $$CreditsTableProcessedTableManager get creditsRefs {
    final manager = $$CreditsTableTableManager(
      $_db,
      $_db.credits,
    ).filter((f) => f.venteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_creditsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VentesTableFilterComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get annuleeLe => $composableBuilder(
    column: $table.annuleeLe,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> lignesVenteRefs(
    Expression<bool> Function($$LignesVenteTableFilterComposer f) f,
  ) {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> creditsRefs(
    Expression<bool> Function($$CreditsTableFilterComposer f) f,
  ) {
    final $$CreditsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableFilterComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VentesTableOrderingComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get annuleeLe => $composableBuilder(
    column: $table.annuleeLe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VentesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get annuleeLe =>
      $composableBuilder(column: $table.annuleeLe, builder: (column) => column);

  Expression<T> lignesVenteRefs<T extends Object>(
    Expression<T> Function($$LignesVenteTableAnnotationComposer a) f,
  ) {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> creditsRefs<T extends Object>(
    Expression<T> Function($$CreditsTableAnnotationComposer a) f,
  ) {
    final $$CreditsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableAnnotationComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VentesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VentesTable,
          Vente,
          $$VentesTableFilterComposer,
          $$VentesTableOrderingComposer,
          $$VentesTableAnnotationComposer,
          $$VentesTableCreateCompanionBuilder,
          $$VentesTableUpdateCompanionBuilder,
          (Vente, $$VentesTableReferences),
          Vente,
          PrefetchHooks Function({bool lignesVenteRefs, bool creditsRefs})
        > {
  $$VentesTableTableManager(_$AppDatabase db, $VentesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> annuleeLe = const Value.absent(),
              }) => VentesCompanion(id: id, date: date, annuleeLe: annuleeLe),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> annuleeLe = const Value.absent(),
              }) => VentesCompanion.insert(
                id: id,
                date: date,
                annuleeLe: annuleeLe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$VentesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({lignesVenteRefs = false, creditsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lignesVenteRefs) db.lignesVente,
                    if (creditsRefs) db.credits,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lignesVenteRefs)
                        await $_getPrefetchedData<
                          Vente,
                          $VentesTable,
                          LigneVente
                        >(
                          currentTable: table,
                          referencedTable: $$VentesTableReferences
                              ._lignesVenteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VentesTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesVenteRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.venteId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (creditsRefs)
                        await $_getPrefetchedData<Vente, $VentesTable, Credit>(
                          currentTable: table,
                          referencedTable: $$VentesTableReferences
                              ._creditsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VentesTableReferences(
                                db,
                                table,
                                p0,
                              ).creditsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.venteId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VentesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VentesTable,
      Vente,
      $$VentesTableFilterComposer,
      $$VentesTableOrderingComposer,
      $$VentesTableAnnotationComposer,
      $$VentesTableCreateCompanionBuilder,
      $$VentesTableUpdateCompanionBuilder,
      (Vente, $$VentesTableReferences),
      Vente,
      PrefetchHooks Function({bool lignesVenteRefs, bool creditsRefs})
    >;
typedef $$LignesVenteTableCreateCompanionBuilder =
    LignesVenteCompanion Function({
      Value<int> id,
      required int venteId,
      required int produitId,
      required int quantite,
      required int prixUnitaire,
    });
typedef $$LignesVenteTableUpdateCompanionBuilder =
    LignesVenteCompanion Function({
      Value<int> id,
      Value<int> venteId,
      Value<int> produitId,
      Value<int> quantite,
      Value<int> prixUnitaire,
    });

final class $$LignesVenteTableReferences
    extends BaseReferences<_$AppDatabase, $LignesVenteTable, LigneVente> {
  $$LignesVenteTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VentesTable _venteIdTable(_$AppDatabase db) => db.ventes.createAlias(
    $_aliasNameGenerator(db.lignesVente.venteId, db.ventes.id),
  );

  $$VentesTableProcessedTableManager get venteId {
    final $_column = $_itemColumn<int>('vente_id')!;

    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_venteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias(
        $_aliasNameGenerator(db.lignesVente.produitId, db.produits.id),
      );

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MouvementsStockTable, List<MouvementStock>>
  _mouvementsStockRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mouvementsStock,
    aliasName: $_aliasNameGenerator(
      db.lignesVente.id,
      db.mouvementsStock.ligneVenteId,
    ),
  );

  $$MouvementsStockTableProcessedTableManager get mouvementsStockRefs {
    final manager = $$MouvementsStockTableTableManager(
      $_db,
      $_db.mouvementsStock,
    ).filter((f) => f.ligneVenteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _mouvementsStockRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LignesVenteTableFilterComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  $$VentesTableFilterComposer get venteId {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mouvementsStockRefs(
    Expression<bool> Function($$MouvementsStockTableFilterComposer f) f,
  ) {
    final $$MouvementsStockTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsStock,
      getReferencedColumn: (t) => t.ligneVenteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsStockTableFilterComposer(
            $db: $db,
            $table: $db.mouvementsStock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LignesVenteTableOrderingComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  $$VentesTableOrderingComposer get venteId {
    final $$VentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableOrderingComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesVenteTableAnnotationComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => column,
  );

  $$VentesTableAnnotationComposer get venteId {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mouvementsStockRefs<T extends Object>(
    Expression<T> Function($$MouvementsStockTableAnnotationComposer a) f,
  ) {
    final $$MouvementsStockTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsStock,
      getReferencedColumn: (t) => t.ligneVenteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsStockTableAnnotationComposer(
            $db: $db,
            $table: $db.mouvementsStock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LignesVenteTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LignesVenteTable,
          LigneVente,
          $$LignesVenteTableFilterComposer,
          $$LignesVenteTableOrderingComposer,
          $$LignesVenteTableAnnotationComposer,
          $$LignesVenteTableCreateCompanionBuilder,
          $$LignesVenteTableUpdateCompanionBuilder,
          (LigneVente, $$LignesVenteTableReferences),
          LigneVente,
          PrefetchHooks Function({
            bool venteId,
            bool produitId,
            bool mouvementsStockRefs,
          })
        > {
  $$LignesVenteTableTableManager(_$AppDatabase db, $LignesVenteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LignesVenteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LignesVenteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LignesVenteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> venteId = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<int> quantite = const Value.absent(),
                Value<int> prixUnitaire = const Value.absent(),
              }) => LignesVenteCompanion(
                id: id,
                venteId: venteId,
                produitId: produitId,
                quantite: quantite,
                prixUnitaire: prixUnitaire,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int venteId,
                required int produitId,
                required int quantite,
                required int prixUnitaire,
              }) => LignesVenteCompanion.insert(
                id: id,
                venteId: venteId,
                produitId: produitId,
                quantite: quantite,
                prixUnitaire: prixUnitaire,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LignesVenteTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                venteId = false,
                produitId = false,
                mouvementsStockRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mouvementsStockRefs) db.mouvementsStock,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (venteId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.venteId,
                                    referencedTable:
                                        $$LignesVenteTableReferences
                                            ._venteIdTable(db),
                                    referencedColumn:
                                        $$LignesVenteTableReferences
                                            ._venteIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (produitId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.produitId,
                                    referencedTable:
                                        $$LignesVenteTableReferences
                                            ._produitIdTable(db),
                                    referencedColumn:
                                        $$LignesVenteTableReferences
                                            ._produitIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mouvementsStockRefs)
                        await $_getPrefetchedData<
                          LigneVente,
                          $LignesVenteTable,
                          MouvementStock
                        >(
                          currentTable: table,
                          referencedTable: $$LignesVenteTableReferences
                              ._mouvementsStockRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LignesVenteTableReferences(
                                db,
                                table,
                                p0,
                              ).mouvementsStockRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ligneVenteId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LignesVenteTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LignesVenteTable,
      LigneVente,
      $$LignesVenteTableFilterComposer,
      $$LignesVenteTableOrderingComposer,
      $$LignesVenteTableAnnotationComposer,
      $$LignesVenteTableCreateCompanionBuilder,
      $$LignesVenteTableUpdateCompanionBuilder,
      (LigneVente, $$LignesVenteTableReferences),
      LigneVente,
      PrefetchHooks Function({
        bool venteId,
        bool produitId,
        bool mouvementsStockRefs,
      })
    >;
typedef $$MouvementsStockTableCreateCompanionBuilder =
    MouvementsStockCompanion Function({
      Value<int> id,
      required int produitId,
      required TypeMouvement type,
      required int quantite,
      Value<int?> ligneVenteId,
      Value<int?> prixAchat,
      Value<DateTime> date,
    });
typedef $$MouvementsStockTableUpdateCompanionBuilder =
    MouvementsStockCompanion Function({
      Value<int> id,
      Value<int> produitId,
      Value<TypeMouvement> type,
      Value<int> quantite,
      Value<int?> ligneVenteId,
      Value<int?> prixAchat,
      Value<DateTime> date,
    });

final class $$MouvementsStockTableReferences
    extends
        BaseReferences<_$AppDatabase, $MouvementsStockTable, MouvementStock> {
  $$MouvementsStockTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias(
        $_aliasNameGenerator(db.mouvementsStock.produitId, db.produits.id),
      );

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<int>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LignesVenteTable _ligneVenteIdTable(_$AppDatabase db) =>
      db.lignesVente.createAlias(
        $_aliasNameGenerator(
          db.mouvementsStock.ligneVenteId,
          db.lignesVente.id,
        ),
      );

  $$LignesVenteTableProcessedTableManager? get ligneVenteId {
    final $_column = $_itemColumn<int>('ligne_vente_id');
    if ($_column == null) return null;
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ligneVenteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MouvementsStockTableFilterComposer
    extends Composer<_$AppDatabase, $MouvementsStockTable> {
  $$MouvementsStockTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypeMouvement, TypeMouvement, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LignesVenteTableFilterComposer get ligneVenteId {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ligneVenteId,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsStockTableOrderingComposer
    extends Composer<_$AppDatabase, $MouvementsStockTable> {
  $$MouvementsStockTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LignesVenteTableOrderingComposer get ligneVenteId {
    final $$LignesVenteTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ligneVenteId,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableOrderingComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsStockTableAnnotationComposer
    extends Composer<_$AppDatabase, $MouvementsStockTable> {
  $$MouvementsStockTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypeMouvement, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LignesVenteTableAnnotationComposer get ligneVenteId {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ligneVenteId,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsStockTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MouvementsStockTable,
          MouvementStock,
          $$MouvementsStockTableFilterComposer,
          $$MouvementsStockTableOrderingComposer,
          $$MouvementsStockTableAnnotationComposer,
          $$MouvementsStockTableCreateCompanionBuilder,
          $$MouvementsStockTableUpdateCompanionBuilder,
          (MouvementStock, $$MouvementsStockTableReferences),
          MouvementStock,
          PrefetchHooks Function({bool produitId, bool ligneVenteId})
        > {
  $$MouvementsStockTableTableManager(
    _$AppDatabase db,
    $MouvementsStockTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MouvementsStockTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MouvementsStockTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MouvementsStockTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> produitId = const Value.absent(),
                Value<TypeMouvement> type = const Value.absent(),
                Value<int> quantite = const Value.absent(),
                Value<int?> ligneVenteId = const Value.absent(),
                Value<int?> prixAchat = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => MouvementsStockCompanion(
                id: id,
                produitId: produitId,
                type: type,
                quantite: quantite,
                ligneVenteId: ligneVenteId,
                prixAchat: prixAchat,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int produitId,
                required TypeMouvement type,
                required int quantite,
                Value<int?> ligneVenteId = const Value.absent(),
                Value<int?> prixAchat = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => MouvementsStockCompanion.insert(
                id: id,
                produitId: produitId,
                type: type,
                quantite: quantite,
                ligneVenteId: ligneVenteId,
                prixAchat: prixAchat,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MouvementsStockTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produitId = false, ligneVenteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (produitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.produitId,
                                referencedTable:
                                    $$MouvementsStockTableReferences
                                        ._produitIdTable(db),
                                referencedColumn:
                                    $$MouvementsStockTableReferences
                                        ._produitIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (ligneVenteId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ligneVenteId,
                                referencedTable:
                                    $$MouvementsStockTableReferences
                                        ._ligneVenteIdTable(db),
                                referencedColumn:
                                    $$MouvementsStockTableReferences
                                        ._ligneVenteIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MouvementsStockTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MouvementsStockTable,
      MouvementStock,
      $$MouvementsStockTableFilterComposer,
      $$MouvementsStockTableOrderingComposer,
      $$MouvementsStockTableAnnotationComposer,
      $$MouvementsStockTableCreateCompanionBuilder,
      $$MouvementsStockTableUpdateCompanionBuilder,
      (MouvementStock, $$MouvementsStockTableReferences),
      MouvementStock,
      PrefetchHooks Function({bool produitId, bool ligneVenteId})
    >;
typedef $$ClientsTableCreateCompanionBuilder =
    ClientsCompanion Function({
      Value<int> id,
      required String nom,
      Value<String?> audioNom,
      Value<String?> image,
      Value<String?> telephone,
    });
typedef $$ClientsTableUpdateCompanionBuilder =
    ClientsCompanion Function({
      Value<int> id,
      Value<String> nom,
      Value<String?> audioNom,
      Value<String?> image,
      Value<String?> telephone,
    });

final class $$ClientsTableReferences
    extends BaseReferences<_$AppDatabase, $ClientsTable, Client> {
  $$ClientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CreditsTable, List<Credit>> _creditsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.credits,
    aliasName: $_aliasNameGenerator(db.clients.id, db.credits.clientId),
  );

  $$CreditsTableProcessedTableManager get creditsRefs {
    final manager = $$CreditsTableTableManager(
      $_db,
      $_db.credits,
    ).filter((f) => f.clientId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_creditsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientsTableFilterComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioNom => $composableBuilder(
    column: $table.audioNom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> creditsRefs(
    Expression<bool> Function($$CreditsTableFilterComposer f) f,
  ) {
    final $$CreditsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableFilterComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioNom => $composableBuilder(
    column: $table.audioNom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get audioNom =>
      $composableBuilder(column: $table.audioNom, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  Expression<T> creditsRefs<T extends Object>(
    Expression<T> Function($$CreditsTableAnnotationComposer a) f,
  ) {
    final $$CreditsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableAnnotationComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientsTable,
          Client,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (Client, $$ClientsTableReferences),
          Client,
          PrefetchHooks Function({bool creditsRefs})
        > {
  $$ClientsTableTableManager(_$AppDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> audioNom = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                nom: nom,
                audioNom: audioNom,
                image: image,
                telephone: telephone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                Value<String?> audioNom = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                nom: nom,
                audioNom: audioNom,
                image: image,
                telephone: telephone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ClientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({creditsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (creditsRefs) db.credits],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (creditsRefs)
                    await $_getPrefetchedData<Client, $ClientsTable, Credit>(
                      currentTable: table,
                      referencedTable: $$ClientsTableReferences
                          ._creditsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ClientsTableReferences(db, table, p0).creditsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.clientId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientsTable,
      Client,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (Client, $$ClientsTableReferences),
      Client,
      PrefetchHooks Function({bool creditsRefs})
    >;
typedef $$CreditsTableCreateCompanionBuilder =
    CreditsCompanion Function({
      Value<int> id,
      required int clientId,
      Value<int?> venteId,
      Value<int?> montant,
      Value<DateTime> date,
      Value<DateTime?> dateRappel,
    });
typedef $$CreditsTableUpdateCompanionBuilder =
    CreditsCompanion Function({
      Value<int> id,
      Value<int> clientId,
      Value<int?> venteId,
      Value<int?> montant,
      Value<DateTime> date,
      Value<DateTime?> dateRappel,
    });

final class $$CreditsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditsTable, Credit> {
  $$CreditsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientsTable _clientIdTable(_$AppDatabase db) => db.clients
      .createAlias($_aliasNameGenerator(db.credits.clientId, db.clients.id));

  $$ClientsTableProcessedTableManager get clientId {
    final $_column = $_itemColumn<int>('client_id')!;

    final manager = $$ClientsTableTableManager(
      $_db,
      $_db.clients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VentesTable _venteIdTable(_$AppDatabase db) => db.ventes.createAlias(
    $_aliasNameGenerator(db.credits.venteId, db.ventes.id),
  );

  $$VentesTableProcessedTableManager? get venteId {
    final $_column = $_itemColumn<int>('vente_id');
    if ($_column == null) return null;
    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_venteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaiementsTable, List<Paiement>>
  _paiementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paiements,
    aliasName: $_aliasNameGenerator(db.credits.id, db.paiements.creditId),
  );

  $$PaiementsTableProcessedTableManager get paiementsRefs {
    final manager = $$PaiementsTableTableManager(
      $_db,
      $_db.paiements,
    ).filter((f) => f.creditId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paiementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateRappel => $composableBuilder(
    column: $table.dateRappel,
    builder: (column) => ColumnFilters(column),
  );

  $$ClientsTableFilterComposer get clientId {
    final $$ClientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableFilterComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableFilterComposer get venteId {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paiementsRefs(
    Expression<bool> Function($$PaiementsTableFilterComposer f) f,
  ) {
    final $$PaiementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiements,
      getReferencedColumn: (t) => t.creditId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsTableFilterComposer(
            $db: $db,
            $table: $db.paiements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateRappel => $composableBuilder(
    column: $table.dateRappel,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientsTableOrderingComposer get clientId {
    final $$ClientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableOrderingComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableOrderingComposer get venteId {
    final $$VentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableOrderingComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditsTable> {
  $$CreditsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get dateRappel => $composableBuilder(
    column: $table.dateRappel,
    builder: (column) => column,
  );

  $$ClientsTableAnnotationComposer get clientId {
    final $$ClientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableAnnotationComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableAnnotationComposer get venteId {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paiementsRefs<T extends Object>(
    Expression<T> Function($$PaiementsTableAnnotationComposer a) f,
  ) {
    final $$PaiementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiements,
      getReferencedColumn: (t) => t.creditId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsTableAnnotationComposer(
            $db: $db,
            $table: $db.paiements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditsTable,
          Credit,
          $$CreditsTableFilterComposer,
          $$CreditsTableOrderingComposer,
          $$CreditsTableAnnotationComposer,
          $$CreditsTableCreateCompanionBuilder,
          $$CreditsTableUpdateCompanionBuilder,
          (Credit, $$CreditsTableReferences),
          Credit,
          PrefetchHooks Function({
            bool clientId,
            bool venteId,
            bool paiementsRefs,
          })
        > {
  $$CreditsTableTableManager(_$AppDatabase db, $CreditsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> clientId = const Value.absent(),
                Value<int?> venteId = const Value.absent(),
                Value<int?> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> dateRappel = const Value.absent(),
              }) => CreditsCompanion(
                id: id,
                clientId: clientId,
                venteId: venteId,
                montant: montant,
                date: date,
                dateRappel: dateRappel,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int clientId,
                Value<int?> venteId = const Value.absent(),
                Value<int?> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> dateRappel = const Value.absent(),
              }) => CreditsCompanion.insert(
                id: id,
                clientId: clientId,
                venteId: venteId,
                montant: montant,
                date: date,
                dateRappel: dateRappel,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CreditsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({clientId = false, venteId = false, paiementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (paiementsRefs) db.paiements],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (clientId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.clientId,
                                    referencedTable: $$CreditsTableReferences
                                        ._clientIdTable(db),
                                    referencedColumn: $$CreditsTableReferences
                                        ._clientIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (venteId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.venteId,
                                    referencedTable: $$CreditsTableReferences
                                        ._venteIdTable(db),
                                    referencedColumn: $$CreditsTableReferences
                                        ._venteIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paiementsRefs)
                        await $_getPrefetchedData<
                          Credit,
                          $CreditsTable,
                          Paiement
                        >(
                          currentTable: table,
                          referencedTable: $$CreditsTableReferences
                              ._paiementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditsTableReferences(
                                db,
                                table,
                                p0,
                              ).paiementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.creditId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CreditsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditsTable,
      Credit,
      $$CreditsTableFilterComposer,
      $$CreditsTableOrderingComposer,
      $$CreditsTableAnnotationComposer,
      $$CreditsTableCreateCompanionBuilder,
      $$CreditsTableUpdateCompanionBuilder,
      (Credit, $$CreditsTableReferences),
      Credit,
      PrefetchHooks Function({bool clientId, bool venteId, bool paiementsRefs})
    >;
typedef $$PaiementsTableCreateCompanionBuilder =
    PaiementsCompanion Function({
      Value<int> id,
      required int creditId,
      required int montant,
      Value<DateTime> date,
      Value<int?> annulePaiementId,
    });
typedef $$PaiementsTableUpdateCompanionBuilder =
    PaiementsCompanion Function({
      Value<int> id,
      Value<int> creditId,
      Value<int> montant,
      Value<DateTime> date,
      Value<int?> annulePaiementId,
    });

final class $$PaiementsTableReferences
    extends BaseReferences<_$AppDatabase, $PaiementsTable, Paiement> {
  $$PaiementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CreditsTable _creditIdTable(_$AppDatabase db) => db.credits
      .createAlias($_aliasNameGenerator(db.paiements.creditId, db.credits.id));

  $$CreditsTableProcessedTableManager get creditId {
    final $_column = $_itemColumn<int>('credit_id')!;

    final manager = $$CreditsTableTableManager(
      $_db,
      $_db.credits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PaiementsTable _annulePaiementIdTable(_$AppDatabase db) =>
      db.paiements.createAlias(
        $_aliasNameGenerator(db.paiements.annulePaiementId, db.paiements.id),
      );

  $$PaiementsTableProcessedTableManager? get annulePaiementId {
    final $_column = $_itemColumn<int>('annule_paiement_id');
    if ($_column == null) return null;
    final manager = $$PaiementsTableTableManager(
      $_db,
      $_db.paiements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_annulePaiementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaiementsTableFilterComposer
    extends Composer<_$AppDatabase, $PaiementsTable> {
  $$PaiementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditsTableFilterComposer get creditId {
    final $$CreditsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditId,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableFilterComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaiementsTableFilterComposer get annulePaiementId {
    final $$PaiementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.annulePaiementId,
      referencedTable: $db.paiements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsTableFilterComposer(
            $db: $db,
            $table: $db.paiements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaiementsTable> {
  $$PaiementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditsTableOrderingComposer get creditId {
    final $$CreditsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditId,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableOrderingComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaiementsTableOrderingComposer get annulePaiementId {
    final $$PaiementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.annulePaiementId,
      referencedTable: $db.paiements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsTableOrderingComposer(
            $db: $db,
            $table: $db.paiements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaiementsTable> {
  $$PaiementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$CreditsTableAnnotationComposer get creditId {
    final $$CreditsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditId,
      referencedTable: $db.credits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditsTableAnnotationComposer(
            $db: $db,
            $table: $db.credits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PaiementsTableAnnotationComposer get annulePaiementId {
    final $$PaiementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.annulePaiementId,
      referencedTable: $db.paiements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsTableAnnotationComposer(
            $db: $db,
            $table: $db.paiements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaiementsTable,
          Paiement,
          $$PaiementsTableFilterComposer,
          $$PaiementsTableOrderingComposer,
          $$PaiementsTableAnnotationComposer,
          $$PaiementsTableCreateCompanionBuilder,
          $$PaiementsTableUpdateCompanionBuilder,
          (Paiement, $$PaiementsTableReferences),
          Paiement,
          PrefetchHooks Function({bool creditId, bool annulePaiementId})
        > {
  $$PaiementsTableTableManager(_$AppDatabase db, $PaiementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaiementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaiementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaiementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> creditId = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int?> annulePaiementId = const Value.absent(),
              }) => PaiementsCompanion(
                id: id,
                creditId: creditId,
                montant: montant,
                date: date,
                annulePaiementId: annulePaiementId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int creditId,
                required int montant,
                Value<DateTime> date = const Value.absent(),
                Value<int?> annulePaiementId = const Value.absent(),
              }) => PaiementsCompanion.insert(
                id: id,
                creditId: creditId,
                montant: montant,
                date: date,
                annulePaiementId: annulePaiementId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PaiementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({creditId = false, annulePaiementId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (creditId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.creditId,
                                    referencedTable: $$PaiementsTableReferences
                                        ._creditIdTable(db),
                                    referencedColumn: $$PaiementsTableReferences
                                        ._creditIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (annulePaiementId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.annulePaiementId,
                                    referencedTable: $$PaiementsTableReferences
                                        ._annulePaiementIdTable(db),
                                    referencedColumn: $$PaiementsTableReferences
                                        ._annulePaiementIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PaiementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaiementsTable,
      Paiement,
      $$PaiementsTableFilterComposer,
      $$PaiementsTableOrderingComposer,
      $$PaiementsTableAnnotationComposer,
      $$PaiementsTableCreateCompanionBuilder,
      $$PaiementsTableUpdateCompanionBuilder,
      (Paiement, $$PaiementsTableReferences),
      Paiement,
      PrefetchHooks Function({bool creditId, bool annulePaiementId})
    >;
typedef $$CommandesVocalesTableCreateCompanionBuilder =
    CommandesVocalesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String?> audio,
      Value<String?> texte,
      Value<String?> decision,
    });
typedef $$CommandesVocalesTableUpdateCompanionBuilder =
    CommandesVocalesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String?> audio,
      Value<String?> texte,
      Value<String?> decision,
    });

class $$CommandesVocalesTableFilterComposer
    extends Composer<_$AppDatabase, $CommandesVocalesTable> {
  $$CommandesVocalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audio => $composableBuilder(
    column: $table.audio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texte => $composableBuilder(
    column: $table.texte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommandesVocalesTableOrderingComposer
    extends Composer<_$AppDatabase, $CommandesVocalesTable> {
  $$CommandesVocalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audio => $composableBuilder(
    column: $table.audio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texte => $composableBuilder(
    column: $table.texte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decision => $composableBuilder(
    column: $table.decision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommandesVocalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommandesVocalesTable> {
  $$CommandesVocalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get audio =>
      $composableBuilder(column: $table.audio, builder: (column) => column);

  GeneratedColumn<String> get texte =>
      $composableBuilder(column: $table.texte, builder: (column) => column);

  GeneratedColumn<String> get decision =>
      $composableBuilder(column: $table.decision, builder: (column) => column);
}

class $$CommandesVocalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommandesVocalesTable,
          CommandeVocaleNotee,
          $$CommandesVocalesTableFilterComposer,
          $$CommandesVocalesTableOrderingComposer,
          $$CommandesVocalesTableAnnotationComposer,
          $$CommandesVocalesTableCreateCompanionBuilder,
          $$CommandesVocalesTableUpdateCompanionBuilder,
          (
            CommandeVocaleNotee,
            BaseReferences<
              _$AppDatabase,
              $CommandesVocalesTable,
              CommandeVocaleNotee
            >,
          ),
          CommandeVocaleNotee,
          PrefetchHooks Function()
        > {
  $$CommandesVocalesTableTableManager(
    _$AppDatabase db,
    $CommandesVocalesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommandesVocalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommandesVocalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommandesVocalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> audio = const Value.absent(),
                Value<String?> texte = const Value.absent(),
                Value<String?> decision = const Value.absent(),
              }) => CommandesVocalesCompanion(
                id: id,
                date: date,
                audio: audio,
                texte: texte,
                decision: decision,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> audio = const Value.absent(),
                Value<String?> texte = const Value.absent(),
                Value<String?> decision = const Value.absent(),
              }) => CommandesVocalesCompanion.insert(
                id: id,
                date: date,
                audio: audio,
                texte: texte,
                decision: decision,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommandesVocalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommandesVocalesTable,
      CommandeVocaleNotee,
      $$CommandesVocalesTableFilterComposer,
      $$CommandesVocalesTableOrderingComposer,
      $$CommandesVocalesTableAnnotationComposer,
      $$CommandesVocalesTableCreateCompanionBuilder,
      $$CommandesVocalesTableUpdateCompanionBuilder,
      (
        CommandeVocaleNotee,
        BaseReferences<
          _$AppDatabase,
          $CommandesVocalesTable,
          CommandeVocaleNotee
        >,
      ),
      CommandeVocaleNotee,
      PrefetchHooks Function()
    >;
typedef $$DernieresActionsTableCreateCompanionBuilder =
    DernieresActionsCompanion Function({
      Value<int> id,
      required TypeAction type,
      required String donnees,
    });
typedef $$DernieresActionsTableUpdateCompanionBuilder =
    DernieresActionsCompanion Function({
      Value<int> id,
      Value<TypeAction> type,
      Value<String> donnees,
    });

class $$DernieresActionsTableFilterComposer
    extends Composer<_$AppDatabase, $DernieresActionsTable> {
  $$DernieresActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypeAction, TypeAction, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get donnees => $composableBuilder(
    column: $table.donnees,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DernieresActionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DernieresActionsTable> {
  $$DernieresActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get donnees => $composableBuilder(
    column: $table.donnees,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DernieresActionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DernieresActionsTable> {
  $$DernieresActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypeAction, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get donnees =>
      $composableBuilder(column: $table.donnees, builder: (column) => column);
}

class $$DernieresActionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DernieresActionsTable,
          DerniereActionNotee,
          $$DernieresActionsTableFilterComposer,
          $$DernieresActionsTableOrderingComposer,
          $$DernieresActionsTableAnnotationComposer,
          $$DernieresActionsTableCreateCompanionBuilder,
          $$DernieresActionsTableUpdateCompanionBuilder,
          (
            DerniereActionNotee,
            BaseReferences<
              _$AppDatabase,
              $DernieresActionsTable,
              DerniereActionNotee
            >,
          ),
          DerniereActionNotee,
          PrefetchHooks Function()
        > {
  $$DernieresActionsTableTableManager(
    _$AppDatabase db,
    $DernieresActionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DernieresActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DernieresActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DernieresActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TypeAction> type = const Value.absent(),
                Value<String> donnees = const Value.absent(),
              }) => DernieresActionsCompanion(
                id: id,
                type: type,
                donnees: donnees,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TypeAction type,
                required String donnees,
              }) => DernieresActionsCompanion.insert(
                id: id,
                type: type,
                donnees: donnees,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DernieresActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DernieresActionsTable,
      DerniereActionNotee,
      $$DernieresActionsTableFilterComposer,
      $$DernieresActionsTableOrderingComposer,
      $$DernieresActionsTableAnnotationComposer,
      $$DernieresActionsTableCreateCompanionBuilder,
      $$DernieresActionsTableUpdateCompanionBuilder,
      (
        DerniereActionNotee,
        BaseReferences<
          _$AppDatabase,
          $DernieresActionsTable,
          DerniereActionNotee
        >,
      ),
      DerniereActionNotee,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> storeName,
      Value<String?> storePhone,
      Value<DateTime?> lastReportReset,
      Value<String> currency,
      Value<String> language,
      Value<bool> allowNegativeStock,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> storeName,
      Value<String?> storePhone,
      Value<DateTime?> lastReportReset,
      Value<String> currency,
      Value<String> language,
      Value<bool> allowNegativeStock,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storePhone => $composableBuilder(
    column: $table.storePhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReportReset => $composableBuilder(
    column: $table.lastReportReset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowNegativeStock => $composableBuilder(
    column: $table.allowNegativeStock,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storePhone => $composableBuilder(
    column: $table.storePhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReportReset => $composableBuilder(
    column: $table.lastReportReset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowNegativeStock => $composableBuilder(
    column: $table.allowNegativeStock,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeName =>
      $composableBuilder(column: $table.storeName, builder: (column) => column);

  GeneratedColumn<String> get storePhone => $composableBuilder(
    column: $table.storePhone,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReportReset => $composableBuilder(
    column: $table.lastReportReset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get allowNegativeStock => $composableBuilder(
    column: $table.allowNegativeStock,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> storeName = const Value.absent(),
                Value<String?> storePhone = const Value.absent(),
                Value<DateTime?> lastReportReset = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> allowNegativeStock = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                storeName: storeName,
                storePhone: storePhone,
                lastReportReset: lastReportReset,
                currency: currency,
                language: language,
                allowNegativeStock: allowNegativeStock,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> storeName = const Value.absent(),
                Value<String?> storePhone = const Value.absent(),
                Value<DateTime?> lastReportReset = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> allowNegativeStock = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                storeName: storeName,
                storePhone: storePhone,
                lastReportReset: lastReportReset,
                currency: currency,
                language: language,
                allowNegativeStock: allowNegativeStock,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db, _db.produits);
  $$PhotosTableTableManager get photos =>
      $$PhotosTableTableManager(_db, _db.photos);
  $$PrixTableTableManager get prix => $$PrixTableTableManager(_db, _db.prix);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db, _db.ventes);
  $$LignesVenteTableTableManager get lignesVente =>
      $$LignesVenteTableTableManager(_db, _db.lignesVente);
  $$MouvementsStockTableTableManager get mouvementsStock =>
      $$MouvementsStockTableTableManager(_db, _db.mouvementsStock);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$CreditsTableTableManager get credits =>
      $$CreditsTableTableManager(_db, _db.credits);
  $$PaiementsTableTableManager get paiements =>
      $$PaiementsTableTableManager(_db, _db.paiements);
  $$CommandesVocalesTableTableManager get commandesVocales =>
      $$CommandesVocalesTableTableManager(_db, _db.commandesVocales);
  $$DernieresActionsTableTableManager get dernieresActions =>
      $$DernieresActionsTableTableManager(_db, _db.dernieresActions);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
