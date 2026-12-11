// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StudentFilter {

 String get searchQuery; String? get major; String? get className; double get minGpa; double get maxGpa; StudentSortField get sortBy; bool get descending;
/// Create a copy of StudentFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudentFilterCopyWith<StudentFilter> get copyWith => _$StudentFilterCopyWithImpl<StudentFilter>(this as StudentFilter, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudentFilter&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.major, major) || other.major == major)&&(identical(other.className, className) || other.className == className)&&(identical(other.minGpa, minGpa) || other.minGpa == minGpa)&&(identical(other.maxGpa, maxGpa) || other.maxGpa == maxGpa)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.descending, descending) || other.descending == descending));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,major,className,minGpa,maxGpa,sortBy,descending);

@override
String toString() {
  return 'StudentFilter(searchQuery: $searchQuery, major: $major, className: $className, minGpa: $minGpa, maxGpa: $maxGpa, sortBy: $sortBy, descending: $descending)';
}


}

/// @nodoc
abstract mixin class $StudentFilterCopyWith<$Res>  {
  factory $StudentFilterCopyWith(StudentFilter value, $Res Function(StudentFilter) _then) = _$StudentFilterCopyWithImpl;
@useResult
$Res call({
 String searchQuery, String? major, String? className, double minGpa, double maxGpa, StudentSortField sortBy, bool descending
});




}
/// @nodoc
class _$StudentFilterCopyWithImpl<$Res>
    implements $StudentFilterCopyWith<$Res> {
  _$StudentFilterCopyWithImpl(this._self, this._then);

  final StudentFilter _self;
  final $Res Function(StudentFilter) _then;

/// Create a copy of StudentFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? searchQuery = null,Object? major = freezed,Object? className = freezed,Object? minGpa = null,Object? maxGpa = null,Object? sortBy = null,Object? descending = null,}) {
  return _then(_self.copyWith(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,major: freezed == major ? _self.major : major // ignore: cast_nullable_to_non_nullable
as String?,className: freezed == className ? _self.className : className // ignore: cast_nullable_to_non_nullable
as String?,minGpa: null == minGpa ? _self.minGpa : minGpa // ignore: cast_nullable_to_non_nullable
as double,maxGpa: null == maxGpa ? _self.maxGpa : maxGpa // ignore: cast_nullable_to_non_nullable
as double,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as StudentSortField,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StudentFilter].
extension StudentFilterPatterns on StudentFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudentFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudentFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudentFilter value)  $default,){
final _that = this;
switch (_that) {
case _StudentFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudentFilter value)?  $default,){
final _that = this;
switch (_that) {
case _StudentFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String searchQuery,  String? major,  String? className,  double minGpa,  double maxGpa,  StudentSortField sortBy,  bool descending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudentFilter() when $default != null:
return $default(_that.searchQuery,_that.major,_that.className,_that.minGpa,_that.maxGpa,_that.sortBy,_that.descending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String searchQuery,  String? major,  String? className,  double minGpa,  double maxGpa,  StudentSortField sortBy,  bool descending)  $default,) {final _that = this;
switch (_that) {
case _StudentFilter():
return $default(_that.searchQuery,_that.major,_that.className,_that.minGpa,_that.maxGpa,_that.sortBy,_that.descending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String searchQuery,  String? major,  String? className,  double minGpa,  double maxGpa,  StudentSortField sortBy,  bool descending)?  $default,) {final _that = this;
switch (_that) {
case _StudentFilter() when $default != null:
return $default(_that.searchQuery,_that.major,_that.className,_that.minGpa,_that.maxGpa,_that.sortBy,_that.descending);case _:
  return null;

}
}

}

/// @nodoc


class _StudentFilter extends StudentFilter {
  const _StudentFilter({this.searchQuery = '', this.major, this.className, this.minGpa = 0.0, this.maxGpa = 4.0, this.sortBy = StudentSortField.studentCode, this.descending = false}): super._();
  

@override@JsonKey() final  String searchQuery;
@override final  String? major;
@override final  String? className;
@override@JsonKey() final  double minGpa;
@override@JsonKey() final  double maxGpa;
@override@JsonKey() final  StudentSortField sortBy;
@override@JsonKey() final  bool descending;

/// Create a copy of StudentFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudentFilterCopyWith<_StudentFilter> get copyWith => __$StudentFilterCopyWithImpl<_StudentFilter>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudentFilter&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.major, major) || other.major == major)&&(identical(other.className, className) || other.className == className)&&(identical(other.minGpa, minGpa) || other.minGpa == minGpa)&&(identical(other.maxGpa, maxGpa) || other.maxGpa == maxGpa)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.descending, descending) || other.descending == descending));
}


@override
int get hashCode => Object.hash(runtimeType,searchQuery,major,className,minGpa,maxGpa,sortBy,descending);

@override
String toString() {
  return 'StudentFilter(searchQuery: $searchQuery, major: $major, className: $className, minGpa: $minGpa, maxGpa: $maxGpa, sortBy: $sortBy, descending: $descending)';
}


}

/// @nodoc
abstract mixin class _$StudentFilterCopyWith<$Res> implements $StudentFilterCopyWith<$Res> {
  factory _$StudentFilterCopyWith(_StudentFilter value, $Res Function(_StudentFilter) _then) = __$StudentFilterCopyWithImpl;
@override @useResult
$Res call({
 String searchQuery, String? major, String? className, double minGpa, double maxGpa, StudentSortField sortBy, bool descending
});




}
/// @nodoc
class __$StudentFilterCopyWithImpl<$Res>
    implements _$StudentFilterCopyWith<$Res> {
  __$StudentFilterCopyWithImpl(this._self, this._then);

  final _StudentFilter _self;
  final $Res Function(_StudentFilter) _then;

/// Create a copy of StudentFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? searchQuery = null,Object? major = freezed,Object? className = freezed,Object? minGpa = null,Object? maxGpa = null,Object? sortBy = null,Object? descending = null,}) {
  return _then(_StudentFilter(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,major: freezed == major ? _self.major : major // ignore: cast_nullable_to_non_nullable
as String?,className: freezed == className ? _self.className : className // ignore: cast_nullable_to_non_nullable
as String?,minGpa: null == minGpa ? _self.minGpa : minGpa // ignore: cast_nullable_to_non_nullable
as double,maxGpa: null == maxGpa ? _self.maxGpa : maxGpa // ignore: cast_nullable_to_non_nullable
as double,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as StudentSortField,descending: null == descending ? _self.descending : descending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
