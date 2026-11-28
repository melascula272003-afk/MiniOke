// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchFormat {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchFormat);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchFormat()';
}


}

/// @nodoc
class $MatchFormatCopyWith<$Res>  {
$MatchFormatCopyWith(MatchFormat _, $Res Function(MatchFormat) __);
}


/// Adds pattern-matching-related methods to [MatchFormat].
extension MatchFormatPatterns on MatchFormat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Bo1 value)?  bo1,TResult Function( _Bo3 value)?  bo3,TResult Function( _Bo5 value)?  bo5,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bo1() when bo1 != null:
return bo1(_that);case _Bo3() when bo3 != null:
return bo3(_that);case _Bo5() when bo5 != null:
return bo5(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Bo1 value)  bo1,required TResult Function( _Bo3 value)  bo3,required TResult Function( _Bo5 value)  bo5,}){
final _that = this;
switch (_that) {
case _Bo1():
return bo1(_that);case _Bo3():
return bo3(_that);case _Bo5():
return bo5(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Bo1 value)?  bo1,TResult? Function( _Bo3 value)?  bo3,TResult? Function( _Bo5 value)?  bo5,}){
final _that = this;
switch (_that) {
case _Bo1() when bo1 != null:
return bo1(_that);case _Bo3() when bo3 != null:
return bo3(_that);case _Bo5() when bo5 != null:
return bo5(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  bo1,TResult Function()?  bo3,TResult Function()?  bo5,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bo1() when bo1 != null:
return bo1();case _Bo3() when bo3 != null:
return bo3();case _Bo5() when bo5 != null:
return bo5();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  bo1,required TResult Function()  bo3,required TResult Function()  bo5,}) {final _that = this;
switch (_that) {
case _Bo1():
return bo1();case _Bo3():
return bo3();case _Bo5():
return bo5();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  bo1,TResult? Function()?  bo3,TResult? Function()?  bo5,}) {final _that = this;
switch (_that) {
case _Bo1() when bo1 != null:
return bo1();case _Bo3() when bo3 != null:
return bo3();case _Bo5() when bo5 != null:
return bo5();case _:
  return null;

}
}

}

/// @nodoc


class _Bo1 implements MatchFormat {
  const _Bo1();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bo1);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchFormat.bo1()';
}


}




/// @nodoc


class _Bo3 implements MatchFormat {
  const _Bo3();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bo3);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchFormat.bo3()';
}


}




/// @nodoc


class _Bo5 implements MatchFormat {
  const _Bo5();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bo5);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchFormat.bo5()';
}


}





/// @nodoc
mixin _$Match {

 String get id; String get roomId; String get seasonId; String get playerA; String get playerB; String get songId;@MatchFormatConverter() MatchFormat get format; int get currentRound; String? get winnerId; int? get mmrDeltaA; int? get mmrDeltaB; String? get replayAUrl; String? get replayBUrl; DateTime? get startedAt; DateTime? get endedAt;
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCopyWith<Match> get copyWith => _$MatchCopyWithImpl<Match>(this as Match, _$identity);

  /// Serializes this Match to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Match;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Match&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.seasonId, _this.seasonId) || other.seasonId == _this.seasonId)&&(identical(other.playerA, _this.playerA) || other.playerA == _this.playerA)&&(identical(other.playerB, _this.playerB) || other.playerB == _this.playerB)&&(identical(other.songId, _this.songId) || other.songId == _this.songId)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.currentRound, _this.currentRound) || other.currentRound == _this.currentRound)&&(identical(other.winnerId, _this.winnerId) || other.winnerId == _this.winnerId)&&(identical(other.mmrDeltaA, _this.mmrDeltaA) || other.mmrDeltaA == _this.mmrDeltaA)&&(identical(other.mmrDeltaB, _this.mmrDeltaB) || other.mmrDeltaB == _this.mmrDeltaB)&&(identical(other.replayAUrl, _this.replayAUrl) || other.replayAUrl == _this.replayAUrl)&&(identical(other.replayBUrl, _this.replayBUrl) || other.replayBUrl == _this.replayBUrl)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Match;
  return Object.hash(runtimeType,_this.id,_this.roomId,_this.seasonId,_this.playerA,_this.playerB,_this.songId,_this.format,_this.currentRound,_this.winnerId,_this.mmrDeltaA,_this.mmrDeltaB,_this.replayAUrl,_this.replayBUrl,_this.startedAt,_this.endedAt);
}

@override
String toString() {
  final _this = this as Match;
  return 'Match(id: ${_this.id}, roomId: ${_this.roomId}, seasonId: ${_this.seasonId}, playerA: ${_this.playerA}, playerB: ${_this.playerB}, songId: ${_this.songId}, format: ${_this.format}, currentRound: ${_this.currentRound}, winnerId: ${_this.winnerId}, mmrDeltaA: ${_this.mmrDeltaA}, mmrDeltaB: ${_this.mmrDeltaB}, replayAUrl: ${_this.replayAUrl}, replayBUrl: ${_this.replayBUrl}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt})';
}


}

/// @nodoc
abstract mixin class $MatchCopyWith<$Res>  {
  factory $MatchCopyWith(Match value, $Res Function(Match) _then) = _$MatchCopyWithImpl;
@useResult
$Res call({
 String id, String roomId, String seasonId, String playerA, String playerB, String songId,@MatchFormatConverter() MatchFormat format, int currentRound, String? winnerId, int? mmrDeltaA, int? mmrDeltaB, String? replayAUrl, String? replayBUrl, DateTime? startedAt, DateTime? endedAt
});


$MatchFormatCopyWith<$Res> get format;

}
/// @nodoc
class _$MatchCopyWithImpl<$Res>
    implements $MatchCopyWith<$Res> {
  _$MatchCopyWithImpl(this._self, this._then);

  final Match _self;
  final $Res Function(Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? roomId = null,Object? seasonId = null,Object? playerA = null,Object? playerB = null,Object? songId = null,Object? format = null,Object? currentRound = null,Object? winnerId = freezed,Object? mmrDeltaA = freezed,Object? mmrDeltaB = freezed,Object? replayAUrl = freezed,Object? replayBUrl = freezed,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(Match(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,seasonId: null == seasonId ? _self.seasonId : seasonId // ignore: cast_nullable_to_non_nullable
as String,playerA: null == playerA ? _self.playerA : playerA // ignore: cast_nullable_to_non_nullable
as String,playerB: null == playerB ? _self.playerB : playerB // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as MatchFormat,currentRound: null == currentRound ? _self.currentRound : currentRound // ignore: cast_nullable_to_non_nullable
as int,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,mmrDeltaA: freezed == mmrDeltaA ? _self.mmrDeltaA : mmrDeltaA // ignore: cast_nullable_to_non_nullable
as int?,mmrDeltaB: freezed == mmrDeltaB ? _self.mmrDeltaB : mmrDeltaB // ignore: cast_nullable_to_non_nullable
as int?,replayAUrl: freezed == replayAUrl ? _self.replayAUrl : replayAUrl // ignore: cast_nullable_to_non_nullable
as String?,replayBUrl: freezed == replayBUrl ? _self.replayBUrl : replayBUrl // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchFormatCopyWith<$Res> get format {
  
  return $MatchFormatCopyWith<$Res>(_self.format, (value) {
    return _then(_self.copyWith(format: value));
  });
}
}


/// Adds pattern-matching-related methods to [Match].
extension MatchPatterns on Match {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Match value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Match value)  $default,){
final _that = this;
switch (_that) {
case _Match():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Match value)?  $default,){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String roomId,  String seasonId,  String playerA,  String playerB,  String songId, @MatchFormatConverter()  MatchFormat format,  int currentRound,  String? winnerId,  int? mmrDeltaA,  int? mmrDeltaB,  String? replayAUrl,  String? replayBUrl,  DateTime? startedAt,  DateTime? endedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.roomId,_that.seasonId,_that.playerA,_that.playerB,_that.songId,_that.format,_that.currentRound,_that.winnerId,_that.mmrDeltaA,_that.mmrDeltaB,_that.replayAUrl,_that.replayBUrl,_that.startedAt,_that.endedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String roomId,  String seasonId,  String playerA,  String playerB,  String songId, @MatchFormatConverter()  MatchFormat format,  int currentRound,  String? winnerId,  int? mmrDeltaA,  int? mmrDeltaB,  String? replayAUrl,  String? replayBUrl,  DateTime? startedAt,  DateTime? endedAt)  $default,) {final _that = this;
switch (_that) {
case _Match():
return $default(_that.id,_that.roomId,_that.seasonId,_that.playerA,_that.playerB,_that.songId,_that.format,_that.currentRound,_that.winnerId,_that.mmrDeltaA,_that.mmrDeltaB,_that.replayAUrl,_that.replayBUrl,_that.startedAt,_that.endedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String roomId,  String seasonId,  String playerA,  String playerB,  String songId, @MatchFormatConverter()  MatchFormat format,  int currentRound,  String? winnerId,  int? mmrDeltaA,  int? mmrDeltaB,  String? replayAUrl,  String? replayBUrl,  DateTime? startedAt,  DateTime? endedAt)?  $default,) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.roomId,_that.seasonId,_that.playerA,_that.playerB,_that.songId,_that.format,_that.currentRound,_that.winnerId,_that.mmrDeltaA,_that.mmrDeltaB,_that.replayAUrl,_that.replayBUrl,_that.startedAt,_that.endedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Match implements Match {
  const _Match({required this.id, required this.roomId, required this.seasonId, required this.playerA, required this.playerB, required this.songId, @MatchFormatConverter() required this.format, this.currentRound = 1, this.winnerId, this.mmrDeltaA, this.mmrDeltaB, this.replayAUrl, this.replayBUrl, this.startedAt, this.endedAt});
  factory _Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);

@override final  String id;
@override final  String roomId;
@override final  String seasonId;
@override final  String playerA;
@override final  String playerB;
@override final  String songId;
@override@MatchFormatConverter() final  MatchFormat format;
@override@JsonKey() final  int currentRound;
@override final  String? winnerId;
@override final  int? mmrDeltaA;
@override final  int? mmrDeltaB;
@override final  String? replayAUrl;
@override final  String? replayBUrl;
@override final  DateTime? startedAt;
@override final  DateTime? endedAt;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchCopyWith<_Match> get copyWith => __$MatchCopyWithImpl<_Match>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Match&&(identical(other.id, id) || other.id == id)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.seasonId, seasonId) || other.seasonId == seasonId)&&(identical(other.playerA, playerA) || other.playerA == playerA)&&(identical(other.playerB, playerB) || other.playerB == playerB)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.format, format) || other.format == format)&&(identical(other.currentRound, currentRound) || other.currentRound == currentRound)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.mmrDeltaA, mmrDeltaA) || other.mmrDeltaA == mmrDeltaA)&&(identical(other.mmrDeltaB, mmrDeltaB) || other.mmrDeltaB == mmrDeltaB)&&(identical(other.replayAUrl, replayAUrl) || other.replayAUrl == replayAUrl)&&(identical(other.replayBUrl, replayBUrl) || other.replayBUrl == replayBUrl)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,roomId,seasonId,playerA,playerB,songId,format,currentRound,winnerId,mmrDeltaA,mmrDeltaB,replayAUrl,replayBUrl,startedAt,endedAt);
}

@override
String toString() {
    return 'Match(id: $id, roomId: $roomId, seasonId: $seasonId, playerA: $playerA, playerB: $playerB, songId: $songId, format: $format, currentRound: $currentRound, winnerId: $winnerId, mmrDeltaA: $mmrDeltaA, mmrDeltaB: $mmrDeltaB, replayAUrl: $replayAUrl, replayBUrl: $replayBUrl, startedAt: $startedAt, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class _$MatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory _$MatchCopyWith(_Match value, $Res Function(_Match) _then) = __$MatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String roomId, String seasonId, String playerA, String playerB, String songId,@MatchFormatConverter() MatchFormat format, int currentRound, String? winnerId, int? mmrDeltaA, int? mmrDeltaB, String? replayAUrl, String? replayBUrl, DateTime? startedAt, DateTime? endedAt
});


@override $MatchFormatCopyWith<$Res> get format;

}
/// @nodoc
class __$MatchCopyWithImpl<$Res>
    implements _$MatchCopyWith<$Res> {
  __$MatchCopyWithImpl(this._self, this._then);

  final _Match _self;
  final $Res Function(_Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? roomId = null,Object? seasonId = null,Object? playerA = null,Object? playerB = null,Object? songId = null,Object? format = null,Object? currentRound = null,Object? winnerId = freezed,Object? mmrDeltaA = freezed,Object? mmrDeltaB = freezed,Object? replayAUrl = freezed,Object? replayBUrl = freezed,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(_Match(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,seasonId: null == seasonId ? _self.seasonId : seasonId // ignore: cast_nullable_to_non_nullable
as String,playerA: null == playerA ? _self.playerA : playerA // ignore: cast_nullable_to_non_nullable
as String,playerB: null == playerB ? _self.playerB : playerB // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as MatchFormat,currentRound: null == currentRound ? _self.currentRound : currentRound // ignore: cast_nullable_to_non_nullable
as int,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,mmrDeltaA: freezed == mmrDeltaA ? _self.mmrDeltaA : mmrDeltaA // ignore: cast_nullable_to_non_nullable
as int?,mmrDeltaB: freezed == mmrDeltaB ? _self.mmrDeltaB : mmrDeltaB // ignore: cast_nullable_to_non_nullable
as int?,replayAUrl: freezed == replayAUrl ? _self.replayAUrl : replayAUrl // ignore: cast_nullable_to_non_nullable
as String?,replayBUrl: freezed == replayBUrl ? _self.replayBUrl : replayBUrl // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchFormatCopyWith<$Res> get format {
  
  return $MatchFormatCopyWith<$Res>(_self.format, (value) {
    return _then(_self.copyWith(format: value));
  });
}
}


/// @nodoc
mixin _$Score {

 String get id; String get matchId; int get round; String get userId; double get pitchAccuracy; double get timingAccuracy; double get stabilityBonus; double get vibratoBonus; int get totalScore; Map<String, dynamic>? get pitchData; Map<String, dynamic>? get timingData; DateTime get createdAt;
/// Create a copy of Score
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreCopyWith<Score> get copyWith => _$ScoreCopyWithImpl<Score>(this as Score, _$identity);

  /// Serializes this Score to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Score;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Score&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.matchId, _this.matchId) || other.matchId == _this.matchId)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.pitchAccuracy, _this.pitchAccuracy) || other.pitchAccuracy == _this.pitchAccuracy)&&(identical(other.timingAccuracy, _this.timingAccuracy) || other.timingAccuracy == _this.timingAccuracy)&&(identical(other.stabilityBonus, _this.stabilityBonus) || other.stabilityBonus == _this.stabilityBonus)&&(identical(other.vibratoBonus, _this.vibratoBonus) || other.vibratoBonus == _this.vibratoBonus)&&(identical(other.totalScore, _this.totalScore) || other.totalScore == _this.totalScore)&&const DeepCollectionEquality().equals(other.pitchData, _this.pitchData)&&const DeepCollectionEquality().equals(other.timingData, _this.timingData)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Score;
  return Object.hash(runtimeType,_this.id,_this.matchId,_this.round,_this.userId,_this.pitchAccuracy,_this.timingAccuracy,_this.stabilityBonus,_this.vibratoBonus,_this.totalScore,const DeepCollectionEquality().hash(_this.pitchData),const DeepCollectionEquality().hash(_this.timingData),_this.createdAt);
}

@override
String toString() {
  final _this = this as Score;
  return 'Score(id: ${_this.id}, matchId: ${_this.matchId}, round: ${_this.round}, userId: ${_this.userId}, pitchAccuracy: ${_this.pitchAccuracy}, timingAccuracy: ${_this.timingAccuracy}, stabilityBonus: ${_this.stabilityBonus}, vibratoBonus: ${_this.vibratoBonus}, totalScore: ${_this.totalScore}, pitchData: ${_this.pitchData}, timingData: ${_this.timingData}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ScoreCopyWith<$Res>  {
  factory $ScoreCopyWith(Score value, $Res Function(Score) _then) = _$ScoreCopyWithImpl;
@useResult
$Res call({
 String id, String matchId, int round, String userId, double pitchAccuracy, double timingAccuracy, double stabilityBonus, double vibratoBonus, int totalScore, Map<String, dynamic>? pitchData, Map<String, dynamic>? timingData, DateTime createdAt
});




}
/// @nodoc
class _$ScoreCopyWithImpl<$Res>
    implements $ScoreCopyWith<$Res> {
  _$ScoreCopyWithImpl(this._self, this._then);

  final Score _self;
  final $Res Function(Score) _then;

/// Create a copy of Score
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? matchId = null,Object? round = null,Object? userId = null,Object? pitchAccuracy = null,Object? timingAccuracy = null,Object? stabilityBonus = null,Object? vibratoBonus = null,Object? totalScore = null,Object? pitchData = freezed,Object? timingData = freezed,Object? createdAt = null,}) {
  return _then(Score(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,pitchAccuracy: null == pitchAccuracy ? _self.pitchAccuracy : pitchAccuracy // ignore: cast_nullable_to_non_nullable
as double,timingAccuracy: null == timingAccuracy ? _self.timingAccuracy : timingAccuracy // ignore: cast_nullable_to_non_nullable
as double,stabilityBonus: null == stabilityBonus ? _self.stabilityBonus : stabilityBonus // ignore: cast_nullable_to_non_nullable
as double,vibratoBonus: null == vibratoBonus ? _self.vibratoBonus : vibratoBonus // ignore: cast_nullable_to_non_nullable
as double,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,pitchData: freezed == pitchData ? _self.pitchData : pitchData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,timingData: freezed == timingData ? _self.timingData : timingData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Score].
extension ScorePatterns on Score {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Score value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Score() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Score value)  $default,){
final _that = this;
switch (_that) {
case _Score():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Score value)?  $default,){
final _that = this;
switch (_that) {
case _Score() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String matchId,  int round,  String userId,  double pitchAccuracy,  double timingAccuracy,  double stabilityBonus,  double vibratoBonus,  int totalScore,  Map<String, dynamic>? pitchData,  Map<String, dynamic>? timingData,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Score() when $default != null:
return $default(_that.id,_that.matchId,_that.round,_that.userId,_that.pitchAccuracy,_that.timingAccuracy,_that.stabilityBonus,_that.vibratoBonus,_that.totalScore,_that.pitchData,_that.timingData,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String matchId,  int round,  String userId,  double pitchAccuracy,  double timingAccuracy,  double stabilityBonus,  double vibratoBonus,  int totalScore,  Map<String, dynamic>? pitchData,  Map<String, dynamic>? timingData,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Score():
return $default(_that.id,_that.matchId,_that.round,_that.userId,_that.pitchAccuracy,_that.timingAccuracy,_that.stabilityBonus,_that.vibratoBonus,_that.totalScore,_that.pitchData,_that.timingData,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String matchId,  int round,  String userId,  double pitchAccuracy,  double timingAccuracy,  double stabilityBonus,  double vibratoBonus,  int totalScore,  Map<String, dynamic>? pitchData,  Map<String, dynamic>? timingData,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Score() when $default != null:
return $default(_that.id,_that.matchId,_that.round,_that.userId,_that.pitchAccuracy,_that.timingAccuracy,_that.stabilityBonus,_that.vibratoBonus,_that.totalScore,_that.pitchData,_that.timingData,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Score implements Score {
  const _Score({required this.id, required this.matchId, required this.round, required this.userId, required this.pitchAccuracy, required this.timingAccuracy, this.stabilityBonus = 0, this.vibratoBonus = 0, required this.totalScore,  Map<String, dynamic>? pitchData,  Map<String, dynamic>? timingData, required this.createdAt}): _pitchData = pitchData,_timingData = timingData;
  factory _Score.fromJson(Map<String, dynamic> json) => _$ScoreFromJson(json);

@override final  String id;
@override final  String matchId;
@override final  int round;
@override final  String userId;
@override final  double pitchAccuracy;
@override final  double timingAccuracy;
@override@JsonKey() final  double stabilityBonus;
@override@JsonKey() final  double vibratoBonus;
@override final  int totalScore;
 final  Map<String, dynamic>? _pitchData;
@override Map<String, dynamic>? get pitchData {
  final value = _pitchData;
  if (value == null) return null;
  if (_pitchData is EqualUnmodifiableMapView) return _pitchData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _timingData;
@override Map<String, dynamic>? get timingData {
  final value = _timingData;
  if (value == null) return null;
  if (_timingData is EqualUnmodifiableMapView) return _timingData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  DateTime createdAt;

/// Create a copy of Score
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreCopyWith<_Score> get copyWith => __$ScoreCopyWithImpl<_Score>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScoreToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Score&&(identical(other.id, id) || other.id == id)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.round, round) || other.round == round)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.pitchAccuracy, pitchAccuracy) || other.pitchAccuracy == pitchAccuracy)&&(identical(other.timingAccuracy, timingAccuracy) || other.timingAccuracy == timingAccuracy)&&(identical(other.stabilityBonus, stabilityBonus) || other.stabilityBonus == stabilityBonus)&&(identical(other.vibratoBonus, vibratoBonus) || other.vibratoBonus == vibratoBonus)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&const DeepCollectionEquality().equals(other.pitchData, _pitchData)&&const DeepCollectionEquality().equals(other.timingData, _timingData)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,matchId,round,userId,pitchAccuracy,timingAccuracy,stabilityBonus,vibratoBonus,totalScore,const DeepCollectionEquality().hash(_pitchData),const DeepCollectionEquality().hash(_timingData),createdAt);
}

@override
String toString() {
    return 'Score(id: $id, matchId: $matchId, round: $round, userId: $userId, pitchAccuracy: $pitchAccuracy, timingAccuracy: $timingAccuracy, stabilityBonus: $stabilityBonus, vibratoBonus: $vibratoBonus, totalScore: $totalScore, pitchData: $pitchData, timingData: $timingData, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ScoreCopyWith<$Res> implements $ScoreCopyWith<$Res> {
  factory _$ScoreCopyWith(_Score value, $Res Function(_Score) _then) = __$ScoreCopyWithImpl;
@override @useResult
$Res call({
 String id, String matchId, int round, String userId, double pitchAccuracy, double timingAccuracy, double stabilityBonus, double vibratoBonus, int totalScore, Map<String, dynamic>? pitchData, Map<String, dynamic>? timingData, DateTime createdAt
});




}
/// @nodoc
class __$ScoreCopyWithImpl<$Res>
    implements _$ScoreCopyWith<$Res> {
  __$ScoreCopyWithImpl(this._self, this._then);

  final _Score _self;
  final $Res Function(_Score) _then;

/// Create a copy of Score
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? matchId = null,Object? round = null,Object? userId = null,Object? pitchAccuracy = null,Object? timingAccuracy = null,Object? stabilityBonus = null,Object? vibratoBonus = null,Object? totalScore = null,Object? pitchData = freezed,Object? timingData = freezed,Object? createdAt = null,}) {
  return _then(_Score(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,pitchAccuracy: null == pitchAccuracy ? _self.pitchAccuracy : pitchAccuracy // ignore: cast_nullable_to_non_nullable
as double,timingAccuracy: null == timingAccuracy ? _self.timingAccuracy : timingAccuracy // ignore: cast_nullable_to_non_nullable
as double,stabilityBonus: null == stabilityBonus ? _self.stabilityBonus : stabilityBonus // ignore: cast_nullable_to_non_nullable
as double,vibratoBonus: null == vibratoBonus ? _self.vibratoBonus : vibratoBonus // ignore: cast_nullable_to_non_nullable
as double,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,pitchData: freezed == pitchData ? _self._pitchData : pitchData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,timingData: freezed == timingData ? _self._timingData : timingData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$CasualScore {

 String get id; String get roomId; String get userId; String get songId; double? get pitchAccuracy; double? get timingAccuracy; int? get totalScore; Map<String, dynamic>? get pitchData; DateTime get createdAt;
/// Create a copy of CasualScore
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CasualScoreCopyWith<CasualScore> get copyWith => _$CasualScoreCopyWithImpl<CasualScore>(this as CasualScore, _$identity);

  /// Serializes this CasualScore to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CasualScore;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CasualScore&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.songId, _this.songId) || other.songId == _this.songId)&&(identical(other.pitchAccuracy, _this.pitchAccuracy) || other.pitchAccuracy == _this.pitchAccuracy)&&(identical(other.timingAccuracy, _this.timingAccuracy) || other.timingAccuracy == _this.timingAccuracy)&&(identical(other.totalScore, _this.totalScore) || other.totalScore == _this.totalScore)&&const DeepCollectionEquality().equals(other.pitchData, _this.pitchData)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CasualScore;
  return Object.hash(runtimeType,_this.id,_this.roomId,_this.userId,_this.songId,_this.pitchAccuracy,_this.timingAccuracy,_this.totalScore,const DeepCollectionEquality().hash(_this.pitchData),_this.createdAt);
}

@override
String toString() {
  final _this = this as CasualScore;
  return 'CasualScore(id: ${_this.id}, roomId: ${_this.roomId}, userId: ${_this.userId}, songId: ${_this.songId}, pitchAccuracy: ${_this.pitchAccuracy}, timingAccuracy: ${_this.timingAccuracy}, totalScore: ${_this.totalScore}, pitchData: ${_this.pitchData}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CasualScoreCopyWith<$Res>  {
  factory $CasualScoreCopyWith(CasualScore value, $Res Function(CasualScore) _then) = _$CasualScoreCopyWithImpl;
@useResult
$Res call({
 String id, String roomId, String userId, String songId, double? pitchAccuracy, double? timingAccuracy, int? totalScore, Map<String, dynamic>? pitchData, DateTime createdAt
});




}
/// @nodoc
class _$CasualScoreCopyWithImpl<$Res>
    implements $CasualScoreCopyWith<$Res> {
  _$CasualScoreCopyWithImpl(this._self, this._then);

  final CasualScore _self;
  final $Res Function(CasualScore) _then;

/// Create a copy of CasualScore
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? roomId = null,Object? userId = null,Object? songId = null,Object? pitchAccuracy = freezed,Object? timingAccuracy = freezed,Object? totalScore = freezed,Object? pitchData = freezed,Object? createdAt = null,}) {
  return _then(CasualScore(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,pitchAccuracy: freezed == pitchAccuracy ? _self.pitchAccuracy : pitchAccuracy // ignore: cast_nullable_to_non_nullable
as double?,timingAccuracy: freezed == timingAccuracy ? _self.timingAccuracy : timingAccuracy // ignore: cast_nullable_to_non_nullable
as double?,totalScore: freezed == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int?,pitchData: freezed == pitchData ? _self.pitchData : pitchData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CasualScore].
extension CasualScorePatterns on CasualScore {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CasualScore value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CasualScore() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CasualScore value)  $default,){
final _that = this;
switch (_that) {
case _CasualScore():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CasualScore value)?  $default,){
final _that = this;
switch (_that) {
case _CasualScore() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String roomId,  String userId,  String songId,  double? pitchAccuracy,  double? timingAccuracy,  int? totalScore,  Map<String, dynamic>? pitchData,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CasualScore() when $default != null:
return $default(_that.id,_that.roomId,_that.userId,_that.songId,_that.pitchAccuracy,_that.timingAccuracy,_that.totalScore,_that.pitchData,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String roomId,  String userId,  String songId,  double? pitchAccuracy,  double? timingAccuracy,  int? totalScore,  Map<String, dynamic>? pitchData,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CasualScore():
return $default(_that.id,_that.roomId,_that.userId,_that.songId,_that.pitchAccuracy,_that.timingAccuracy,_that.totalScore,_that.pitchData,_that.createdAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String roomId,  String userId,  String songId,  double? pitchAccuracy,  double? timingAccuracy,  int? totalScore,  Map<String, dynamic>? pitchData,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CasualScore() when $default != null:
return $default(_that.id,_that.roomId,_that.userId,_that.songId,_that.pitchAccuracy,_that.timingAccuracy,_that.totalScore,_that.pitchData,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CasualScore implements CasualScore {
  const _CasualScore({required this.id, required this.roomId, required this.userId, required this.songId, this.pitchAccuracy, this.timingAccuracy, this.totalScore,  Map<String, dynamic>? pitchData, required this.createdAt}): _pitchData = pitchData;
  factory _CasualScore.fromJson(Map<String, dynamic> json) => _$CasualScoreFromJson(json);

@override final  String id;
@override final  String roomId;
@override final  String userId;
@override final  String songId;
@override final  double? pitchAccuracy;
@override final  double? timingAccuracy;
@override final  int? totalScore;
 final  Map<String, dynamic>? _pitchData;
@override Map<String, dynamic>? get pitchData {
  final value = _pitchData;
  if (value == null) return null;
  if (_pitchData is EqualUnmodifiableMapView) return _pitchData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  DateTime createdAt;

/// Create a copy of CasualScore
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CasualScoreCopyWith<_CasualScore> get copyWith => __$CasualScoreCopyWithImpl<_CasualScore>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CasualScoreToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CasualScore&&(identical(other.id, id) || other.id == id)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.pitchAccuracy, pitchAccuracy) || other.pitchAccuracy == pitchAccuracy)&&(identical(other.timingAccuracy, timingAccuracy) || other.timingAccuracy == timingAccuracy)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&const DeepCollectionEquality().equals(other.pitchData, _pitchData)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,roomId,userId,songId,pitchAccuracy,timingAccuracy,totalScore,const DeepCollectionEquality().hash(_pitchData),createdAt);
}

@override
String toString() {
    return 'CasualScore(id: $id, roomId: $roomId, userId: $userId, songId: $songId, pitchAccuracy: $pitchAccuracy, timingAccuracy: $timingAccuracy, totalScore: $totalScore, pitchData: $pitchData, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CasualScoreCopyWith<$Res> implements $CasualScoreCopyWith<$Res> {
  factory _$CasualScoreCopyWith(_CasualScore value, $Res Function(_CasualScore) _then) = __$CasualScoreCopyWithImpl;
@override @useResult
$Res call({
 String id, String roomId, String userId, String songId, double? pitchAccuracy, double? timingAccuracy, int? totalScore, Map<String, dynamic>? pitchData, DateTime createdAt
});




}
/// @nodoc
class __$CasualScoreCopyWithImpl<$Res>
    implements _$CasualScoreCopyWith<$Res> {
  __$CasualScoreCopyWithImpl(this._self, this._then);

  final _CasualScore _self;
  final $Res Function(_CasualScore) _then;

/// Create a copy of CasualScore
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? roomId = null,Object? userId = null,Object? songId = null,Object? pitchAccuracy = freezed,Object? timingAccuracy = freezed,Object? totalScore = freezed,Object? pitchData = freezed,Object? createdAt = null,}) {
  return _then(_CasualScore(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,pitchAccuracy: freezed == pitchAccuracy ? _self.pitchAccuracy : pitchAccuracy // ignore: cast_nullable_to_non_nullable
as double?,timingAccuracy: freezed == timingAccuracy ? _self.timingAccuracy : timingAccuracy // ignore: cast_nullable_to_non_nullable
as double?,totalScore: freezed == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int?,pitchData: freezed == pitchData ? _self._pitchData : pitchData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$MatchResult {

 Match get match; List<Score> get scores; String get winnerId; Map<String, int> get mmrChanges; Map<String, RankTier> get newTiers; Map<String, int> get newDivisions;
/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchResultCopyWith<MatchResult> get copyWith => _$MatchResultCopyWithImpl<MatchResult>(this as MatchResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchResult&&(identical(other.match, _this.match) || other.match == _this.match)&&const DeepCollectionEquality().equals(other.scores, _this.scores)&&(identical(other.winnerId, _this.winnerId) || other.winnerId == _this.winnerId)&&const DeepCollectionEquality().equals(other.mmrChanges, _this.mmrChanges)&&const DeepCollectionEquality().equals(other.newTiers, _this.newTiers)&&const DeepCollectionEquality().equals(other.newDivisions, _this.newDivisions));
}


@override
int get hashCode {
  final _this = this as MatchResult;
  return Object.hash(runtimeType,_this.match,const DeepCollectionEquality().hash(_this.scores),_this.winnerId,const DeepCollectionEquality().hash(_this.mmrChanges),const DeepCollectionEquality().hash(_this.newTiers),const DeepCollectionEquality().hash(_this.newDivisions));
}

@override
String toString() {
  final _this = this as MatchResult;
  return 'MatchResult(match: ${_this.match}, scores: ${_this.scores}, winnerId: ${_this.winnerId}, mmrChanges: ${_this.mmrChanges}, newTiers: ${_this.newTiers}, newDivisions: ${_this.newDivisions})';
}


}

/// @nodoc
abstract mixin class $MatchResultCopyWith<$Res>  {
  factory $MatchResultCopyWith(MatchResult value, $Res Function(MatchResult) _then) = _$MatchResultCopyWithImpl;
@useResult
$Res call({
 Match match, List<Score> scores, String winnerId, Map<String, int> mmrChanges, Map<String, RankTier> newTiers, Map<String, int> newDivisions
});


$MatchCopyWith<$Res> get match;

}
/// @nodoc
class _$MatchResultCopyWithImpl<$Res>
    implements $MatchResultCopyWith<$Res> {
  _$MatchResultCopyWithImpl(this._self, this._then);

  final MatchResult _self;
  final $Res Function(MatchResult) _then;

/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? match = null,Object? scores = null,Object? winnerId = null,Object? mmrChanges = null,Object? newTiers = null,Object? newDivisions = null,}) {
  return _then(MatchResult(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as Match,scores: null == scores ? _self.scores : scores // ignore: cast_nullable_to_non_nullable
as List<Score>,winnerId: null == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String,mmrChanges: null == mmrChanges ? _self.mmrChanges : mmrChanges // ignore: cast_nullable_to_non_nullable
as Map<String, int>,newTiers: null == newTiers ? _self.newTiers : newTiers // ignore: cast_nullable_to_non_nullable
as Map<String, RankTier>,newDivisions: null == newDivisions ? _self.newDivisions : newDivisions // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}
/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchCopyWith<$Res> get match {
  
  return $MatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}


/// Adds pattern-matching-related methods to [MatchResult].
extension MatchResultPatterns on MatchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchResult value)  $default,){
final _that = this;
switch (_that) {
case _MatchResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchResult value)?  $default,){
final _that = this;
switch (_that) {
case _MatchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Match match,  List<Score> scores,  String winnerId,  Map<String, int> mmrChanges,  Map<String, RankTier> newTiers,  Map<String, int> newDivisions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchResult() when $default != null:
return $default(_that.match,_that.scores,_that.winnerId,_that.mmrChanges,_that.newTiers,_that.newDivisions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Match match,  List<Score> scores,  String winnerId,  Map<String, int> mmrChanges,  Map<String, RankTier> newTiers,  Map<String, int> newDivisions)  $default,) {final _that = this;
switch (_that) {
case _MatchResult():
return $default(_that.match,_that.scores,_that.winnerId,_that.mmrChanges,_that.newTiers,_that.newDivisions);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Match match,  List<Score> scores,  String winnerId,  Map<String, int> mmrChanges,  Map<String, RankTier> newTiers,  Map<String, int> newDivisions)?  $default,) {final _that = this;
switch (_that) {
case _MatchResult() when $default != null:
return $default(_that.match,_that.scores,_that.winnerId,_that.mmrChanges,_that.newTiers,_that.newDivisions);case _:
  return null;

}
}

}

/// @nodoc


class _MatchResult implements MatchResult {
  const _MatchResult({required this.match, required  List<Score> scores, required this.winnerId, required  Map<String, int> mmrChanges, required  Map<String, RankTier> newTiers, required  Map<String, int> newDivisions}): _scores = scores,_mmrChanges = mmrChanges,_newTiers = newTiers,_newDivisions = newDivisions;
  

@override final  Match match;
 final  List<Score> _scores;
@override List<Score> get scores {
  if (_scores is EqualUnmodifiableListView) return _scores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scores);
}

@override final  String winnerId;
 final  Map<String, int> _mmrChanges;
@override Map<String, int> get mmrChanges {
  if (_mmrChanges is EqualUnmodifiableMapView) return _mmrChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_mmrChanges);
}

 final  Map<String, RankTier> _newTiers;
@override Map<String, RankTier> get newTiers {
  if (_newTiers is EqualUnmodifiableMapView) return _newTiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_newTiers);
}

 final  Map<String, int> _newDivisions;
@override Map<String, int> get newDivisions {
  if (_newDivisions is EqualUnmodifiableMapView) return _newDivisions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_newDivisions);
}


/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchResultCopyWith<_MatchResult> get copyWith => __$MatchResultCopyWithImpl<_MatchResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchResult&&(identical(other.match, match) || other.match == match)&&const DeepCollectionEquality().equals(other.scores, _scores)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&const DeepCollectionEquality().equals(other.mmrChanges, _mmrChanges)&&const DeepCollectionEquality().equals(other.newTiers, _newTiers)&&const DeepCollectionEquality().equals(other.newDivisions, _newDivisions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,match,const DeepCollectionEquality().hash(_scores),winnerId,const DeepCollectionEquality().hash(_mmrChanges),const DeepCollectionEquality().hash(_newTiers),const DeepCollectionEquality().hash(_newDivisions));
}

@override
String toString() {
    return 'MatchResult(match: $match, scores: $scores, winnerId: $winnerId, mmrChanges: $mmrChanges, newTiers: $newTiers, newDivisions: $newDivisions)';
}


}

/// @nodoc
abstract mixin class _$MatchResultCopyWith<$Res> implements $MatchResultCopyWith<$Res> {
  factory _$MatchResultCopyWith(_MatchResult value, $Res Function(_MatchResult) _then) = __$MatchResultCopyWithImpl;
@override @useResult
$Res call({
 Match match, List<Score> scores, String winnerId, Map<String, int> mmrChanges, Map<String, RankTier> newTiers, Map<String, int> newDivisions
});


@override $MatchCopyWith<$Res> get match;

}
/// @nodoc
class __$MatchResultCopyWithImpl<$Res>
    implements _$MatchResultCopyWith<$Res> {
  __$MatchResultCopyWithImpl(this._self, this._then);

  final _MatchResult _self;
  final $Res Function(_MatchResult) _then;

/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? match = null,Object? scores = null,Object? winnerId = null,Object? mmrChanges = null,Object? newTiers = null,Object? newDivisions = null,}) {
  return _then(_MatchResult(
match: null == match ? _self.match : match // ignore: cast_nullable_to_non_nullable
as Match,scores: null == scores ? _self._scores : scores // ignore: cast_nullable_to_non_nullable
as List<Score>,winnerId: null == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String,mmrChanges: null == mmrChanges ? _self._mmrChanges : mmrChanges // ignore: cast_nullable_to_non_nullable
as Map<String, int>,newTiers: null == newTiers ? _self._newTiers : newTiers // ignore: cast_nullable_to_non_nullable
as Map<String, RankTier>,newDivisions: null == newDivisions ? _self._newDivisions : newDivisions // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

/// Create a copy of MatchResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchCopyWith<$Res> get match {
  
  return $MatchCopyWith<$Res>(_self.match, (value) {
    return _then(_self.copyWith(match: value));
  });
}
}

// dart format on
