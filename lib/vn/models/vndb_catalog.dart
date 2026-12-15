// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vn_external_link.dart';
import 'vn_staff.dart';
import 'vn_voice_actor.dart';

part 'vndb_catalog.freezed.dart';
part 'vndb_catalog.g.dart';

enum CatalogKind {
  character('Characters'),
  trait('Traits'),
  tag('Tags'),
  staff('Staff'),
  producer('Producers');

  const CatalogKind(this.label);

  final String label;
}

typedef CatalogPage<T> = ({List<T> entries, bool hasMore});

@freezed
abstract class CatalogEntry with _$CatalogEntry {
  const factory CatalogEntry({
    required String id,
    required String name,
    String? original,
    String? imageUrl,
    double? imageSexual,
    double? imageViolence,
    String? description,
    String? category,
    String? type,
    String? lang,
    @JsonKey(name: 'group_name') String? groupName,
    @JsonKey(name: 'vn_count') int? vnCount,
    @JsonKey(name: 'char_count') int? characterCount,
    @Default(false) bool sexual,
    @Default([]) List<String> aliases,
    @JsonKey(name: 'extlinks') @Default([]) List<VnExternalLink> links,
  }) = _CatalogEntry;

  factory CatalogEntry.fromJson(Map<String, dynamic> json) =>
      _$CatalogEntryFromJson({
        ...json,
        if (json['aliases'] case final List<dynamic> aliases)
          'aliases': [
            for (final alias in aliases)
              if (alias is String)
                alias
              else if (alias case {'name': final String name, 'ismain': false})
                name,
          ],
      });
}

@freezed
abstract class VnCredits with _$VnCredits {
  const factory VnCredits({
    @Default([]) List<VnEdition> editions,
    @JsonKey(name: 'staff') @Default([]) List<VnCredit> staff,
    @JsonKey(name: 'va') @Default([]) List<VnVoiceActorAssociation> voices,
  }) = _VnCredits;

  factory VnCredits.fromJson(Map<String, dynamic> json) =>
      _$VnCreditsFromJson(json);
}

@freezed
abstract class VnEdition with _$VnEdition {
  const factory VnEdition({
    required int eid,
    required String name,
    String? lang,
    @Default(false) bool official,
  }) = _VnEdition;

  factory VnEdition.fromJson(Map<String, dynamic> json) =>
      _$VnEditionFromJson(json);
}

@freezed
abstract class VnCredit with _$VnCredit {
  const factory VnCredit({
    required VnStaff person,
    required String role,
    int? eid,
    String? note,
  }) = _VnCredit;

  factory VnCredit.fromJson(Map<String, dynamic> json) =>
      _$VnCreditFromJson({...json, 'person': json['person'] ?? json});
}

@freezed
abstract class VnQuote with _$VnQuote {
  const factory VnQuote({
    required String id,
    required String quote,
    required int score,
    CatalogEntry? character,
  }) = _VnQuote;

  factory VnQuote.fromJson(Map<String, dynamic> json) =>
      _$VnQuoteFromJson(json);
}
