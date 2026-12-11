// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportRowIssue {

 int get rowNumber; String get rawIdentifier; String get reason;
/// Create a copy of ImportRowIssue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportRowIssueCopyWith<ImportRowIssue> get copyWith => _$ImportRowIssueCopyWithImpl<ImportRowIssue>(this as ImportRowIssue, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportRowIssue&&(identical(other.rowNumber, rowNumber) || other.rowNumber == rowNumber)&&(identical(other.rawIdentifier, rawIdentifier) || other.rawIdentifier == rawIdentifier)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,rowNumber,rawIdentifier,reason);

@override
String toString() {
  return 'ImportRowIssue(rowNumber: $rowNumber, rawIdentifier: $rawIdentifier, reason: $reason)';
}


}

/// @nodoc
abstract mixin class $ImportRowIssueCopyWith<$Res>  {
  factory $ImportRowIssueCopyWith(ImportRowIssue value, $Res Function(ImportRowIssue) _then) = _$ImportRowIssueCopyWithImpl;
@useResult
$Res call({
 int rowNumber, String rawIdentifier, String reason
});




}
/// @nodoc
class _$ImportRowIssueCopyWithImpl<$Res>
    implements $ImportRowIssueCopyWith<$Res> {
  _$ImportRowIssueCopyWithImpl(this._self, this._then);

  final ImportRowIssue _self;
  final $Res Function(ImportRowIssue) _then;

/// Create a copy of ImportRowIssue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rowNumber = null,Object? rawIdentifier = null,Object? reason = null,}) {
  return _then(_self.copyWith(
rowNumber: null == rowNumber ? _self.rowNumber : rowNumber // ignore: cast_nullable_to_non_nullable
as int,rawIdentifier: null == rawIdentifier ? _self.rawIdentifier : rawIdentifier // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportRowIssue].
extension ImportRowIssuePatterns on ImportRowIssue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportRowIssue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportRowIssue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportRowIssue value)  $default,){
final _that = this;
switch (_that) {
case _ImportRowIssue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportRowIssue value)?  $default,){
final _that = this;
switch (_that) {
case _ImportRowIssue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rowNumber,  String rawIdentifier,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportRowIssue() when $default != null:
return $default(_that.rowNumber,_that.rawIdentifier,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rowNumber,  String rawIdentifier,  String reason)  $default,) {final _that = this;
switch (_that) {
case _ImportRowIssue():
return $default(_that.rowNumber,_that.rawIdentifier,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rowNumber,  String rawIdentifier,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _ImportRowIssue() when $default != null:
return $default(_that.rowNumber,_that.rawIdentifier,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _ImportRowIssue implements ImportRowIssue {
  const _ImportRowIssue({required this.rowNumber, required this.rawIdentifier, required this.reason});
  

@override final  int rowNumber;
@override final  String rawIdentifier;
@override final  String reason;

/// Create a copy of ImportRowIssue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportRowIssueCopyWith<_ImportRowIssue> get copyWith => __$ImportRowIssueCopyWithImpl<_ImportRowIssue>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportRowIssue&&(identical(other.rowNumber, rowNumber) || other.rowNumber == rowNumber)&&(identical(other.rawIdentifier, rawIdentifier) || other.rawIdentifier == rawIdentifier)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode => Object.hash(runtimeType,rowNumber,rawIdentifier,reason);

@override
String toString() {
  return 'ImportRowIssue(rowNumber: $rowNumber, rawIdentifier: $rawIdentifier, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$ImportRowIssueCopyWith<$Res> implements $ImportRowIssueCopyWith<$Res> {
  factory _$ImportRowIssueCopyWith(_ImportRowIssue value, $Res Function(_ImportRowIssue) _then) = __$ImportRowIssueCopyWithImpl;
@override @useResult
$Res call({
 int rowNumber, String rawIdentifier, String reason
});




}
/// @nodoc
class __$ImportRowIssueCopyWithImpl<$Res>
    implements _$ImportRowIssueCopyWith<$Res> {
  __$ImportRowIssueCopyWithImpl(this._self, this._then);

  final _ImportRowIssue _self;
  final $Res Function(_ImportRowIssue) _then;

/// Create a copy of ImportRowIssue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rowNumber = null,Object? rawIdentifier = null,Object? reason = null,}) {
  return _then(_ImportRowIssue(
rowNumber: null == rowNumber ? _self.rowNumber : rowNumber // ignore: cast_nullable_to_non_nullable
as int,rawIdentifier: null == rawIdentifier ? _self.rawIdentifier : rawIdentifier // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$ImportCommitResult {

 int get insertedCount; int get skippedCount; List<ImportRowIssue> get skippedIssues;
/// Create a copy of ImportCommitResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportCommitResultCopyWith<ImportCommitResult> get copyWith => _$ImportCommitResultCopyWithImpl<ImportCommitResult>(this as ImportCommitResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportCommitResult&&(identical(other.insertedCount, insertedCount) || other.insertedCount == insertedCount)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other.skippedIssues, skippedIssues));
}


@override
int get hashCode => Object.hash(runtimeType,insertedCount,skippedCount,const DeepCollectionEquality().hash(skippedIssues));

@override
String toString() {
  return 'ImportCommitResult(insertedCount: $insertedCount, skippedCount: $skippedCount, skippedIssues: $skippedIssues)';
}


}

/// @nodoc
abstract mixin class $ImportCommitResultCopyWith<$Res>  {
  factory $ImportCommitResultCopyWith(ImportCommitResult value, $Res Function(ImportCommitResult) _then) = _$ImportCommitResultCopyWithImpl;
@useResult
$Res call({
 int insertedCount, int skippedCount, List<ImportRowIssue> skippedIssues
});




}
/// @nodoc
class _$ImportCommitResultCopyWithImpl<$Res>
    implements $ImportCommitResultCopyWith<$Res> {
  _$ImportCommitResultCopyWithImpl(this._self, this._then);

  final ImportCommitResult _self;
  final $Res Function(ImportCommitResult) _then;

/// Create a copy of ImportCommitResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? insertedCount = null,Object? skippedCount = null,Object? skippedIssues = null,}) {
  return _then(_self.copyWith(
insertedCount: null == insertedCount ? _self.insertedCount : insertedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,skippedIssues: null == skippedIssues ? _self.skippedIssues : skippedIssues // ignore: cast_nullable_to_non_nullable
as List<ImportRowIssue>,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportCommitResult].
extension ImportCommitResultPatterns on ImportCommitResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportCommitResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportCommitResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportCommitResult value)  $default,){
final _that = this;
switch (_that) {
case _ImportCommitResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportCommitResult value)?  $default,){
final _that = this;
switch (_that) {
case _ImportCommitResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int insertedCount,  int skippedCount,  List<ImportRowIssue> skippedIssues)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportCommitResult() when $default != null:
return $default(_that.insertedCount,_that.skippedCount,_that.skippedIssues);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int insertedCount,  int skippedCount,  List<ImportRowIssue> skippedIssues)  $default,) {final _that = this;
switch (_that) {
case _ImportCommitResult():
return $default(_that.insertedCount,_that.skippedCount,_that.skippedIssues);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int insertedCount,  int skippedCount,  List<ImportRowIssue> skippedIssues)?  $default,) {final _that = this;
switch (_that) {
case _ImportCommitResult() when $default != null:
return $default(_that.insertedCount,_that.skippedCount,_that.skippedIssues);case _:
  return null;

}
}

}

/// @nodoc


class _ImportCommitResult implements ImportCommitResult {
  const _ImportCommitResult({required this.insertedCount, required this.skippedCount, final  List<ImportRowIssue> skippedIssues = const []}): _skippedIssues = skippedIssues;
  

@override final  int insertedCount;
@override final  int skippedCount;
 final  List<ImportRowIssue> _skippedIssues;
@override@JsonKey() List<ImportRowIssue> get skippedIssues {
  if (_skippedIssues is EqualUnmodifiableListView) return _skippedIssues;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skippedIssues);
}


/// Create a copy of ImportCommitResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportCommitResultCopyWith<_ImportCommitResult> get copyWith => __$ImportCommitResultCopyWithImpl<_ImportCommitResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportCommitResult&&(identical(other.insertedCount, insertedCount) || other.insertedCount == insertedCount)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other._skippedIssues, _skippedIssues));
}


@override
int get hashCode => Object.hash(runtimeType,insertedCount,skippedCount,const DeepCollectionEquality().hash(_skippedIssues));

@override
String toString() {
  return 'ImportCommitResult(insertedCount: $insertedCount, skippedCount: $skippedCount, skippedIssues: $skippedIssues)';
}


}

/// @nodoc
abstract mixin class _$ImportCommitResultCopyWith<$Res> implements $ImportCommitResultCopyWith<$Res> {
  factory _$ImportCommitResultCopyWith(_ImportCommitResult value, $Res Function(_ImportCommitResult) _then) = __$ImportCommitResultCopyWithImpl;
@override @useResult
$Res call({
 int insertedCount, int skippedCount, List<ImportRowIssue> skippedIssues
});




}
/// @nodoc
class __$ImportCommitResultCopyWithImpl<$Res>
    implements _$ImportCommitResultCopyWith<$Res> {
  __$ImportCommitResultCopyWithImpl(this._self, this._then);

  final _ImportCommitResult _self;
  final $Res Function(_ImportCommitResult) _then;

/// Create a copy of ImportCommitResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? insertedCount = null,Object? skippedCount = null,Object? skippedIssues = null,}) {
  return _then(_ImportCommitResult(
insertedCount: null == insertedCount ? _self.insertedCount : insertedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,skippedIssues: null == skippedIssues ? _self._skippedIssues : skippedIssues // ignore: cast_nullable_to_non_nullable
as List<ImportRowIssue>,
  ));
}


}

// dart format on
