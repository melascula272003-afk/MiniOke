// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoomType {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomType);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomType()';
}


}

/// @nodoc
class $RoomTypeCopyWith<$Res>  {
$RoomTypeCopyWith(RoomType _, $Res Function(RoomType) __);
}


/// Adds pattern-matching-related methods to [RoomType].
extension RoomTypePatterns on RoomType {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Casual value)?  casual,TResult Function( _Competitive value)?  competitive,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Casual() when casual != null:
return casual(_that);case _Competitive() when competitive != null:
return competitive(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Casual value)  casual,required TResult Function( _Competitive value)  competitive,}){
final _that = this;
switch (_that) {
case _Casual():
return casual(_that);case _Competitive():
return competitive(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Casual value)?  casual,TResult? Function( _Competitive value)?  competitive,}){
final _that = this;
switch (_that) {
case _Casual() when casual != null:
return casual(_that);case _Competitive() when competitive != null:
return competitive(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  casual,TResult Function()?  competitive,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Casual() when casual != null:
return casual();case _Competitive() when competitive != null:
return competitive();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  casual,required TResult Function()  competitive,}) {final _that = this;
switch (_that) {
case _Casual():
return casual();case _Competitive():
return competitive();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  casual,TResult? Function()?  competitive,}) {final _that = this;
switch (_that) {
case _Casual() when casual != null:
return casual();case _Competitive() when competitive != null:
return competitive();case _:
  return null;

}
}

}

/// @nodoc


class _Casual implements RoomType {
  const _Casual();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Casual);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomType.casual()';
}


}




/// @nodoc


class _Competitive implements RoomType {
  const _Competitive();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Competitive);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomType.competitive()';
}


}




/// @nodoc
mixin _$RoomState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState()';
}


}

/// @nodoc
class $RoomStateCopyWith<$Res>  {
$RoomStateCopyWith(RoomState _, $Res Function(RoomState) __);
}


/// Adds pattern-matching-related methods to [RoomState].
extension RoomStatePatterns on RoomState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Waiting value)?  waiting,TResult Function( _Countdown value)?  countdown,TResult Function( _Singing value)?  singing,TResult Function( _Scoring value)?  scoring,TResult Function( _Ended value)?  ended,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Waiting() when waiting != null:
return waiting(_that);case _Countdown() when countdown != null:
return countdown(_that);case _Singing() when singing != null:
return singing(_that);case _Scoring() when scoring != null:
return scoring(_that);case _Ended() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Waiting value)  waiting,required TResult Function( _Countdown value)  countdown,required TResult Function( _Singing value)  singing,required TResult Function( _Scoring value)  scoring,required TResult Function( _Ended value)  ended,}){
final _that = this;
switch (_that) {
case _Waiting():
return waiting(_that);case _Countdown():
return countdown(_that);case _Singing():
return singing(_that);case _Scoring():
return scoring(_that);case _Ended():
return ended(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Waiting value)?  waiting,TResult? Function( _Countdown value)?  countdown,TResult? Function( _Singing value)?  singing,TResult? Function( _Scoring value)?  scoring,TResult? Function( _Ended value)?  ended,}){
final _that = this;
switch (_that) {
case _Waiting() when waiting != null:
return waiting(_that);case _Countdown() when countdown != null:
return countdown(_that);case _Singing() when singing != null:
return singing(_that);case _Scoring() when scoring != null:
return scoring(_that);case _Ended() when ended != null:
return ended(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  waiting,TResult Function()?  countdown,TResult Function()?  singing,TResult Function()?  scoring,TResult Function()?  ended,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Waiting() when waiting != null:
return waiting();case _Countdown() when countdown != null:
return countdown();case _Singing() when singing != null:
return singing();case _Scoring() when scoring != null:
return scoring();case _Ended() when ended != null:
return ended();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  waiting,required TResult Function()  countdown,required TResult Function()  singing,required TResult Function()  scoring,required TResult Function()  ended,}) {final _that = this;
switch (_that) {
case _Waiting():
return waiting();case _Countdown():
return countdown();case _Singing():
return singing();case _Scoring():
return scoring();case _Ended():
return ended();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  waiting,TResult? Function()?  countdown,TResult? Function()?  singing,TResult? Function()?  scoring,TResult? Function()?  ended,}) {final _that = this;
switch (_that) {
case _Waiting() when waiting != null:
return waiting();case _Countdown() when countdown != null:
return countdown();case _Singing() when singing != null:
return singing();case _Scoring() when scoring != null:
return scoring();case _Ended() when ended != null:
return ended();case _:
  return null;

}
}

}

/// @nodoc


class _Waiting implements RoomState {
  const _Waiting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Waiting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState.waiting()';
}


}




/// @nodoc


class _Countdown implements RoomState {
  const _Countdown();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Countdown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState.countdown()';
}


}




/// @nodoc


class _Singing implements RoomState {
  const _Singing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Singing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState.singing()';
}


}




/// @nodoc


class _Scoring implements RoomState {
  const _Scoring();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Scoring);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState.scoring()';
}


}




/// @nodoc


class _Ended implements RoomState {
  const _Ended();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ended);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RoomState.ended()';
}


}




/// @nodoc
mixin _$RoomSettings {

 int get bestOf; bool get allowSpectators; bool get practiceMode; Map<String, dynamic> get extra;
/// Create a copy of RoomSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomSettingsCopyWith<RoomSettings> get copyWith => _$RoomSettingsCopyWithImpl<RoomSettings>(this as RoomSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoomSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomSettings&&(identical(other.bestOf, _this.bestOf) || other.bestOf == _this.bestOf)&&(identical(other.allowSpectators, _this.allowSpectators) || other.allowSpectators == _this.allowSpectators)&&(identical(other.practiceMode, _this.practiceMode) || other.practiceMode == _this.practiceMode)&&const DeepCollectionEquality().equals(other.extra, _this.extra));
}


@override
int get hashCode {
  final _this = this as RoomSettings;
  return Object.hash(runtimeType,_this.bestOf,_this.allowSpectators,_this.practiceMode,const DeepCollectionEquality().hash(_this.extra));
}

@override
String toString() {
  final _this = this as RoomSettings;
  return 'RoomSettings(bestOf: ${_this.bestOf}, allowSpectators: ${_this.allowSpectators}, practiceMode: ${_this.practiceMode}, extra: ${_this.extra})';
}


}

/// @nodoc
abstract mixin class $RoomSettingsCopyWith<$Res>  {
  factory $RoomSettingsCopyWith(RoomSettings value, $Res Function(RoomSettings) _then) = _$RoomSettingsCopyWithImpl;
@useResult
$Res call({
 int bestOf, bool allowSpectators, bool practiceMode, Map<String, dynamic> extra
});




}
/// @nodoc
class _$RoomSettingsCopyWithImpl<$Res>
    implements $RoomSettingsCopyWith<$Res> {
  _$RoomSettingsCopyWithImpl(this._self, this._then);

  final RoomSettings _self;
  final $Res Function(RoomSettings) _then;

/// Create a copy of RoomSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bestOf = null,Object? allowSpectators = null,Object? practiceMode = null,Object? extra = null,}) {
  return _then(RoomSettings(
bestOf: null == bestOf ? _self.bestOf : bestOf // ignore: cast_nullable_to_non_nullable
as int,allowSpectators: null == allowSpectators ? _self.allowSpectators : allowSpectators // ignore: cast_nullable_to_non_nullable
as bool,practiceMode: null == practiceMode ? _self.practiceMode : practiceMode // ignore: cast_nullable_to_non_nullable
as bool,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomSettings].
extension RoomSettingsPatterns on RoomSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomSettings value)  $default,){
final _that = this;
switch (_that) {
case _RoomSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomSettings value)?  $default,){
final _that = this;
switch (_that) {
case _RoomSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bestOf,  bool allowSpectators,  bool practiceMode,  Map<String, dynamic> extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomSettings() when $default != null:
return $default(_that.bestOf,_that.allowSpectators,_that.practiceMode,_that.extra);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bestOf,  bool allowSpectators,  bool practiceMode,  Map<String, dynamic> extra)  $default,) {final _that = this;
switch (_that) {
case _RoomSettings():
return $default(_that.bestOf,_that.allowSpectators,_that.practiceMode,_that.extra);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bestOf,  bool allowSpectators,  bool practiceMode,  Map<String, dynamic> extra)?  $default,) {final _that = this;
switch (_that) {
case _RoomSettings() when $default != null:
return $default(_that.bestOf,_that.allowSpectators,_that.practiceMode,_that.extra);case _:
  return null;

}
}

}

/// @nodoc


class _RoomSettings implements RoomSettings {
  const _RoomSettings({this.bestOf = 3, this.allowSpectators = true, this.practiceMode = false,  Map<String, dynamic> extra = const {}}): _extra = extra;
  

@override@JsonKey() final  int bestOf;
@override@JsonKey() final  bool allowSpectators;
@override@JsonKey() final  bool practiceMode;
 final  Map<String, dynamic> _extra;
@override@JsonKey() Map<String, dynamic> get extra {
  if (_extra is EqualUnmodifiableMapView) return _extra;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extra);
}


/// Create a copy of RoomSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomSettingsCopyWith<_RoomSettings> get copyWith => __$RoomSettingsCopyWithImpl<_RoomSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomSettings&&(identical(other.bestOf, bestOf) || other.bestOf == bestOf)&&(identical(other.allowSpectators, allowSpectators) || other.allowSpectators == allowSpectators)&&(identical(other.practiceMode, practiceMode) || other.practiceMode == practiceMode)&&const DeepCollectionEquality().equals(other.extra, _extra));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bestOf,allowSpectators,practiceMode,const DeepCollectionEquality().hash(_extra));
}

@override
String toString() {
    return 'RoomSettings(bestOf: $bestOf, allowSpectators: $allowSpectators, practiceMode: $practiceMode, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$RoomSettingsCopyWith<$Res> implements $RoomSettingsCopyWith<$Res> {
  factory _$RoomSettingsCopyWith(_RoomSettings value, $Res Function(_RoomSettings) _then) = __$RoomSettingsCopyWithImpl;
@override @useResult
$Res call({
 int bestOf, bool allowSpectators, bool practiceMode, Map<String, dynamic> extra
});




}
/// @nodoc
class __$RoomSettingsCopyWithImpl<$Res>
    implements _$RoomSettingsCopyWith<$Res> {
  __$RoomSettingsCopyWithImpl(this._self, this._then);

  final _RoomSettings _self;
  final $Res Function(_RoomSettings) _then;

/// Create a copy of RoomSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bestOf = null,Object? allowSpectators = null,Object? practiceMode = null,Object? extra = null,}) {
  return _then(_RoomSettings(
bestOf: null == bestOf ? _self.bestOf : bestOf // ignore: cast_nullable_to_non_nullable
as int,allowSpectators: null == allowSpectators ? _self.allowSpectators : allowSpectators // ignore: cast_nullable_to_non_nullable
as bool,practiceMode: null == practiceMode ? _self.practiceMode : practiceMode // ignore: cast_nullable_to_non_nullable
as bool,extra: null == extra ? _self._extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$Room {

 String get id; String get code;@RoomTypeConverter() RoomType get type; String get hostId; String get songId; int get maxPlayers;@RoomStateConverter() RoomState get state;@RoomSettingsConverter() RoomSettings get settings; DateTime get createdAt; DateTime? get startedAt; DateTime? get endedAt;
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCopyWith<Room> get copyWith => _$RoomCopyWithImpl<Room>(this as Room, _$identity);

  /// Serializes this Room to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Room;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Room&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.hostId, _this.hostId) || other.hostId == _this.hostId)&&(identical(other.songId, _this.songId) || other.songId == _this.songId)&&(identical(other.maxPlayers, _this.maxPlayers) || other.maxPlayers == _this.maxPlayers)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.settings, _this.settings) || other.settings == _this.settings)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Room;
  return Object.hash(runtimeType,_this.id,_this.code,_this.type,_this.hostId,_this.songId,_this.maxPlayers,_this.state,_this.settings,_this.createdAt,_this.startedAt,_this.endedAt);
}

@override
String toString() {
  final _this = this as Room;
  return 'Room(id: ${_this.id}, code: ${_this.code}, type: ${_this.type}, hostId: ${_this.hostId}, songId: ${_this.songId}, maxPlayers: ${_this.maxPlayers}, state: ${_this.state}, settings: ${_this.settings}, createdAt: ${_this.createdAt}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt})';
}


}

/// @nodoc
abstract mixin class $RoomCopyWith<$Res>  {
  factory $RoomCopyWith(Room value, $Res Function(Room) _then) = _$RoomCopyWithImpl;
@useResult
$Res call({
 String id, String code,@RoomTypeConverter() RoomType type, String hostId, String songId, int maxPlayers,@RoomStateConverter() RoomState state,@RoomSettingsConverter() RoomSettings settings, DateTime createdAt, DateTime? startedAt, DateTime? endedAt
});


$RoomTypeCopyWith<$Res> get type;$RoomStateCopyWith<$Res> get state;$RoomSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$RoomCopyWithImpl<$Res>
    implements $RoomCopyWith<$Res> {
  _$RoomCopyWithImpl(this._self, this._then);

  final Room _self;
  final $Res Function(Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? type = null,Object? hostId = null,Object? songId = null,Object? maxPlayers = null,Object? state = null,Object? settings = null,Object? createdAt = null,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RoomType,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as RoomState,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as RoomSettings,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomTypeCopyWith<$Res> get type {
  
  return $RoomTypeCopyWith<$Res>(_self.type, (value) {
    return _then(_self.copyWith(type: value));
  });
}/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomStateCopyWith<$Res> get state {
  
  return $RoomStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomSettingsCopyWith<$Res> get settings {
  
  return $RoomSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [Room].
extension RoomPatterns on Room {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Room value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Room value)  $default,){
final _that = this;
switch (_that) {
case _Room():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Room value)?  $default,){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String code, @RoomTypeConverter()  RoomType type,  String hostId,  String songId,  int maxPlayers, @RoomStateConverter()  RoomState state, @RoomSettingsConverter()  RoomSettings settings,  DateTime createdAt,  DateTime? startedAt,  DateTime? endedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.code,_that.type,_that.hostId,_that.songId,_that.maxPlayers,_that.state,_that.settings,_that.createdAt,_that.startedAt,_that.endedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String code, @RoomTypeConverter()  RoomType type,  String hostId,  String songId,  int maxPlayers, @RoomStateConverter()  RoomState state, @RoomSettingsConverter()  RoomSettings settings,  DateTime createdAt,  DateTime? startedAt,  DateTime? endedAt)  $default,) {final _that = this;
switch (_that) {
case _Room():
return $default(_that.id,_that.code,_that.type,_that.hostId,_that.songId,_that.maxPlayers,_that.state,_that.settings,_that.createdAt,_that.startedAt,_that.endedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String code, @RoomTypeConverter()  RoomType type,  String hostId,  String songId,  int maxPlayers, @RoomStateConverter()  RoomState state, @RoomSettingsConverter()  RoomSettings settings,  DateTime createdAt,  DateTime? startedAt,  DateTime? endedAt)?  $default,) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.code,_that.type,_that.hostId,_that.songId,_that.maxPlayers,_that.state,_that.settings,_that.createdAt,_that.startedAt,_that.endedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Room implements Room {
  const _Room({required this.id, required this.code, @RoomTypeConverter() required this.type, required this.hostId, required this.songId, this.maxPlayers = 2, @RoomStateConverter() required this.state, @RoomSettingsConverter() required this.settings, required this.createdAt, this.startedAt, this.endedAt});
  factory _Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);

@override final  String id;
@override final  String code;
@override@RoomTypeConverter() final  RoomType type;
@override final  String hostId;
@override final  String songId;
@override@JsonKey() final  int maxPlayers;
@override@RoomStateConverter() final  RoomState state;
@override@RoomSettingsConverter() final  RoomSettings settings;
@override final  DateTime createdAt;
@override final  DateTime? startedAt;
@override final  DateTime? endedAt;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomCopyWith<_Room> get copyWith => __$RoomCopyWithImpl<_Room>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Room&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.songId, songId) || other.songId == songId)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.state, state) || other.state == state)&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,type,hostId,songId,maxPlayers,state,settings,createdAt,startedAt,endedAt);
}

@override
String toString() {
    return 'Room(id: $id, code: $code, type: $type, hostId: $hostId, songId: $songId, maxPlayers: $maxPlayers, state: $state, settings: $settings, createdAt: $createdAt, startedAt: $startedAt, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class _$RoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory _$RoomCopyWith(_Room value, $Res Function(_Room) _then) = __$RoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String code,@RoomTypeConverter() RoomType type, String hostId, String songId, int maxPlayers,@RoomStateConverter() RoomState state,@RoomSettingsConverter() RoomSettings settings, DateTime createdAt, DateTime? startedAt, DateTime? endedAt
});


@override $RoomTypeCopyWith<$Res> get type;@override $RoomStateCopyWith<$Res> get state;@override $RoomSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class __$RoomCopyWithImpl<$Res>
    implements _$RoomCopyWith<$Res> {
  __$RoomCopyWithImpl(this._self, this._then);

  final _Room _self;
  final $Res Function(_Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? type = null,Object? hostId = null,Object? songId = null,Object? maxPlayers = null,Object? state = null,Object? settings = null,Object? createdAt = null,Object? startedAt = freezed,Object? endedAt = freezed,}) {
  return _then(_Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RoomType,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,songId: null == songId ? _self.songId : songId // ignore: cast_nullable_to_non_nullable
as String,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as RoomState,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as RoomSettings,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomTypeCopyWith<$Res> get type {
  
  return $RoomTypeCopyWith<$Res>(_self.type, (value) {
    return _then(_self.copyWith(type: value));
  });
}/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomStateCopyWith<$Res> get state {
  
  return $RoomStateCopyWith<$Res>(_self.state, (value) {
    return _then(_self.copyWith(state: value));
  });
}/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoomSettingsCopyWith<$Res> get settings {
  
  return $RoomSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// @nodoc
mixin _$RoomParticipant {

 String get roomId; String get userId; int get slot; DateTime get joinedAt; bool get isReady; String? get connectionQuality;
/// Create a copy of RoomParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomParticipantCopyWith<RoomParticipant> get copyWith => _$RoomParticipantCopyWithImpl<RoomParticipant>(this as RoomParticipant, _$identity);

  /// Serializes this RoomParticipant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RoomParticipant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomParticipant&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.isReady, _this.isReady) || other.isReady == _this.isReady)&&(identical(other.connectionQuality, _this.connectionQuality) || other.connectionQuality == _this.connectionQuality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RoomParticipant;
  return Object.hash(runtimeType,_this.roomId,_this.userId,_this.slot,_this.joinedAt,_this.isReady,_this.connectionQuality);
}

@override
String toString() {
  final _this = this as RoomParticipant;
  return 'RoomParticipant(roomId: ${_this.roomId}, userId: ${_this.userId}, slot: ${_this.slot}, joinedAt: ${_this.joinedAt}, isReady: ${_this.isReady}, connectionQuality: ${_this.connectionQuality})';
}


}

/// @nodoc
abstract mixin class $RoomParticipantCopyWith<$Res>  {
  factory $RoomParticipantCopyWith(RoomParticipant value, $Res Function(RoomParticipant) _then) = _$RoomParticipantCopyWithImpl;
@useResult
$Res call({
 String roomId, String userId, int slot, DateTime joinedAt, bool isReady, String? connectionQuality
});




}
/// @nodoc
class _$RoomParticipantCopyWithImpl<$Res>
    implements $RoomParticipantCopyWith<$Res> {
  _$RoomParticipantCopyWithImpl(this._self, this._then);

  final RoomParticipant _self;
  final $Res Function(RoomParticipant) _then;

/// Create a copy of RoomParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? userId = null,Object? slot = null,Object? joinedAt = null,Object? isReady = null,Object? connectionQuality = freezed,}) {
  return _then(RoomParticipant(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as int,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isReady: null == isReady ? _self.isReady : isReady // ignore: cast_nullable_to_non_nullable
as bool,connectionQuality: freezed == connectionQuality ? _self.connectionQuality : connectionQuality // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomParticipant].
extension RoomParticipantPatterns on RoomParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomParticipant value)  $default,){
final _that = this;
switch (_that) {
case _RoomParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _RoomParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String roomId,  String userId,  int slot,  DateTime joinedAt,  bool isReady,  String? connectionQuality)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomParticipant() when $default != null:
return $default(_that.roomId,_that.userId,_that.slot,_that.joinedAt,_that.isReady,_that.connectionQuality);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String roomId,  String userId,  int slot,  DateTime joinedAt,  bool isReady,  String? connectionQuality)  $default,) {final _that = this;
switch (_that) {
case _RoomParticipant():
return $default(_that.roomId,_that.userId,_that.slot,_that.joinedAt,_that.isReady,_that.connectionQuality);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String roomId,  String userId,  int slot,  DateTime joinedAt,  bool isReady,  String? connectionQuality)?  $default,) {final _that = this;
switch (_that) {
case _RoomParticipant() when $default != null:
return $default(_that.roomId,_that.userId,_that.slot,_that.joinedAt,_that.isReady,_that.connectionQuality);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomParticipant implements RoomParticipant {
  const _RoomParticipant({required this.roomId, required this.userId, required this.slot, required this.joinedAt, this.isReady = false, this.connectionQuality});
  factory _RoomParticipant.fromJson(Map<String, dynamic> json) => _$RoomParticipantFromJson(json);

@override final  String roomId;
@override final  String userId;
@override final  int slot;
@override final  DateTime joinedAt;
@override@JsonKey() final  bool isReady;
@override final  String? connectionQuality;

/// Create a copy of RoomParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomParticipantCopyWith<_RoomParticipant> get copyWith => __$RoomParticipantCopyWithImpl<_RoomParticipant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomParticipantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomParticipant&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.isReady, isReady) || other.isReady == isReady)&&(identical(other.connectionQuality, connectionQuality) || other.connectionQuality == connectionQuality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,roomId,userId,slot,joinedAt,isReady,connectionQuality);
}

@override
String toString() {
    return 'RoomParticipant(roomId: $roomId, userId: $userId, slot: $slot, joinedAt: $joinedAt, isReady: $isReady, connectionQuality: $connectionQuality)';
}


}

/// @nodoc
abstract mixin class _$RoomParticipantCopyWith<$Res> implements $RoomParticipantCopyWith<$Res> {
  factory _$RoomParticipantCopyWith(_RoomParticipant value, $Res Function(_RoomParticipant) _then) = __$RoomParticipantCopyWithImpl;
@override @useResult
$Res call({
 String roomId, String userId, int slot, DateTime joinedAt, bool isReady, String? connectionQuality
});




}
/// @nodoc
class __$RoomParticipantCopyWithImpl<$Res>
    implements _$RoomParticipantCopyWith<$Res> {
  __$RoomParticipantCopyWithImpl(this._self, this._then);

  final _RoomParticipant _self;
  final $Res Function(_RoomParticipant) _then;

/// Create a copy of RoomParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roomId = null,Object? userId = null,Object? slot = null,Object? joinedAt = null,Object? isReady = null,Object? connectionQuality = freezed,}) {
  return _then(_RoomParticipant(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as int,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isReady: null == isReady ? _self.isReady : isReady // ignore: cast_nullable_to_non_nullable
as bool,connectionQuality: freezed == connectionQuality ? _self.connectionQuality : connectionQuality // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
