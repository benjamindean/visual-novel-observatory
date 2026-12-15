// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vndb_catalog.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogEntry _$CatalogEntryFromJson(Map<String, dynamic> json) =>
    _CatalogEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      original: json['original'] as String?,
      imageUrl: json['imageUrl'] as String?,
      imageSexual: (json['imageSexual'] as num?)?.toDouble(),
      imageViolence: (json['imageViolence'] as num?)?.toDouble(),
      description: json['description'] as String?,
      category: json['category'] as String?,
      type: json['type'] as String?,
      lang: json['lang'] as String?,
      groupName: json['group_name'] as String?,
      vnCount: (json['vn_count'] as num?)?.toInt(),
      characterCount: (json['char_count'] as num?)?.toInt(),
      sexual: json['sexual'] as bool? ?? false,
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      links:
          (json['extlinks'] as List<dynamic>?)
              ?.map((e) => VnExternalLink.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$CatalogEntryToJson(_CatalogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'original': instance.original,
      'imageUrl': instance.imageUrl,
      'imageSexual': instance.imageSexual,
      'imageViolence': instance.imageViolence,
      'description': instance.description,
      'category': instance.category,
      'type': instance.type,
      'lang': instance.lang,
      'group_name': instance.groupName,
      'vn_count': instance.vnCount,
      'char_count': instance.characterCount,
      'sexual': instance.sexual,
      'aliases': instance.aliases,
      'extlinks': instance.links,
    };

_VnCredits _$VnCreditsFromJson(Map<String, dynamic> json) => _VnCredits(
  editions:
      (json['editions'] as List<dynamic>?)
          ?.map((e) => VnEdition.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  staff:
      (json['staff'] as List<dynamic>?)
          ?.map((e) => VnCredit.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  voices:
      (json['va'] as List<dynamic>?)
          ?.map(
            (e) => VnVoiceActorAssociation.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$VnCreditsToJson(_VnCredits instance) =>
    <String, dynamic>{
      'editions': instance.editions,
      'staff': instance.staff,
      'va': instance.voices,
    };

_VnEdition _$VnEditionFromJson(Map<String, dynamic> json) => _VnEdition(
  eid: (json['eid'] as num).toInt(),
  name: json['name'] as String,
  lang: json['lang'] as String?,
  official: json['official'] as bool? ?? false,
);

Map<String, dynamic> _$VnEditionToJson(_VnEdition instance) =>
    <String, dynamic>{
      'eid': instance.eid,
      'name': instance.name,
      'lang': instance.lang,
      'official': instance.official,
    };

_VnCredit _$VnCreditFromJson(Map<String, dynamic> json) => _VnCredit(
  person: VnStaff.fromJson(json['person'] as Map<String, dynamic>),
  role: json['role'] as String,
  eid: (json['eid'] as num?)?.toInt(),
  note: json['note'] as String?,
);

Map<String, dynamic> _$VnCreditToJson(_VnCredit instance) => <String, dynamic>{
  'person': instance.person,
  'role': instance.role,
  'eid': instance.eid,
  'note': instance.note,
};

_VnQuote _$VnQuoteFromJson(Map<String, dynamic> json) => _VnQuote(
  id: json['id'] as String,
  quote: json['quote'] as String,
  score: (json['score'] as num).toInt(),
  character: json['character'] == null
      ? null
      : CatalogEntry.fromJson(json['character'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VnQuoteToJson(_VnQuote instance) => <String, dynamic>{
  'id': instance.id,
  'quote': instance.quote,
  'score': instance.score,
  'character': instance.character,
};
