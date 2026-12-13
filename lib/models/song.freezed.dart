// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Song {

 String get id; String get title; String get artist; String get genre; String get language; int get durationSeconds;@ColorIntConverter() int get coverColor; String? get coverUrl; bool get isFeatured; int? get bpm;@SongDifficultyConverter() SongDifficulty? get difficulty; String? get midiRefPath;
/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongCopyWith<Song> get copyWith => _$SongCopyWithImpl<Song>(this as Song, _$identity);

  /// Serializes this Song to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Song;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Song&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.artist, _this.artist) || other.artist == _this.artist)&&(identical(other.genre, _this.genre) || other.genre == _this.genre)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.coverColor, _this.coverColor) || other.coverColor == _this.coverColor)&&(identical(other.coverUrl, _this.coverUrl) || other.coverUrl == _this.coverUrl)&&(identical(other.isFeatured, _this.isFeatured) || other.isFeatured == _this.isFeatured)&&(identical(other.bpm, _this.bpm) || other.bpm == _this.bpm)&&(identical(other.difficulty, _this.difficulty) || other.difficulty == _this.difficulty)&&(identical(other.midiRefPath, _this.midiRefPath) || other.midiRefPath == _this.midiRefPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Song;
  return Object.hash(runtimeType,_this.id,_this.title,_this.artist,_this.genre,_this.language,_this.durationSeconds,_this.coverColor,_this.coverUrl,_this.isFeatured,_this.bpm,_this.difficulty,_this.midiRefPath);
}

@override
String toString() {
  final _this = this as Song;
  return 'Song(id: ${_this.id}, title: ${_this.title}, artist: ${_this.artist}, genre: ${_this.genre}, language: ${_this.language}, durationSeconds: ${_this.durationSeconds}, coverColor: ${_this.coverColor}, coverUrl: ${_this.coverUrl}, isFeatured: ${_this.isFeatured}, bpm: ${_this.bpm}, difficulty: ${_this.difficulty}, midiRefPath: ${_this.midiRefPath})';
}


}

/// @nodoc
abstract mixin class $SongCopyWith<$Res>  {
  factory $SongCopyWith(Song value, $Res Function(Song) _then) = _$SongCopyWithImpl;
@useResult
$Res call({
 String id, String title, String artist, String genre, String language, int durationSeconds,@ColorIntConverter() int coverColor, String? coverUrl, bool isFeatured, int? bpm,@SongDifficultyConverter() SongDifficulty? difficulty, String? midiRefPath
});


$SongDifficultyCopyWith<$Res>? get difficulty;

}
/// @nodoc
class _$SongCopyWithImpl<$Res>
    implements $SongCopyWith<$Res> {
  _$SongCopyWithImpl(this._self, this._then);

  final Song _self;
  final $Res Function(Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? artist = null,Object? genre = null,Object? language = null,Object? durationSeconds = null,Object? coverColor = null,Object? coverUrl = freezed,Object? isFeatured = null,Object? bpm = freezed,Object? difficulty = freezed,Object? midiRefPath = freezed,}) {
  return _then(Song(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,artist: null == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String,genre: null == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,coverColor: null == coverColor ? _self.coverColor : coverColor // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,bpm: freezed == bpm ? _self.bpm : bpm // ignore: cast_nullable_to_non_nullable
as int?,difficulty: freezed == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as SongDifficulty?,midiRefPath: freezed == midiRefPath ? _self.midiRefPath : midiRefPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongDifficultyCopyWith<$Res>? get difficulty {
    if (_self.difficulty == null) {
    return null;
  }

  return $SongDifficultyCopyWith<$Res>(_self.difficulty!, (value) {
    return _then(_self.copyWith(difficulty: value));
  });
}
}


/// Adds pattern-matching-related methods to [Song].
extension SongPatterns on Song {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Song value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Song value)  $default,){
final _that = this;
switch (_that) {
case _Song():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Song value)?  $default,){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String artist,  String genre,  String language,  int durationSeconds, @ColorIntConverter()  int coverColor,  String? coverUrl,  bool isFeatured,  int? bpm, @SongDifficultyConverter()  SongDifficulty? difficulty,  String? midiRefPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.title,_that.artist,_that.genre,_that.language,_that.durationSeconds,_that.coverColor,_that.coverUrl,_that.isFeatured,_that.bpm,_that.difficulty,_that.midiRefPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String artist,  String genre,  String language,  int durationSeconds, @ColorIntConverter()  int coverColor,  String? coverUrl,  bool isFeatured,  int? bpm, @SongDifficultyConverter()  SongDifficulty? difficulty,  String? midiRefPath)  $default,) {final _that = this;
switch (_that) {
case _Song():
return $default(_that.id,_that.title,_that.artist,_that.genre,_that.language,_that.durationSeconds,_that.coverColor,_that.coverUrl,_that.isFeatured,_that.bpm,_that.difficulty,_that.midiRefPath);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String artist,  String genre,  String language,  int durationSeconds, @ColorIntConverter()  int coverColor,  String? coverUrl,  bool isFeatured,  int? bpm, @SongDifficultyConverter()  SongDifficulty? difficulty,  String? midiRefPath)?  $default,) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.title,_that.artist,_that.genre,_that.language,_that.durationSeconds,_that.coverColor,_that.coverUrl,_that.isFeatured,_that.bpm,_that.difficulty,_that.midiRefPath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Song implements Song {
  const _Song({required this.id, required this.title, required this.artist, required this.genre, required this.language, required this.durationSeconds, @ColorIntConverter() required this.coverColor, this.coverUrl, required this.isFeatured, this.bpm, @SongDifficultyConverter() this.difficulty, this.midiRefPath});
  factory _Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);

@override final  String id;
@override final  String title;
@override final  String artist;
@override final  String genre;
@override final  String language;
@override final  int durationSeconds;
@override@ColorIntConverter() final  int coverColor;
@override final  String? coverUrl;
@override final  bool isFeatured;
@override final  int? bpm;
@override@SongDifficultyConverter() final  SongDifficulty? difficulty;
@override final  String? midiRefPath;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongCopyWith<_Song> get copyWith => __$SongCopyWithImpl<_Song>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SongToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Song&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.artist, artist) || other.artist == artist)&&(identical(other.genre, genre) || other.genre == genre)&&(identical(other.language, language) || other.language == language)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.coverColor, coverColor) || other.coverColor == coverColor)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&(identical(other.bpm, bpm) || other.bpm == bpm)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.midiRefPath, midiRefPath) || other.midiRefPath == midiRefPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,artist,genre,language,durationSeconds,coverColor,coverUrl,isFeatured,bpm,difficulty,midiRefPath);
}

@override
String toString() {
    return 'Song(id: $id, title: $title, artist: $artist, genre: $genre, language: $language, durationSeconds: $durationSeconds, coverColor: $coverColor, coverUrl: $coverUrl, isFeatured: $isFeatured, bpm: $bpm, difficulty: $difficulty, midiRefPath: $midiRefPath)';
}


}

/// @nodoc
abstract mixin class _$SongCopyWith<$Res> implements $SongCopyWith<$Res> {
  factory _$SongCopyWith(_Song value, $Res Function(_Song) _then) = __$SongCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String artist, String genre, String language, int durationSeconds,@ColorIntConverter() int coverColor, String? coverUrl, bool isFeatured, int? bpm,@SongDifficultyConverter() SongDifficulty? difficulty, String? midiRefPath
});


@override $SongDifficultyCopyWith<$Res>? get difficulty;

}
/// @nodoc
class __$SongCopyWithImpl<$Res>
    implements _$SongCopyWith<$Res> {
  __$SongCopyWithImpl(this._self, this._then);

  final _Song _self;
  final $Res Function(_Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? artist = null,Object? genre = null,Object? language = null,Object? durationSeconds = null,Object? coverColor = null,Object? coverUrl = freezed,Object? isFeatured = null,Object? bpm = freezed,Object? difficulty = freezed,Object? midiRefPath = freezed,}) {
  return _then(_Song(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,artist: null == artist ? _self.artist : artist // ignore: cast_nullable_to_non_nullable
as String,genre: null == genre ? _self.genre : genre // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,coverColor: null == coverColor ? _self.coverColor : coverColor // ignore: cast_nullable_to_non_nullable
as int,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,bpm: freezed == bpm ? _self.bpm : bpm // ignore: cast_nullable_to_non_nullable
as int?,difficulty: freezed == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as SongDifficulty?,midiRefPath: freezed == midiRefPath ? _self.midiRefPath : midiRefPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SongDifficultyCopyWith<$Res>? get difficulty {
    if (_self.difficulty == null) {
    return null;
  }

  return $SongDifficultyCopyWith<$Res>(_self.difficulty!, (value) {
    return _then(_self.copyWith(difficulty: value));
  });
}
}

/// @nodoc
mixin _$SongDifficulty {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SongDifficulty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongDifficulty()';
}


}

/// @nodoc
class $SongDifficultyCopyWith<$Res>  {
$SongDifficultyCopyWith(SongDifficulty _, $Res Function(SongDifficulty) __);
}


/// Adds pattern-matching-related methods to [SongDifficulty].
extension SongDifficultyPatterns on SongDifficulty {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Easy value)?  easy,TResult Function( _Normal value)?  normal,TResult Function( _Hard value)?  hard,TResult Function( _Expert value)?  expert,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Easy() when easy != null:
return easy(_that);case _Normal() when normal != null:
return normal(_that);case _Hard() when hard != null:
return hard(_that);case _Expert() when expert != null:
return expert(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Easy value)  easy,required TResult Function( _Normal value)  normal,required TResult Function( _Hard value)  hard,required TResult Function( _Expert value)  expert,}){
final _that = this;
switch (_that) {
case _Easy():
return easy(_that);case _Normal():
return normal(_that);case _Hard():
return hard(_that);case _Expert():
return expert(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Easy value)?  easy,TResult? Function( _Normal value)?  normal,TResult? Function( _Hard value)?  hard,TResult? Function( _Expert value)?  expert,}){
final _that = this;
switch (_that) {
case _Easy() when easy != null:
return easy(_that);case _Normal() when normal != null:
return normal(_that);case _Hard() when hard != null:
return hard(_that);case _Expert() when expert != null:
return expert(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  easy,TResult Function()?  normal,TResult Function()?  hard,TResult Function()?  expert,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Easy() when easy != null:
return easy();case _Normal() when normal != null:
return normal();case _Hard() when hard != null:
return hard();case _Expert() when expert != null:
return expert();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  easy,required TResult Function()  normal,required TResult Function()  hard,required TResult Function()  expert,}) {final _that = this;
switch (_that) {
case _Easy():
return easy();case _Normal():
return normal();case _Hard():
return hard();case _Expert():
return expert();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  easy,TResult? Function()?  normal,TResult? Function()?  hard,TResult? Function()?  expert,}) {final _that = this;
switch (_that) {
case _Easy() when easy != null:
return easy();case _Normal() when normal != null:
return normal();case _Hard() when hard != null:
return hard();case _Expert() when expert != null:
return expert();case _:
  return null;

}
}

}

/// @nodoc


class _Easy implements SongDifficulty {
  const _Easy();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Easy);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongDifficulty.easy()';
}


}




/// @nodoc


class _Normal implements SongDifficulty {
  const _Normal();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Normal);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongDifficulty.normal()';
}


}




/// @nodoc


class _Hard implements SongDifficulty {
  const _Hard();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hard);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongDifficulty.hard()';
}


}




/// @nodoc


class _Expert implements SongDifficulty {
  const _Expert();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Expert);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongDifficulty.expert()';
}


}




// dart format on
