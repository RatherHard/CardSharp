// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_database.dart';

// ignore_for_file: type=lint
class $CommunityReposTable extends CommunityRepos
    with TableInfo<$CommunityReposTable, CommunityRepoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommunityReposTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta('authorId');
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta('authorName');
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>(''),
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta('coverPath');
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cardTypeMeta = const VerificationMeta('cardType');
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
    'card_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('memory'),
  );
  static const VerificationMeta _configMeta = const VerificationMeta('config');
  @override
  late final GeneratedColumn<String> config = GeneratedColumn<String>(
    'config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('{}'),
  );
  static const VerificationMeta _cardCountMeta = const VerificationMeta('cardCount');
  @override
  late final GeneratedColumn<int> cardCount = GeneratedColumn<int>(
    'card_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(1),
  );
  static const VerificationMeta _forkedFromRepoIdMeta = const VerificationMeta('forkedFromRepoId');
  @override
  late final GeneratedColumn<String> forkedFromRepoId = GeneratedColumn<String>(
    'forked_from_repo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forkedFromVersionMeta = const VerificationMeta(
    'forkedFromVersion',
  );
  @override
  late final GeneratedColumn<int> forkedFromVersion = GeneratedColumn<int>(
    'forked_from_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceDeckIdMeta = const VerificationMeta('sourceDeckId');
  @override
  late final GeneratedColumn<String> sourceDeckId = GeneratedColumn<String>(
    'source_deck_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    authorId,
    authorName,
    title,
    description,
    color,
    coverPath,
    cardType,
    config,
    cardCount,
    contentHash,
    version,
    forkedFromRepoId,
    forkedFromVersion,
    sourceDeckId,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'community_repos';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommunityRepoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(data['description']!, _descriptionMeta),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('card_type')) {
      context.handle(
        _cardTypeMeta,
        cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta),
      );
    }
    if (data.containsKey('config')) {
      context.handle(_configMeta, config.isAcceptableOrUnknown(data['config']!, _configMeta));
    }
    if (data.containsKey('card_count')) {
      context.handle(
        _cardCountMeta,
        cardCount.isAcceptableOrUnknown(data['card_count']!, _cardCountMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(data['content_hash']!, _contentHashMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('forked_from_repo_id')) {
      context.handle(
        _forkedFromRepoIdMeta,
        forkedFromRepoId.isAcceptableOrUnknown(data['forked_from_repo_id']!, _forkedFromRepoIdMeta),
      );
    }
    if (data.containsKey('forked_from_version')) {
      context.handle(
        _forkedFromVersionMeta,
        forkedFromVersion.isAcceptableOrUnknown(
          data['forked_from_version']!,
          _forkedFromVersionMeta,
        ),
      );
    }
    if (data.containsKey('source_deck_id')) {
      context.handle(
        _sourceDeckIdMeta,
        sourceDeckId.isAcceptableOrUnknown(data['source_deck_id']!, _sourceDeckIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommunityRepoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommunityRepoRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      cardType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_type'],
      )!,
      config: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config'],
      )!,
      cardCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_count'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      forkedFromRepoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forked_from_repo_id'],
      ),
      forkedFromVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forked_from_version'],
      ),
      sourceDeckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_deck_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CommunityReposTable createAlias(String alias) {
    return $CommunityReposTable(attachedDatabase, alias);
  }
}

class CommunityRepoRow extends DataClass implements Insertable<CommunityRepoRow> {
  final String id;
  final String authorId;
  final String authorName;
  final String title;
  final String description;
  final String color;

  /// 封面图在共享目录里的相对路径；本轮没有封面图，先留列。
  final String? coverPath;
  final String cardType;
  final String config;
  final int cardCount;
  final String? contentHash;
  final int version;
  final String? forkedFromRepoId;
  final int? forkedFromVersion;

  /// 作者本地卡片集 id：只有作者自己的库认这个值，用来判断「是否有未推送改动」。
  final String? sourceDeckId;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const CommunityRepoRow({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.color,
    this.coverPath,
    required this.cardType,
    required this.config,
    required this.cardCount,
    this.contentHash,
    required this.version,
    this.forkedFromRepoId,
    this.forkedFromVersion,
    this.sourceDeckId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['author_id'] = Variable<String>(authorId);
    map['author_name'] = Variable<String>(authorName);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    map['card_type'] = Variable<String>(cardType);
    map['config'] = Variable<String>(config);
    map['card_count'] = Variable<int>(cardCount);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || forkedFromRepoId != null) {
      map['forked_from_repo_id'] = Variable<String>(forkedFromRepoId);
    }
    if (!nullToAbsent || forkedFromVersion != null) {
      map['forked_from_version'] = Variable<int>(forkedFromVersion);
    }
    if (!nullToAbsent || sourceDeckId != null) {
      map['source_deck_id'] = Variable<String>(sourceDeckId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  CommunityReposCompanion toCompanion(bool nullToAbsent) {
    return CommunityReposCompanion(
      id: Value(id),
      authorId: Value(authorId),
      authorName: Value(authorName),
      title: Value(title),
      description: Value(description),
      color: Value(color),
      coverPath: coverPath == null && nullToAbsent ? const Value.absent() : Value(coverPath),
      cardType: Value(cardType),
      config: Value(config),
      cardCount: Value(cardCount),
      contentHash: contentHash == null && nullToAbsent ? const Value.absent() : Value(contentHash),
      version: Value(version),
      forkedFromRepoId: forkedFromRepoId == null && nullToAbsent
          ? const Value.absent()
          : Value(forkedFromRepoId),
      forkedFromVersion: forkedFromVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(forkedFromVersion),
      sourceDeckId: sourceDeckId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDeckId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
    );
  }

  factory CommunityRepoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommunityRepoRow(
      id: serializer.fromJson<String>(json['id']),
      authorId: serializer.fromJson<String>(json['authorId']),
      authorName: serializer.fromJson<String>(json['authorName']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      color: serializer.fromJson<String>(json['color']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      cardType: serializer.fromJson<String>(json['cardType']),
      config: serializer.fromJson<String>(json['config']),
      cardCount: serializer.fromJson<int>(json['cardCount']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      version: serializer.fromJson<int>(json['version']),
      forkedFromRepoId: serializer.fromJson<String?>(json['forkedFromRepoId']),
      forkedFromVersion: serializer.fromJson<int?>(json['forkedFromVersion']),
      sourceDeckId: serializer.fromJson<String?>(json['sourceDeckId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'authorId': serializer.toJson<String>(authorId),
      'authorName': serializer.toJson<String>(authorName),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'color': serializer.toJson<String>(color),
      'coverPath': serializer.toJson<String?>(coverPath),
      'cardType': serializer.toJson<String>(cardType),
      'config': serializer.toJson<String>(config),
      'cardCount': serializer.toJson<int>(cardCount),
      'contentHash': serializer.toJson<String?>(contentHash),
      'version': serializer.toJson<int>(version),
      'forkedFromRepoId': serializer.toJson<String?>(forkedFromRepoId),
      'forkedFromVersion': serializer.toJson<int?>(forkedFromVersion),
      'sourceDeckId': serializer.toJson<String?>(sourceDeckId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CommunityRepoRow copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? title,
    String? description,
    String? color,
    Value<String?> coverPath = const Value.absent(),
    String? cardType,
    String? config,
    int? cardCount,
    Value<String?> contentHash = const Value.absent(),
    int? version,
    Value<String?> forkedFromRepoId = const Value.absent(),
    Value<int?> forkedFromVersion = const Value.absent(),
    Value<String?> sourceDeckId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => CommunityRepoRow(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    authorName: authorName ?? this.authorName,
    title: title ?? this.title,
    description: description ?? this.description,
    color: color ?? this.color,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    cardType: cardType ?? this.cardType,
    config: config ?? this.config,
    cardCount: cardCount ?? this.cardCount,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    version: version ?? this.version,
    forkedFromRepoId: forkedFromRepoId.present ? forkedFromRepoId.value : this.forkedFromRepoId,
    forkedFromVersion: forkedFromVersion.present ? forkedFromVersion.value : this.forkedFromVersion,
    sourceDeckId: sourceDeckId.present ? sourceDeckId.value : this.sourceDeckId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CommunityRepoRow copyWithCompanion(CommunityReposCompanion data) {
    return CommunityRepoRow(
      id: data.id.present ? data.id.value : this.id,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      authorName: data.authorName.present ? data.authorName.value : this.authorName,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present ? data.description.value : this.description,
      color: data.color.present ? data.color.value : this.color,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      config: data.config.present ? data.config.value : this.config,
      cardCount: data.cardCount.present ? data.cardCount.value : this.cardCount,
      contentHash: data.contentHash.present ? data.contentHash.value : this.contentHash,
      version: data.version.present ? data.version.value : this.version,
      forkedFromRepoId: data.forkedFromRepoId.present
          ? data.forkedFromRepoId.value
          : this.forkedFromRepoId,
      forkedFromVersion: data.forkedFromVersion.present
          ? data.forkedFromVersion.value
          : this.forkedFromVersion,
      sourceDeckId: data.sourceDeckId.present ? data.sourceDeckId.value : this.sourceDeckId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommunityRepoRow(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('coverPath: $coverPath, ')
          ..write('cardType: $cardType, ')
          ..write('config: $config, ')
          ..write('cardCount: $cardCount, ')
          ..write('contentHash: $contentHash, ')
          ..write('version: $version, ')
          ..write('forkedFromRepoId: $forkedFromRepoId, ')
          ..write('forkedFromVersion: $forkedFromVersion, ')
          ..write('sourceDeckId: $sourceDeckId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    authorName,
    title,
    description,
    color,
    coverPath,
    cardType,
    config,
    cardCount,
    contentHash,
    version,
    forkedFromRepoId,
    forkedFromVersion,
    sourceDeckId,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommunityRepoRow &&
          other.id == this.id &&
          other.authorId == this.authorId &&
          other.authorName == this.authorName &&
          other.title == this.title &&
          other.description == this.description &&
          other.color == this.color &&
          other.coverPath == this.coverPath &&
          other.cardType == this.cardType &&
          other.config == this.config &&
          other.cardCount == this.cardCount &&
          other.contentHash == this.contentHash &&
          other.version == this.version &&
          other.forkedFromRepoId == this.forkedFromRepoId &&
          other.forkedFromVersion == this.forkedFromVersion &&
          other.sourceDeckId == this.sourceDeckId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class CommunityReposCompanion extends UpdateCompanion<CommunityRepoRow> {
  final Value<String> id;
  final Value<String> authorId;
  final Value<String> authorName;
  final Value<String> title;
  final Value<String> description;
  final Value<String> color;
  final Value<String?> coverPath;
  final Value<String> cardType;
  final Value<String> config;
  final Value<int> cardCount;
  final Value<String?> contentHash;
  final Value<int> version;
  final Value<String?> forkedFromRepoId;
  final Value<int?> forkedFromVersion;
  final Value<String?> sourceDeckId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CommunityReposCompanion({
    this.id = const Value.absent(),
    this.authorId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.color = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.cardType = const Value.absent(),
    this.config = const Value.absent(),
    this.cardCount = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.version = const Value.absent(),
    this.forkedFromRepoId = const Value.absent(),
    this.forkedFromVersion = const Value.absent(),
    this.sourceDeckId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommunityReposCompanion.insert({
    required String id,
    required String authorId,
    required String authorName,
    required String title,
    required String description,
    this.color = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.cardType = const Value.absent(),
    this.config = const Value.absent(),
    this.cardCount = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.version = const Value.absent(),
    this.forkedFromRepoId = const Value.absent(),
    this.forkedFromVersion = const Value.absent(),
    this.sourceDeckId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       authorId = Value(authorId),
       authorName = Value(authorName),
       title = Value(title),
       description = Value(description),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CommunityRepoRow> custom({
    Expression<String>? id,
    Expression<String>? authorId,
    Expression<String>? authorName,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? color,
    Expression<String>? coverPath,
    Expression<String>? cardType,
    Expression<String>? config,
    Expression<int>? cardCount,
    Expression<String>? contentHash,
    Expression<int>? version,
    Expression<String>? forkedFromRepoId,
    Expression<int>? forkedFromVersion,
    Expression<String>? sourceDeckId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (authorId != null) 'author_id': authorId,
      if (authorName != null) 'author_name': authorName,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (color != null) 'color': color,
      if (coverPath != null) 'cover_path': coverPath,
      if (cardType != null) 'card_type': cardType,
      if (config != null) 'config': config,
      if (cardCount != null) 'card_count': cardCount,
      if (contentHash != null) 'content_hash': contentHash,
      if (version != null) 'version': version,
      if (forkedFromRepoId != null) 'forked_from_repo_id': forkedFromRepoId,
      if (forkedFromVersion != null) 'forked_from_version': forkedFromVersion,
      if (sourceDeckId != null) 'source_deck_id': sourceDeckId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommunityReposCompanion copyWith({
    Value<String>? id,
    Value<String>? authorId,
    Value<String>? authorName,
    Value<String>? title,
    Value<String>? description,
    Value<String>? color,
    Value<String?>? coverPath,
    Value<String>? cardType,
    Value<String>? config,
    Value<int>? cardCount,
    Value<String?>? contentHash,
    Value<int>? version,
    Value<String?>? forkedFromRepoId,
    Value<int?>? forkedFromVersion,
    Value<String?>? sourceDeckId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CommunityReposCompanion(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      coverPath: coverPath ?? this.coverPath,
      cardType: cardType ?? this.cardType,
      config: config ?? this.config,
      cardCount: cardCount ?? this.cardCount,
      contentHash: contentHash ?? this.contentHash,
      version: version ?? this.version,
      forkedFromRepoId: forkedFromRepoId ?? this.forkedFromRepoId,
      forkedFromVersion: forkedFromVersion ?? this.forkedFromVersion,
      sourceDeckId: sourceDeckId ?? this.sourceDeckId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (config.present) {
      map['config'] = Variable<String>(config.value);
    }
    if (cardCount.present) {
      map['card_count'] = Variable<int>(cardCount.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (forkedFromRepoId.present) {
      map['forked_from_repo_id'] = Variable<String>(forkedFromRepoId.value);
    }
    if (forkedFromVersion.present) {
      map['forked_from_version'] = Variable<int>(forkedFromVersion.value);
    }
    if (sourceDeckId.present) {
      map['source_deck_id'] = Variable<String>(sourceDeckId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommunityReposCompanion(')
          ..write('id: $id, ')
          ..write('authorId: $authorId, ')
          ..write('authorName: $authorName, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('coverPath: $coverPath, ')
          ..write('cardType: $cardType, ')
          ..write('config: $config, ')
          ..write('cardCount: $cardCount, ')
          ..write('contentHash: $contentHash, ')
          ..write('version: $version, ')
          ..write('forkedFromRepoId: $forkedFromRepoId, ')
          ..write('forkedFromVersion: $forkedFromVersion, ')
          ..write('sourceDeckId: $sourceDeckId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommunityRepoCardsTable extends CommunityRepoCards
    with TableInfo<$CommunityRepoCardsTable, CommunityRepoCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommunityRepoCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, repoId, sortOrder, fields];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'community_repo_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommunityRepoCardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('repo_id')) {
      context.handle(_repoIdMeta, repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta));
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(_fieldsMeta, fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta));
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommunityRepoCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommunityRepoCardRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
    );
  }

  @override
  $CommunityRepoCardsTable createAlias(String alias) {
    return $CommunityRepoCardsTable(attachedDatabase, alias);
  }
}

class CommunityRepoCardRow extends DataClass implements Insertable<CommunityRepoCardRow> {
  final String id;
  final String repoId;
  final int sortOrder;
  final String fields;
  const CommunityRepoCardRow({
    required this.id,
    required this.repoId,
    required this.sortOrder,
    required this.fields,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repo_id'] = Variable<String>(repoId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['fields'] = Variable<String>(fields);
    return map;
  }

  CommunityRepoCardsCompanion toCompanion(bool nullToAbsent) {
    return CommunityRepoCardsCompanion(
      id: Value(id),
      repoId: Value(repoId),
      sortOrder: Value(sortOrder),
      fields: Value(fields),
    );
  }

  factory CommunityRepoCardRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommunityRepoCardRow(
      id: serializer.fromJson<String>(json['id']),
      repoId: serializer.fromJson<String>(json['repoId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      fields: serializer.fromJson<String>(json['fields']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repoId': serializer.toJson<String>(repoId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'fields': serializer.toJson<String>(fields),
    };
  }

  CommunityRepoCardRow copyWith({String? id, String? repoId, int? sortOrder, String? fields}) =>
      CommunityRepoCardRow(
        id: id ?? this.id,
        repoId: repoId ?? this.repoId,
        sortOrder: sortOrder ?? this.sortOrder,
        fields: fields ?? this.fields,
      );
  CommunityRepoCardRow copyWithCompanion(CommunityRepoCardsCompanion data) {
    return CommunityRepoCardRow(
      id: data.id.present ? data.id.value : this.id,
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      fields: data.fields.present ? data.fields.value : this.fields,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommunityRepoCardRow(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('fields: $fields')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, repoId, sortOrder, fields);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommunityRepoCardRow &&
          other.id == this.id &&
          other.repoId == this.repoId &&
          other.sortOrder == this.sortOrder &&
          other.fields == this.fields);
}

class CommunityRepoCardsCompanion extends UpdateCompanion<CommunityRepoCardRow> {
  final Value<String> id;
  final Value<String> repoId;
  final Value<int> sortOrder;
  final Value<String> fields;
  final Value<int> rowid;
  const CommunityRepoCardsCompanion({
    this.id = const Value.absent(),
    this.repoId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.fields = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommunityRepoCardsCompanion.insert({
    required String id,
    required String repoId,
    required int sortOrder,
    required String fields,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       repoId = Value(repoId),
       sortOrder = Value(sortOrder),
       fields = Value(fields);
  static Insertable<CommunityRepoCardRow> custom({
    Expression<String>? id,
    Expression<String>? repoId,
    Expression<int>? sortOrder,
    Expression<String>? fields,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repoId != null) 'repo_id': repoId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (fields != null) 'fields': fields,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommunityRepoCardsCompanion copyWith({
    Value<String>? id,
    Value<String>? repoId,
    Value<int>? sortOrder,
    Value<String>? fields,
    Value<int>? rowid,
  }) {
    return CommunityRepoCardsCompanion(
      id: id ?? this.id,
      repoId: repoId ?? this.repoId,
      sortOrder: sortOrder ?? this.sortOrder,
      fields: fields ?? this.fields,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommunityRepoCardsCompanion(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('fields: $fields, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommunityLinksTable extends CommunityLinks
    with TableInfo<$CommunityLinksTable, CommunityLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommunityLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repoIdMeta = const VerificationMeta('repoId');
  @override
  late final GeneratedColumn<String> repoId = GeneratedColumn<String>(
    'repo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDeckIdMeta = const VerificationMeta('localDeckId');
  @override
  late final GeneratedColumn<String> localDeckId = GeneratedColumn<String>(
    'local_deck_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, repoId, userId, kind, localDeckId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'community_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommunityLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('repo_id')) {
      context.handle(_repoIdMeta, repoId.isAcceptableOrUnknown(data['repo_id']!, _repoIdMeta));
    } else if (isInserting) {
      context.missing(_repoIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta, userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_deck_id')) {
      context.handle(
        _localDeckIdMeta,
        localDeckId.isAcceptableOrUnknown(data['local_deck_id']!, _localDeckIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommunityLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommunityLinkRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      repoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repo_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      localDeckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_deck_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CommunityLinksTable createAlias(String alias) {
    return $CommunityLinksTable(attachedDatabase, alias);
  }
}

class CommunityLinkRow extends DataClass implements Insertable<CommunityLinkRow> {
  final String id;
  final String repoId;
  final String userId;
  final String kind;
  final String? localDeckId;
  final int createdAt;
  const CommunityLinkRow({
    required this.id,
    required this.repoId,
    required this.userId,
    required this.kind,
    this.localDeckId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repo_id'] = Variable<String>(repoId);
    map['user_id'] = Variable<String>(userId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || localDeckId != null) {
      map['local_deck_id'] = Variable<String>(localDeckId);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CommunityLinksCompanion toCompanion(bool nullToAbsent) {
    return CommunityLinksCompanion(
      id: Value(id),
      repoId: Value(repoId),
      userId: Value(userId),
      kind: Value(kind),
      localDeckId: localDeckId == null && nullToAbsent ? const Value.absent() : Value(localDeckId),
      createdAt: Value(createdAt),
    );
  }

  factory CommunityLinkRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommunityLinkRow(
      id: serializer.fromJson<String>(json['id']),
      repoId: serializer.fromJson<String>(json['repoId']),
      userId: serializer.fromJson<String>(json['userId']),
      kind: serializer.fromJson<String>(json['kind']),
      localDeckId: serializer.fromJson<String?>(json['localDeckId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repoId': serializer.toJson<String>(repoId),
      'userId': serializer.toJson<String>(userId),
      'kind': serializer.toJson<String>(kind),
      'localDeckId': serializer.toJson<String?>(localDeckId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CommunityLinkRow copyWith({
    String? id,
    String? repoId,
    String? userId,
    String? kind,
    Value<String?> localDeckId = const Value.absent(),
    int? createdAt,
  }) => CommunityLinkRow(
    id: id ?? this.id,
    repoId: repoId ?? this.repoId,
    userId: userId ?? this.userId,
    kind: kind ?? this.kind,
    localDeckId: localDeckId.present ? localDeckId.value : this.localDeckId,
    createdAt: createdAt ?? this.createdAt,
  );
  CommunityLinkRow copyWithCompanion(CommunityLinksCompanion data) {
    return CommunityLinkRow(
      id: data.id.present ? data.id.value : this.id,
      repoId: data.repoId.present ? data.repoId.value : this.repoId,
      userId: data.userId.present ? data.userId.value : this.userId,
      kind: data.kind.present ? data.kind.value : this.kind,
      localDeckId: data.localDeckId.present ? data.localDeckId.value : this.localDeckId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommunityLinkRow(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('localDeckId: $localDeckId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, repoId, userId, kind, localDeckId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommunityLinkRow &&
          other.id == this.id &&
          other.repoId == this.repoId &&
          other.userId == this.userId &&
          other.kind == this.kind &&
          other.localDeckId == this.localDeckId &&
          other.createdAt == this.createdAt);
}

class CommunityLinksCompanion extends UpdateCompanion<CommunityLinkRow> {
  final Value<String> id;
  final Value<String> repoId;
  final Value<String> userId;
  final Value<String> kind;
  final Value<String?> localDeckId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CommunityLinksCompanion({
    this.id = const Value.absent(),
    this.repoId = const Value.absent(),
    this.userId = const Value.absent(),
    this.kind = const Value.absent(),
    this.localDeckId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommunityLinksCompanion.insert({
    required String id,
    required String repoId,
    required String userId,
    required String kind,
    this.localDeckId = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       repoId = Value(repoId),
       userId = Value(userId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CommunityLinkRow> custom({
    Expression<String>? id,
    Expression<String>? repoId,
    Expression<String>? userId,
    Expression<String>? kind,
    Expression<String>? localDeckId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repoId != null) 'repo_id': repoId,
      if (userId != null) 'user_id': userId,
      if (kind != null) 'kind': kind,
      if (localDeckId != null) 'local_deck_id': localDeckId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommunityLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? repoId,
    Value<String>? userId,
    Value<String>? kind,
    Value<String?>? localDeckId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CommunityLinksCompanion(
      id: id ?? this.id,
      repoId: repoId ?? this.repoId,
      userId: userId ?? this.userId,
      kind: kind ?? this.kind,
      localDeckId: localDeckId ?? this.localDeckId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (repoId.present) {
      map['repo_id'] = Variable<String>(repoId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localDeckId.present) {
      map['local_deck_id'] = Variable<String>(localDeckId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommunityLinksCompanion(')
          ..write('id: $id, ')
          ..write('repoId: $repoId, ')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('localDeckId: $localDeckId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CommunityDatabase extends GeneratedDatabase {
  _$CommunityDatabase(QueryExecutor e) : super(e);
  $CommunityDatabaseManager get managers => $CommunityDatabaseManager(this);
  late final $CommunityReposTable communityRepos = $CommunityReposTable(this);
  late final $CommunityRepoCardsTable communityRepoCards = $CommunityRepoCardsTable(this);
  late final $CommunityLinksTable communityLinks = $CommunityLinksTable(this);
  late final Index idxCommunityReposDeletedCreated = Index(
    'idx_community_repos_deleted_created',
    'CREATE INDEX idx_community_repos_deleted_created ON community_repos (deleted_at, created_at)',
  );
  late final Index idxCommunityReposAuthor = Index(
    'idx_community_repos_author',
    'CREATE INDEX idx_community_repos_author ON community_repos (author_id, deleted_at)',
  );
  late final Index idxCommunityRepoCardsRepo = Index(
    'idx_community_repo_cards_repo',
    'CREATE INDEX idx_community_repo_cards_repo ON community_repo_cards (repo_id, sort_order)',
  );
  late final Index idxCommunityLinksRepoUserKind = Index(
    'idx_community_links_repo_user_kind',
    'CREATE UNIQUE INDEX idx_community_links_repo_user_kind ON community_links (repo_id, user_id, kind)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    communityRepos,
    communityRepoCards,
    communityLinks,
    idxCommunityReposDeletedCreated,
    idxCommunityReposAuthor,
    idxCommunityRepoCardsRepo,
    idxCommunityLinksRepoUserKind,
  ];
}

typedef $$CommunityReposTableCreateCompanionBuilder = CommunityReposCompanion Function({
  required String id,
  required String authorId,
  required String authorName,
  required String title,
  required String description,
  Value<String> color,
  Value<String?> coverPath,
  Value<String> cardType,
  Value<String> config,
  Value<int> cardCount,
  Value<String?> contentHash,
  Value<int> version,
  Value<String?> forkedFromRepoId,
  Value<int?> forkedFromVersion,
  Value<String?> sourceDeckId,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$CommunityReposTableUpdateCompanionBuilder = CommunityReposCompanion Function({
  Value<String> id,
  Value<String> authorId,
  Value<String> authorName,
  Value<String> title,
  Value<String> description,
  Value<String> color,
  Value<String?> coverPath,
  Value<String> cardType,
  Value<String> config,
  Value<int> cardCount,
  Value<String?> contentHash,
  Value<int> version,
  Value<String?> forkedFromRepoId,
  Value<int?> forkedFromVersion,
  Value<String?> sourceDeckId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$CommunityReposTableFilterComposer
    extends Composer<_$CommunityDatabase, $CommunityReposTable> {
  $$CommunityReposTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get authorName =>
      $composableBuilder(column: $table.authorName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description =>
      $composableBuilder(column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cardCount =>
      $composableBuilder(column: $table.cardCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get forkedFromRepoId => $composableBuilder(
    column: $table.forkedFromRepoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get forkedFromVersion => $composableBuilder(
    column: $table.forkedFromVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDeckId =>
      $composableBuilder(column: $table.sourceDeckId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$CommunityReposTableOrderingComposer
    extends Composer<_$CommunityDatabase, $CommunityReposTable> {
  $$CommunityReposTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get authorName =>
      $composableBuilder(column: $table.authorName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description =>
      $composableBuilder(column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cardCount =>
      $composableBuilder(column: $table.cardCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get forkedFromRepoId => $composableBuilder(
    column: $table.forkedFromRepoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get forkedFromVersion => $composableBuilder(
    column: $table.forkedFromVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDeckId =>
      $composableBuilder(column: $table.sourceDeckId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$CommunityReposTableAnnotationComposer
    extends Composer<_$CommunityDatabase, $CommunityReposTable> {
  $$CommunityReposTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);

  GeneratedColumn<String> get authorName =>
      $composableBuilder(column: $table.authorName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description =>
      $composableBuilder(column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<String> get config =>
      $composableBuilder(column: $table.config, builder: (column) => column);

  GeneratedColumn<int> get cardCount =>
      $composableBuilder(column: $table.cardCount, builder: (column) => column);

  GeneratedColumn<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get forkedFromRepoId =>
      $composableBuilder(column: $table.forkedFromRepoId, builder: (column) => column);

  GeneratedColumn<int> get forkedFromVersion =>
      $composableBuilder(column: $table.forkedFromVersion, builder: (column) => column);

  GeneratedColumn<String> get sourceDeckId =>
      $composableBuilder(column: $table.sourceDeckId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CommunityReposTableTableManager
    extends
        RootTableManager<
          _$CommunityDatabase,
          $CommunityReposTable,
          CommunityRepoRow,
          $$CommunityReposTableFilterComposer,
          $$CommunityReposTableOrderingComposer,
          $$CommunityReposTableAnnotationComposer,
          $$CommunityReposTableCreateCompanionBuilder,
          $$CommunityReposTableUpdateCompanionBuilder,
          (
            CommunityRepoRow,
            BaseReferences<_$CommunityDatabase, $CommunityReposTable, CommunityRepoRow>,
          ),
          CommunityRepoRow,
          PrefetchHooks Function()
        > {
  $$CommunityReposTableTableManager(_$CommunityDatabase db, $CommunityReposTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommunityReposTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommunityReposTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommunityReposTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> authorId = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String> cardType = const Value.absent(),
                Value<String> config = const Value.absent(),
                Value<int> cardCount = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> forkedFromRepoId = const Value.absent(),
                Value<int?> forkedFromVersion = const Value.absent(),
                Value<String?> sourceDeckId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityReposCompanion(
                id: id,
                authorId: authorId,
                authorName: authorName,
                title: title,
                description: description,
                color: color,
                coverPath: coverPath,
                cardType: cardType,
                config: config,
                cardCount: cardCount,
                contentHash: contentHash,
                version: version,
                forkedFromRepoId: forkedFromRepoId,
                forkedFromVersion: forkedFromVersion,
                sourceDeckId: sourceDeckId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String authorId,
                required String authorName,
                required String title,
                required String description,
                Value<String> color = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String> cardType = const Value.absent(),
                Value<String> config = const Value.absent(),
                Value<int> cardCount = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> forkedFromRepoId = const Value.absent(),
                Value<int?> forkedFromVersion = const Value.absent(),
                Value<String?> sourceDeckId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityReposCompanion.insert(
                id: id,
                authorId: authorId,
                authorName: authorName,
                title: title,
                description: description,
                color: color,
                coverPath: coverPath,
                cardType: cardType,
                config: config,
                cardCount: cardCount,
                contentHash: contentHash,
                version: version,
                forkedFromRepoId: forkedFromRepoId,
                forkedFromVersion: forkedFromVersion,
                sourceDeckId: sourceDeckId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommunityReposTable, CommunityRepoRow>(table),
                  BaseReferences<_$CommunityDatabase, $CommunityReposTable, CommunityRepoRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommunityReposTableProcessedTableManager =
    ProcessedTableManager<
      _$CommunityDatabase,
      $CommunityReposTable,
      CommunityRepoRow,
      $$CommunityReposTableFilterComposer,
      $$CommunityReposTableOrderingComposer,
      $$CommunityReposTableAnnotationComposer,
      $$CommunityReposTableCreateCompanionBuilder,
      $$CommunityReposTableUpdateCompanionBuilder,
      (
        CommunityRepoRow,
        BaseReferences<_$CommunityDatabase, $CommunityReposTable, CommunityRepoRow>,
      ),
      CommunityRepoRow,
      PrefetchHooks Function()
    >;
typedef $$CommunityRepoCardsTableCreateCompanionBuilder = CommunityRepoCardsCompanion Function({
  required String id,
  required String repoId,
  required int sortOrder,
  required String fields,
  Value<int> rowid,
});
typedef $$CommunityRepoCardsTableUpdateCompanionBuilder = CommunityRepoCardsCompanion Function({
  Value<String> id,
  Value<String> repoId,
  Value<int> sortOrder,
  Value<String> fields,
  Value<int> rowid,
});

class $$CommunityRepoCardsTableFilterComposer
    extends Composer<_$CommunityDatabase, $CommunityRepoCardsTable> {
  $$CommunityRepoCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => ColumnFilters(column));
}

class $$CommunityRepoCardsTableOrderingComposer
    extends Composer<_$CommunityDatabase, $CommunityRepoCardsTable> {
  $$CommunityRepoCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => ColumnOrderings(column));
}

class $$CommunityRepoCardsTableAnnotationComposer
    extends Composer<_$CommunityDatabase, $CommunityRepoCardsTable> {
  $$CommunityRepoCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);
}

class $$CommunityRepoCardsTableTableManager
    extends
        RootTableManager<
          _$CommunityDatabase,
          $CommunityRepoCardsTable,
          CommunityRepoCardRow,
          $$CommunityRepoCardsTableFilterComposer,
          $$CommunityRepoCardsTableOrderingComposer,
          $$CommunityRepoCardsTableAnnotationComposer,
          $$CommunityRepoCardsTableCreateCompanionBuilder,
          $$CommunityRepoCardsTableUpdateCompanionBuilder,
          (
            CommunityRepoCardRow,
            BaseReferences<_$CommunityDatabase, $CommunityRepoCardsTable, CommunityRepoCardRow>,
          ),
          CommunityRepoCardRow,
          PrefetchHooks Function()
        > {
  $$CommunityRepoCardsTableTableManager(_$CommunityDatabase db, $CommunityRepoCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommunityRepoCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommunityRepoCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommunityRepoCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> repoId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityRepoCardsCompanion(
                id: id,
                repoId: repoId,
                sortOrder: sortOrder,
                fields: fields,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String repoId,
                required int sortOrder,
                required String fields,
                Value<int> rowid = const Value.absent(),
              }) => CommunityRepoCardsCompanion.insert(
                id: id,
                repoId: repoId,
                sortOrder: sortOrder,
                fields: fields,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommunityRepoCardsTable, CommunityRepoCardRow>(table),
                  BaseReferences<
                    _$CommunityDatabase,
                    $CommunityRepoCardsTable,
                    CommunityRepoCardRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommunityRepoCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$CommunityDatabase,
      $CommunityRepoCardsTable,
      CommunityRepoCardRow,
      $$CommunityRepoCardsTableFilterComposer,
      $$CommunityRepoCardsTableOrderingComposer,
      $$CommunityRepoCardsTableAnnotationComposer,
      $$CommunityRepoCardsTableCreateCompanionBuilder,
      $$CommunityRepoCardsTableUpdateCompanionBuilder,
      (
        CommunityRepoCardRow,
        BaseReferences<_$CommunityDatabase, $CommunityRepoCardsTable, CommunityRepoCardRow>,
      ),
      CommunityRepoCardRow,
      PrefetchHooks Function()
    >;
typedef $$CommunityLinksTableCreateCompanionBuilder = CommunityLinksCompanion Function({
  required String id,
  required String repoId,
  required String userId,
  required String kind,
  Value<String?> localDeckId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CommunityLinksTableUpdateCompanionBuilder = CommunityLinksCompanion Function({
  Value<String> id,
  Value<String> repoId,
  Value<String> userId,
  Value<String> kind,
  Value<String?> localDeckId,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$CommunityLinksTableFilterComposer
    extends Composer<_$CommunityDatabase, $CommunityLinksTable> {
  $$CommunityLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localDeckId =>
      $composableBuilder(column: $table.localDeckId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CommunityLinksTableOrderingComposer
    extends Composer<_$CommunityDatabase, $CommunityLinksTable> {
  $$CommunityLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localDeckId =>
      $composableBuilder(column: $table.localDeckId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CommunityLinksTableAnnotationComposer
    extends Composer<_$CommunityDatabase, $CommunityLinksTable> {
  $$CommunityLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repoId =>
      $composableBuilder(column: $table.repoId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get localDeckId =>
      $composableBuilder(column: $table.localDeckId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CommunityLinksTableTableManager
    extends
        RootTableManager<
          _$CommunityDatabase,
          $CommunityLinksTable,
          CommunityLinkRow,
          $$CommunityLinksTableFilterComposer,
          $$CommunityLinksTableOrderingComposer,
          $$CommunityLinksTableAnnotationComposer,
          $$CommunityLinksTableCreateCompanionBuilder,
          $$CommunityLinksTableUpdateCompanionBuilder,
          (
            CommunityLinkRow,
            BaseReferences<_$CommunityDatabase, $CommunityLinksTable, CommunityLinkRow>,
          ),
          CommunityLinkRow,
          PrefetchHooks Function()
        > {
  $$CommunityLinksTableTableManager(_$CommunityDatabase db, $CommunityLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommunityLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommunityLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommunityLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> repoId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> localDeckId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityLinksCompanion(
                id: id,
                repoId: repoId,
                userId: userId,
                kind: kind,
                localDeckId: localDeckId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String repoId,
                required String userId,
                required String kind,
                Value<String?> localDeckId = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CommunityLinksCompanion.insert(
                id: id,
                repoId: repoId,
                userId: userId,
                kind: kind,
                localDeckId: localDeckId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommunityLinksTable, CommunityLinkRow>(table),
                  BaseReferences<_$CommunityDatabase, $CommunityLinksTable, CommunityLinkRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommunityLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$CommunityDatabase,
      $CommunityLinksTable,
      CommunityLinkRow,
      $$CommunityLinksTableFilterComposer,
      $$CommunityLinksTableOrderingComposer,
      $$CommunityLinksTableAnnotationComposer,
      $$CommunityLinksTableCreateCompanionBuilder,
      $$CommunityLinksTableUpdateCompanionBuilder,
      (
        CommunityLinkRow,
        BaseReferences<_$CommunityDatabase, $CommunityLinksTable, CommunityLinkRow>,
      ),
      CommunityLinkRow,
      PrefetchHooks Function()
    >;

class $CommunityDatabaseManager {
  final _$CommunityDatabase _db;
  $CommunityDatabaseManager(this._db);
  $$CommunityReposTableTableManager get communityRepos =>
      $$CommunityReposTableTableManager(_db, _db.communityRepos);
  $$CommunityRepoCardsTableTableManager get communityRepoCards =>
      $$CommunityRepoCardsTableTableManager(_db, _db.communityRepoCards);
  $$CommunityLinksTableTableManager get communityLinks =>
      $$CommunityLinksTableTableManager(_db, _db.communityLinks);
}
