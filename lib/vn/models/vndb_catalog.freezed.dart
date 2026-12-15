// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vndb_catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogEntry {

 String get id; String get name; String? get original; String? get imageUrl; double? get imageSexual; double? get imageViolence; String? get description; String? get category; String? get type; String? get lang;@JsonKey(name: 'group_name') String? get groupName;@JsonKey(name: 'vn_count') int? get vnCount;@JsonKey(name: 'char_count') int? get characterCount; bool get sexual; List<String> get aliases;@JsonKey(name: 'extlinks') List<VnExternalLink> get links;
/// Create a copy of CatalogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogEntryCopyWith<CatalogEntry> get copyWith => _$CatalogEntryCopyWithImpl<CatalogEntry>(this as CatalogEntry, _$identity);

  /// Serializes this CatalogEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CatalogEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.imageSexual, _this.imageSexual) || other.imageSexual == _this.imageSexual)&&(identical(other.imageViolence, _this.imageViolence) || other.imageViolence == _this.imageViolence)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.lang, _this.lang) || other.lang == _this.lang)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName)&&(identical(other.vnCount, _this.vnCount) || other.vnCount == _this.vnCount)&&(identical(other.characterCount, _this.characterCount) || other.characterCount == _this.characterCount)&&(identical(other.sexual, _this.sexual) || other.sexual == _this.sexual)&&const DeepCollectionEquality().equals(other.aliases, _this.aliases)&&const DeepCollectionEquality().equals(other.links, _this.links));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CatalogEntry;
  return Object.hash(runtimeType,_this.id,_this.name,_this.original,_this.imageUrl,_this.imageSexual,_this.imageViolence,_this.description,_this.category,_this.type,_this.lang,_this.groupName,_this.vnCount,_this.characterCount,_this.sexual,const DeepCollectionEquality().hash(_this.aliases),const DeepCollectionEquality().hash(_this.links));
}

@override
String toString() {
  final _this = this as CatalogEntry;
  return 'CatalogEntry(id: ${_this.id}, name: ${_this.name}, original: ${_this.original}, imageUrl: ${_this.imageUrl}, imageSexual: ${_this.imageSexual}, imageViolence: ${_this.imageViolence}, description: ${_this.description}, category: ${_this.category}, type: ${_this.type}, lang: ${_this.lang}, groupName: ${_this.groupName}, vnCount: ${_this.vnCount}, characterCount: ${_this.characterCount}, sexual: ${_this.sexual}, aliases: ${_this.aliases}, links: ${_this.links})';
}


}

/// @nodoc
abstract mixin class $CatalogEntryCopyWith<$Res>  {
  factory $CatalogEntryCopyWith(CatalogEntry value, $Res Function(CatalogEntry) _then) = _$CatalogEntryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? original, String? imageUrl, double? imageSexual, double? imageViolence, String? description, String? category, String? type, String? lang,@JsonKey(name: 'group_name') String? groupName,@JsonKey(name: 'vn_count') int? vnCount,@JsonKey(name: 'char_count') int? characterCount, bool sexual, List<String> aliases,@JsonKey(name: 'extlinks') List<VnExternalLink> links
});




}
/// @nodoc
class _$CatalogEntryCopyWithImpl<$Res>
    implements $CatalogEntryCopyWith<$Res> {
  _$CatalogEntryCopyWithImpl(this._self, this._then);

  final CatalogEntry _self;
  final $Res Function(CatalogEntry) _then;

/// Create a copy of CatalogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? original = freezed,Object? imageUrl = freezed,Object? imageSexual = freezed,Object? imageViolence = freezed,Object? description = freezed,Object? category = freezed,Object? type = freezed,Object? lang = freezed,Object? groupName = freezed,Object? vnCount = freezed,Object? characterCount = freezed,Object? sexual = null,Object? aliases = null,Object? links = null,}) {
  return _then(CatalogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,imageSexual: freezed == imageSexual ? _self.imageSexual : imageSexual // ignore: cast_nullable_to_non_nullable
as double?,imageViolence: freezed == imageViolence ? _self.imageViolence : imageViolence // ignore: cast_nullable_to_non_nullable
as double?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,lang: freezed == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,vnCount: freezed == vnCount ? _self.vnCount : vnCount // ignore: cast_nullable_to_non_nullable
as int?,characterCount: freezed == characterCount ? _self.characterCount : characterCount // ignore: cast_nullable_to_non_nullable
as int?,sexual: null == sexual ? _self.sexual : sexual // ignore: cast_nullable_to_non_nullable
as bool,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,links: null == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<VnExternalLink>,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogEntry].
extension CatalogEntryPatterns on CatalogEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogEntry value)  $default,){
final _that = this;
switch (_that) {
case _CatalogEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? original,  String? imageUrl,  double? imageSexual,  double? imageViolence,  String? description,  String? category,  String? type,  String? lang, @JsonKey(name: 'group_name')  String? groupName, @JsonKey(name: 'vn_count')  int? vnCount, @JsonKey(name: 'char_count')  int? characterCount,  bool sexual,  List<String> aliases, @JsonKey(name: 'extlinks')  List<VnExternalLink> links)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogEntry() when $default != null:
return $default(_that.id,_that.name,_that.original,_that.imageUrl,_that.imageSexual,_that.imageViolence,_that.description,_that.category,_that.type,_that.lang,_that.groupName,_that.vnCount,_that.characterCount,_that.sexual,_that.aliases,_that.links);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? original,  String? imageUrl,  double? imageSexual,  double? imageViolence,  String? description,  String? category,  String? type,  String? lang, @JsonKey(name: 'group_name')  String? groupName, @JsonKey(name: 'vn_count')  int? vnCount, @JsonKey(name: 'char_count')  int? characterCount,  bool sexual,  List<String> aliases, @JsonKey(name: 'extlinks')  List<VnExternalLink> links)  $default,) {final _that = this;
switch (_that) {
case _CatalogEntry():
return $default(_that.id,_that.name,_that.original,_that.imageUrl,_that.imageSexual,_that.imageViolence,_that.description,_that.category,_that.type,_that.lang,_that.groupName,_that.vnCount,_that.characterCount,_that.sexual,_that.aliases,_that.links);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? original,  String? imageUrl,  double? imageSexual,  double? imageViolence,  String? description,  String? category,  String? type,  String? lang, @JsonKey(name: 'group_name')  String? groupName, @JsonKey(name: 'vn_count')  int? vnCount, @JsonKey(name: 'char_count')  int? characterCount,  bool sexual,  List<String> aliases, @JsonKey(name: 'extlinks')  List<VnExternalLink> links)?  $default,) {final _that = this;
switch (_that) {
case _CatalogEntry() when $default != null:
return $default(_that.id,_that.name,_that.original,_that.imageUrl,_that.imageSexual,_that.imageViolence,_that.description,_that.category,_that.type,_that.lang,_that.groupName,_that.vnCount,_that.characterCount,_that.sexual,_that.aliases,_that.links);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogEntry implements CatalogEntry {
  const _CatalogEntry({required this.id, required this.name, this.original, this.imageUrl, this.imageSexual, this.imageViolence, this.description, this.category, this.type, this.lang, @JsonKey(name: 'group_name') this.groupName, @JsonKey(name: 'vn_count') this.vnCount, @JsonKey(name: 'char_count') this.characterCount, this.sexual = false,  List<String> aliases = const [], @JsonKey(name: 'extlinks')  List<VnExternalLink> links = const []}): _aliases = aliases,_links = links;
  factory _CatalogEntry.fromJson(Map<String, dynamic> json) => _$CatalogEntryFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? original;
@override final  String? imageUrl;
@override final  double? imageSexual;
@override final  double? imageViolence;
@override final  String? description;
@override final  String? category;
@override final  String? type;
@override final  String? lang;
@override@JsonKey(name: 'group_name') final  String? groupName;
@override@JsonKey(name: 'vn_count') final  int? vnCount;
@override@JsonKey(name: 'char_count') final  int? characterCount;
@override@JsonKey() final  bool sexual;
 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}

 final  List<VnExternalLink> _links;
@override@JsonKey(name: 'extlinks') List<VnExternalLink> get links {
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_links);
}


/// Create a copy of CatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogEntryCopyWith<_CatalogEntry> get copyWith => __$CatalogEntryCopyWithImpl<_CatalogEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.original, original) || other.original == original)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.imageSexual, imageSexual) || other.imageSexual == imageSexual)&&(identical(other.imageViolence, imageViolence) || other.imageViolence == imageViolence)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.type, type) || other.type == type)&&(identical(other.lang, lang) || other.lang == lang)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.vnCount, vnCount) || other.vnCount == vnCount)&&(identical(other.characterCount, characterCount) || other.characterCount == characterCount)&&(identical(other.sexual, sexual) || other.sexual == sexual)&&const DeepCollectionEquality().equals(other.aliases, _aliases)&&const DeepCollectionEquality().equals(other.links, _links));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,original,imageUrl,imageSexual,imageViolence,description,category,type,lang,groupName,vnCount,characterCount,sexual,const DeepCollectionEquality().hash(_aliases),const DeepCollectionEquality().hash(_links));
}

@override
String toString() {
    return 'CatalogEntry(id: $id, name: $name, original: $original, imageUrl: $imageUrl, imageSexual: $imageSexual, imageViolence: $imageViolence, description: $description, category: $category, type: $type, lang: $lang, groupName: $groupName, vnCount: $vnCount, characterCount: $characterCount, sexual: $sexual, aliases: $aliases, links: $links)';
}


}

/// @nodoc
abstract mixin class _$CatalogEntryCopyWith<$Res> implements $CatalogEntryCopyWith<$Res> {
  factory _$CatalogEntryCopyWith(_CatalogEntry value, $Res Function(_CatalogEntry) _then) = __$CatalogEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? original, String? imageUrl, double? imageSexual, double? imageViolence, String? description, String? category, String? type, String? lang,@JsonKey(name: 'group_name') String? groupName,@JsonKey(name: 'vn_count') int? vnCount,@JsonKey(name: 'char_count') int? characterCount, bool sexual, List<String> aliases,@JsonKey(name: 'extlinks') List<VnExternalLink> links
});




}
/// @nodoc
class __$CatalogEntryCopyWithImpl<$Res>
    implements _$CatalogEntryCopyWith<$Res> {
  __$CatalogEntryCopyWithImpl(this._self, this._then);

  final _CatalogEntry _self;
  final $Res Function(_CatalogEntry) _then;

/// Create a copy of CatalogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? original = freezed,Object? imageUrl = freezed,Object? imageSexual = freezed,Object? imageViolence = freezed,Object? description = freezed,Object? category = freezed,Object? type = freezed,Object? lang = freezed,Object? groupName = freezed,Object? vnCount = freezed,Object? characterCount = freezed,Object? sexual = null,Object? aliases = null,Object? links = null,}) {
  return _then(_CatalogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,imageSexual: freezed == imageSexual ? _self.imageSexual : imageSexual // ignore: cast_nullable_to_non_nullable
as double?,imageViolence: freezed == imageViolence ? _self.imageViolence : imageViolence // ignore: cast_nullable_to_non_nullable
as double?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,lang: freezed == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,vnCount: freezed == vnCount ? _self.vnCount : vnCount // ignore: cast_nullable_to_non_nullable
as int?,characterCount: freezed == characterCount ? _self.characterCount : characterCount // ignore: cast_nullable_to_non_nullable
as int?,sexual: null == sexual ? _self.sexual : sexual // ignore: cast_nullable_to_non_nullable
as bool,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,links: null == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<VnExternalLink>,
  ));
}


}


/// @nodoc
mixin _$VnCredits {

 List<VnEdition> get editions;@JsonKey(name: 'staff') List<VnCredit> get staff;@JsonKey(name: 'va') List<VnVoiceActorAssociation> get voices;
/// Create a copy of VnCredits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VnCreditsCopyWith<VnCredits> get copyWith => _$VnCreditsCopyWithImpl<VnCredits>(this as VnCredits, _$identity);

  /// Serializes this VnCredits to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VnCredits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VnCredits&&const DeepCollectionEquality().equals(other.editions, _this.editions)&&const DeepCollectionEquality().equals(other.staff, _this.staff)&&const DeepCollectionEquality().equals(other.voices, _this.voices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VnCredits;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.editions),const DeepCollectionEquality().hash(_this.staff),const DeepCollectionEquality().hash(_this.voices));
}

@override
String toString() {
  final _this = this as VnCredits;
  return 'VnCredits(editions: ${_this.editions}, staff: ${_this.staff}, voices: ${_this.voices})';
}


}

/// @nodoc
abstract mixin class $VnCreditsCopyWith<$Res>  {
  factory $VnCreditsCopyWith(VnCredits value, $Res Function(VnCredits) _then) = _$VnCreditsCopyWithImpl;
@useResult
$Res call({
 List<VnEdition> editions,@JsonKey(name: 'staff') List<VnCredit> staff,@JsonKey(name: 'va') List<VnVoiceActorAssociation> voices
});




}
/// @nodoc
class _$VnCreditsCopyWithImpl<$Res>
    implements $VnCreditsCopyWith<$Res> {
  _$VnCreditsCopyWithImpl(this._self, this._then);

  final VnCredits _self;
  final $Res Function(VnCredits) _then;

/// Create a copy of VnCredits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? editions = null,Object? staff = null,Object? voices = null,}) {
  return _then(VnCredits(
editions: null == editions ? _self.editions : editions // ignore: cast_nullable_to_non_nullable
as List<VnEdition>,staff: null == staff ? _self.staff : staff // ignore: cast_nullable_to_non_nullable
as List<VnCredit>,voices: null == voices ? _self.voices : voices // ignore: cast_nullable_to_non_nullable
as List<VnVoiceActorAssociation>,
  ));
}

}


/// Adds pattern-matching-related methods to [VnCredits].
extension VnCreditsPatterns on VnCredits {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VnCredits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VnCredits() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VnCredits value)  $default,){
final _that = this;
switch (_that) {
case _VnCredits():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VnCredits value)?  $default,){
final _that = this;
switch (_that) {
case _VnCredits() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VnEdition> editions, @JsonKey(name: 'staff')  List<VnCredit> staff, @JsonKey(name: 'va')  List<VnVoiceActorAssociation> voices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VnCredits() when $default != null:
return $default(_that.editions,_that.staff,_that.voices);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VnEdition> editions, @JsonKey(name: 'staff')  List<VnCredit> staff, @JsonKey(name: 'va')  List<VnVoiceActorAssociation> voices)  $default,) {final _that = this;
switch (_that) {
case _VnCredits():
return $default(_that.editions,_that.staff,_that.voices);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VnEdition> editions, @JsonKey(name: 'staff')  List<VnCredit> staff, @JsonKey(name: 'va')  List<VnVoiceActorAssociation> voices)?  $default,) {final _that = this;
switch (_that) {
case _VnCredits() when $default != null:
return $default(_that.editions,_that.staff,_that.voices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VnCredits implements VnCredits {
  const _VnCredits({ List<VnEdition> editions = const [], @JsonKey(name: 'staff')  List<VnCredit> staff = const [], @JsonKey(name: 'va')  List<VnVoiceActorAssociation> voices = const []}): _editions = editions,_staff = staff,_voices = voices;
  factory _VnCredits.fromJson(Map<String, dynamic> json) => _$VnCreditsFromJson(json);

 final  List<VnEdition> _editions;
@override@JsonKey() List<VnEdition> get editions {
  if (_editions is EqualUnmodifiableListView) return _editions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_editions);
}

 final  List<VnCredit> _staff;
@override@JsonKey(name: 'staff') List<VnCredit> get staff {
  if (_staff is EqualUnmodifiableListView) return _staff;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_staff);
}

 final  List<VnVoiceActorAssociation> _voices;
@override@JsonKey(name: 'va') List<VnVoiceActorAssociation> get voices {
  if (_voices is EqualUnmodifiableListView) return _voices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_voices);
}


/// Create a copy of VnCredits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VnCreditsCopyWith<_VnCredits> get copyWith => __$VnCreditsCopyWithImpl<_VnCredits>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VnCreditsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VnCredits&&const DeepCollectionEquality().equals(other.editions, _editions)&&const DeepCollectionEquality().equals(other.staff, _staff)&&const DeepCollectionEquality().equals(other.voices, _voices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_editions),const DeepCollectionEquality().hash(_staff),const DeepCollectionEquality().hash(_voices));
}

@override
String toString() {
    return 'VnCredits(editions: $editions, staff: $staff, voices: $voices)';
}


}

/// @nodoc
abstract mixin class _$VnCreditsCopyWith<$Res> implements $VnCreditsCopyWith<$Res> {
  factory _$VnCreditsCopyWith(_VnCredits value, $Res Function(_VnCredits) _then) = __$VnCreditsCopyWithImpl;
@override @useResult
$Res call({
 List<VnEdition> editions,@JsonKey(name: 'staff') List<VnCredit> staff,@JsonKey(name: 'va') List<VnVoiceActorAssociation> voices
});




}
/// @nodoc
class __$VnCreditsCopyWithImpl<$Res>
    implements _$VnCreditsCopyWith<$Res> {
  __$VnCreditsCopyWithImpl(this._self, this._then);

  final _VnCredits _self;
  final $Res Function(_VnCredits) _then;

/// Create a copy of VnCredits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? editions = null,Object? staff = null,Object? voices = null,}) {
  return _then(_VnCredits(
editions: null == editions ? _self._editions : editions // ignore: cast_nullable_to_non_nullable
as List<VnEdition>,staff: null == staff ? _self._staff : staff // ignore: cast_nullable_to_non_nullable
as List<VnCredit>,voices: null == voices ? _self._voices : voices // ignore: cast_nullable_to_non_nullable
as List<VnVoiceActorAssociation>,
  ));
}


}


/// @nodoc
mixin _$VnEdition {

 int get eid; String get name; String? get lang; bool get official;
/// Create a copy of VnEdition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VnEditionCopyWith<VnEdition> get copyWith => _$VnEditionCopyWithImpl<VnEdition>(this as VnEdition, _$identity);

  /// Serializes this VnEdition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VnEdition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VnEdition&&(identical(other.eid, _this.eid) || other.eid == _this.eid)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lang, _this.lang) || other.lang == _this.lang)&&(identical(other.official, _this.official) || other.official == _this.official));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VnEdition;
  return Object.hash(runtimeType,_this.eid,_this.name,_this.lang,_this.official);
}

@override
String toString() {
  final _this = this as VnEdition;
  return 'VnEdition(eid: ${_this.eid}, name: ${_this.name}, lang: ${_this.lang}, official: ${_this.official})';
}


}

/// @nodoc
abstract mixin class $VnEditionCopyWith<$Res>  {
  factory $VnEditionCopyWith(VnEdition value, $Res Function(VnEdition) _then) = _$VnEditionCopyWithImpl;
@useResult
$Res call({
 int eid, String name, String? lang, bool official
});




}
/// @nodoc
class _$VnEditionCopyWithImpl<$Res>
    implements $VnEditionCopyWith<$Res> {
  _$VnEditionCopyWithImpl(this._self, this._then);

  final VnEdition _self;
  final $Res Function(VnEdition) _then;

/// Create a copy of VnEdition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? eid = null,Object? name = null,Object? lang = freezed,Object? official = null,}) {
  return _then(VnEdition(
eid: null == eid ? _self.eid : eid // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lang: freezed == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as String?,official: null == official ? _self.official : official // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VnEdition].
extension VnEditionPatterns on VnEdition {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VnEdition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VnEdition() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VnEdition value)  $default,){
final _that = this;
switch (_that) {
case _VnEdition():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VnEdition value)?  $default,){
final _that = this;
switch (_that) {
case _VnEdition() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int eid,  String name,  String? lang,  bool official)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VnEdition() when $default != null:
return $default(_that.eid,_that.name,_that.lang,_that.official);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int eid,  String name,  String? lang,  bool official)  $default,) {final _that = this;
switch (_that) {
case _VnEdition():
return $default(_that.eid,_that.name,_that.lang,_that.official);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int eid,  String name,  String? lang,  bool official)?  $default,) {final _that = this;
switch (_that) {
case _VnEdition() when $default != null:
return $default(_that.eid,_that.name,_that.lang,_that.official);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VnEdition implements VnEdition {
  const _VnEdition({required this.eid, required this.name, this.lang, this.official = false});
  factory _VnEdition.fromJson(Map<String, dynamic> json) => _$VnEditionFromJson(json);

@override final  int eid;
@override final  String name;
@override final  String? lang;
@override@JsonKey() final  bool official;

/// Create a copy of VnEdition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VnEditionCopyWith<_VnEdition> get copyWith => __$VnEditionCopyWithImpl<_VnEdition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VnEditionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VnEdition&&(identical(other.eid, eid) || other.eid == eid)&&(identical(other.name, name) || other.name == name)&&(identical(other.lang, lang) || other.lang == lang)&&(identical(other.official, official) || other.official == official));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,eid,name,lang,official);
}

@override
String toString() {
    return 'VnEdition(eid: $eid, name: $name, lang: $lang, official: $official)';
}


}

/// @nodoc
abstract mixin class _$VnEditionCopyWith<$Res> implements $VnEditionCopyWith<$Res> {
  factory _$VnEditionCopyWith(_VnEdition value, $Res Function(_VnEdition) _then) = __$VnEditionCopyWithImpl;
@override @useResult
$Res call({
 int eid, String name, String? lang, bool official
});




}
/// @nodoc
class __$VnEditionCopyWithImpl<$Res>
    implements _$VnEditionCopyWith<$Res> {
  __$VnEditionCopyWithImpl(this._self, this._then);

  final _VnEdition _self;
  final $Res Function(_VnEdition) _then;

/// Create a copy of VnEdition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? eid = null,Object? name = null,Object? lang = freezed,Object? official = null,}) {
  return _then(_VnEdition(
eid: null == eid ? _self.eid : eid // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lang: freezed == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as String?,official: null == official ? _self.official : official // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$VnCredit {

 VnStaff get person; String get role; int? get eid; String? get note;
/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VnCreditCopyWith<VnCredit> get copyWith => _$VnCreditCopyWithImpl<VnCredit>(this as VnCredit, _$identity);

  /// Serializes this VnCredit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VnCredit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VnCredit&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.eid, _this.eid) || other.eid == _this.eid)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VnCredit;
  return Object.hash(runtimeType,_this.person,_this.role,_this.eid,_this.note);
}

@override
String toString() {
  final _this = this as VnCredit;
  return 'VnCredit(person: ${_this.person}, role: ${_this.role}, eid: ${_this.eid}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $VnCreditCopyWith<$Res>  {
  factory $VnCreditCopyWith(VnCredit value, $Res Function(VnCredit) _then) = _$VnCreditCopyWithImpl;
@useResult
$Res call({
 VnStaff person, String role, int? eid, String? note
});


$VnStaffCopyWith<$Res> get person;

}
/// @nodoc
class _$VnCreditCopyWithImpl<$Res>
    implements $VnCreditCopyWith<$Res> {
  _$VnCreditCopyWithImpl(this._self, this._then);

  final VnCredit _self;
  final $Res Function(VnCredit) _then;

/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? person = null,Object? role = null,Object? eid = freezed,Object? note = freezed,}) {
  return _then(VnCredit(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as VnStaff,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,eid: freezed == eid ? _self.eid : eid // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VnStaffCopyWith<$Res> get person {

  return $VnStaffCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// Adds pattern-matching-related methods to [VnCredit].
extension VnCreditPatterns on VnCredit {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VnCredit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VnCredit() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VnCredit value)  $default,){
final _that = this;
switch (_that) {
case _VnCredit():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VnCredit value)?  $default,){
final _that = this;
switch (_that) {
case _VnCredit() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VnStaff person,  String role,  int? eid,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VnCredit() when $default != null:
return $default(_that.person,_that.role,_that.eid,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VnStaff person,  String role,  int? eid,  String? note)  $default,) {final _that = this;
switch (_that) {
case _VnCredit():
return $default(_that.person,_that.role,_that.eid,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VnStaff person,  String role,  int? eid,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _VnCredit() when $default != null:
return $default(_that.person,_that.role,_that.eid,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VnCredit implements VnCredit {
  const _VnCredit({required this.person, required this.role, this.eid, this.note});
  factory _VnCredit.fromJson(Map<String, dynamic> json) => _$VnCreditFromJson(json);

@override final  VnStaff person;
@override final  String role;
@override final  int? eid;
@override final  String? note;

/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VnCreditCopyWith<_VnCredit> get copyWith => __$VnCreditCopyWithImpl<_VnCredit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VnCreditToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VnCredit&&(identical(other.person, person) || other.person == person)&&(identical(other.role, role) || other.role == role)&&(identical(other.eid, eid) || other.eid == eid)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,person,role,eid,note);
}

@override
String toString() {
    return 'VnCredit(person: $person, role: $role, eid: $eid, note: $note)';
}


}

/// @nodoc
abstract mixin class _$VnCreditCopyWith<$Res> implements $VnCreditCopyWith<$Res> {
  factory _$VnCreditCopyWith(_VnCredit value, $Res Function(_VnCredit) _then) = __$VnCreditCopyWithImpl;
@override @useResult
$Res call({
 VnStaff person, String role, int? eid, String? note
});


@override $VnStaffCopyWith<$Res> get person;

}
/// @nodoc
class __$VnCreditCopyWithImpl<$Res>
    implements _$VnCreditCopyWith<$Res> {
  __$VnCreditCopyWithImpl(this._self, this._then);

  final _VnCredit _self;
  final $Res Function(_VnCredit) _then;

/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? person = null,Object? role = null,Object? eid = freezed,Object? note = freezed,}) {
  return _then(_VnCredit(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as VnStaff,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,eid: freezed == eid ? _self.eid : eid // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of VnCredit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VnStaffCopyWith<$Res> get person {

  return $VnStaffCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// @nodoc
mixin _$VnQuote {

 String get id; String get quote; int get score; CatalogEntry? get character;
/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VnQuoteCopyWith<VnQuote> get copyWith => _$VnQuoteCopyWithImpl<VnQuote>(this as VnQuote, _$identity);

  /// Serializes this VnQuote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VnQuote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VnQuote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.quote, _this.quote) || other.quote == _this.quote)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.character, _this.character) || other.character == _this.character));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VnQuote;
  return Object.hash(runtimeType,_this.id,_this.quote,_this.score,_this.character);
}

@override
String toString() {
  final _this = this as VnQuote;
  return 'VnQuote(id: ${_this.id}, quote: ${_this.quote}, score: ${_this.score}, character: ${_this.character})';
}


}

/// @nodoc
abstract mixin class $VnQuoteCopyWith<$Res>  {
  factory $VnQuoteCopyWith(VnQuote value, $Res Function(VnQuote) _then) = _$VnQuoteCopyWithImpl;
@useResult
$Res call({
 String id, String quote, int score, CatalogEntry? character
});


$CatalogEntryCopyWith<$Res>? get character;

}
/// @nodoc
class _$VnQuoteCopyWithImpl<$Res>
    implements $VnQuoteCopyWith<$Res> {
  _$VnQuoteCopyWithImpl(this._self, this._then);

  final VnQuote _self;
  final $Res Function(VnQuote) _then;

/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? quote = null,Object? score = null,Object? character = freezed,}) {
  return _then(VnQuote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as CatalogEntry?,
  ));
}
/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogEntryCopyWith<$Res>? get character {
    if (_self.character == null) {
    return null;
  }

  return $CatalogEntryCopyWith<$Res>(_self.character!, (value) {
    return _then(_self.copyWith(character: value));
  });
}
}


/// Adds pattern-matching-related methods to [VnQuote].
extension VnQuotePatterns on VnQuote {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VnQuote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VnQuote() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VnQuote value)  $default,){
final _that = this;
switch (_that) {
case _VnQuote():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VnQuote value)?  $default,){
final _that = this;
switch (_that) {
case _VnQuote() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String quote,  int score,  CatalogEntry? character)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VnQuote() when $default != null:
return $default(_that.id,_that.quote,_that.score,_that.character);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String quote,  int score,  CatalogEntry? character)  $default,) {final _that = this;
switch (_that) {
case _VnQuote():
return $default(_that.id,_that.quote,_that.score,_that.character);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String quote,  int score,  CatalogEntry? character)?  $default,) {final _that = this;
switch (_that) {
case _VnQuote() when $default != null:
return $default(_that.id,_that.quote,_that.score,_that.character);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VnQuote implements VnQuote {
  const _VnQuote({required this.id, required this.quote, required this.score, this.character});
  factory _VnQuote.fromJson(Map<String, dynamic> json) => _$VnQuoteFromJson(json);

@override final  String id;
@override final  String quote;
@override final  int score;
@override final  CatalogEntry? character;

/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VnQuoteCopyWith<_VnQuote> get copyWith => __$VnQuoteCopyWithImpl<_VnQuote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VnQuoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VnQuote&&(identical(other.id, id) || other.id == id)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.score, score) || other.score == score)&&(identical(other.character, character) || other.character == character));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,quote,score,character);
}

@override
String toString() {
    return 'VnQuote(id: $id, quote: $quote, score: $score, character: $character)';
}


}

/// @nodoc
abstract mixin class _$VnQuoteCopyWith<$Res> implements $VnQuoteCopyWith<$Res> {
  factory _$VnQuoteCopyWith(_VnQuote value, $Res Function(_VnQuote) _then) = __$VnQuoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String quote, int score, CatalogEntry? character
});


@override $CatalogEntryCopyWith<$Res>? get character;

}
/// @nodoc
class __$VnQuoteCopyWithImpl<$Res>
    implements _$VnQuoteCopyWith<$Res> {
  __$VnQuoteCopyWithImpl(this._self, this._then);

  final _VnQuote _self;
  final $Res Function(_VnQuote) _then;

/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? quote = null,Object? score = null,Object? character = freezed,}) {
  return _then(_VnQuote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as CatalogEntry?,
  ));
}

/// Create a copy of VnQuote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogEntryCopyWith<$Res>? get character {
    if (_self.character == null) {
    return null;
  }

  return $CatalogEntryCopyWith<$Res>(_self.character!, (value) {
    return _then(_self.copyWith(character: value));
  });
}
}

// dart format on
