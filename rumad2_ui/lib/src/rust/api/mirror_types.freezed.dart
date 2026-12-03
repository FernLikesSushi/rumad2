// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mirror_types.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CourseStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CourseStatus()';
}


}

/// @nodoc
class $CourseStatusCopyWith<$Res>  {
$CourseStatusCopyWith(CourseStatus _, $Res Function(CourseStatus) __);
}


/// Adds pattern-matching-related methods to [CourseStatus].
extension CourseStatusPatterns on CourseStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CourseStatus_Graded value)?  graded,TResult Function( CourseStatus_Enrolled value)?  enrolled,TResult Function( CourseStatus_Pending value)?  pending,TResult Function( CourseStatus_Note value)?  note,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CourseStatus_Graded() when graded != null:
return graded(_that);case CourseStatus_Enrolled() when enrolled != null:
return enrolled(_that);case CourseStatus_Pending() when pending != null:
return pending(_that);case CourseStatus_Note() when note != null:
return note(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CourseStatus_Graded value)  graded,required TResult Function( CourseStatus_Enrolled value)  enrolled,required TResult Function( CourseStatus_Pending value)  pending,required TResult Function( CourseStatus_Note value)  note,}){
final _that = this;
switch (_that) {
case CourseStatus_Graded():
return graded(_that);case CourseStatus_Enrolled():
return enrolled(_that);case CourseStatus_Pending():
return pending(_that);case CourseStatus_Note():
return note(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CourseStatus_Graded value)?  graded,TResult? Function( CourseStatus_Enrolled value)?  enrolled,TResult? Function( CourseStatus_Pending value)?  pending,TResult? Function( CourseStatus_Note value)?  note,}){
final _that = this;
switch (_that) {
case CourseStatus_Graded() when graded != null:
return graded(_that);case CourseStatus_Enrolled() when enrolled != null:
return enrolled(_that);case CourseStatus_Pending() when pending != null:
return pending(_that);case CourseStatus_Note() when note != null:
return note(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String section,  String grade,  int honorPoints,  String term)?  graded,TResult Function( String section)?  enrolled,TResult Function()?  pending,TResult Function( String text)?  note,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CourseStatus_Graded() when graded != null:
return graded(_that.section,_that.grade,_that.honorPoints,_that.term);case CourseStatus_Enrolled() when enrolled != null:
return enrolled(_that.section);case CourseStatus_Pending() when pending != null:
return pending();case CourseStatus_Note() when note != null:
return note(_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String section,  String grade,  int honorPoints,  String term)  graded,required TResult Function( String section)  enrolled,required TResult Function()  pending,required TResult Function( String text)  note,}) {final _that = this;
switch (_that) {
case CourseStatus_Graded():
return graded(_that.section,_that.grade,_that.honorPoints,_that.term);case CourseStatus_Enrolled():
return enrolled(_that.section);case CourseStatus_Pending():
return pending();case CourseStatus_Note():
return note(_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String section,  String grade,  int honorPoints,  String term)?  graded,TResult? Function( String section)?  enrolled,TResult? Function()?  pending,TResult? Function( String text)?  note,}) {final _that = this;
switch (_that) {
case CourseStatus_Graded() when graded != null:
return graded(_that.section,_that.grade,_that.honorPoints,_that.term);case CourseStatus_Enrolled() when enrolled != null:
return enrolled(_that.section);case CourseStatus_Pending() when pending != null:
return pending();case CourseStatus_Note() when note != null:
return note(_that.text);case _:
  return null;

}
}

}

/// @nodoc


class CourseStatus_Graded extends CourseStatus {
  const CourseStatus_Graded({required this.section, required this.grade, required this.honorPoints, required this.term}): super._();
  

 final  String section;
 final  String grade;
 final  int honorPoints;
 final  String term;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseStatus_GradedCopyWith<CourseStatus_Graded> get copyWith => _$CourseStatus_GradedCopyWithImpl<CourseStatus_Graded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseStatus_Graded&&(identical(other.section, section) || other.section == section)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.honorPoints, honorPoints) || other.honorPoints == honorPoints)&&(identical(other.term, term) || other.term == term));
}


@override
int get hashCode {
    return Object.hash(runtimeType,section,grade,honorPoints,term);
}

@override
String toString() {
    return 'CourseStatus.graded(section: $section, grade: $grade, honorPoints: $honorPoints, term: $term)';
}


}

/// @nodoc
abstract mixin class $CourseStatus_GradedCopyWith<$Res> implements $CourseStatusCopyWith<$Res> {
  factory $CourseStatus_GradedCopyWith(CourseStatus_Graded value, $Res Function(CourseStatus_Graded) _then) = _$CourseStatus_GradedCopyWithImpl;
@useResult
$Res call({
 String section, String grade, int honorPoints, String term
});




}
/// @nodoc
class _$CourseStatus_GradedCopyWithImpl<$Res>
    implements $CourseStatus_GradedCopyWith<$Res> {
  _$CourseStatus_GradedCopyWithImpl(this._self, this._then);

  final CourseStatus_Graded _self;
  final $Res Function(CourseStatus_Graded) _then;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? section = null,Object? grade = null,Object? honorPoints = null,Object? term = null,}) {
  return _then(CourseStatus_Graded(
section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,grade: null == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as String,honorPoints: null == honorPoints ? _self.honorPoints : honorPoints // ignore: cast_nullable_to_non_nullable
as int,term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CourseStatus_Enrolled extends CourseStatus {
  const CourseStatus_Enrolled({required this.section}): super._();
  

 final  String section;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseStatus_EnrolledCopyWith<CourseStatus_Enrolled> get copyWith => _$CourseStatus_EnrolledCopyWithImpl<CourseStatus_Enrolled>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseStatus_Enrolled&&(identical(other.section, section) || other.section == section));
}


@override
int get hashCode {
    return Object.hash(runtimeType,section);
}

@override
String toString() {
    return 'CourseStatus.enrolled(section: $section)';
}


}

/// @nodoc
abstract mixin class $CourseStatus_EnrolledCopyWith<$Res> implements $CourseStatusCopyWith<$Res> {
  factory $CourseStatus_EnrolledCopyWith(CourseStatus_Enrolled value, $Res Function(CourseStatus_Enrolled) _then) = _$CourseStatus_EnrolledCopyWithImpl;
@useResult
$Res call({
 String section
});




}
/// @nodoc
class _$CourseStatus_EnrolledCopyWithImpl<$Res>
    implements $CourseStatus_EnrolledCopyWith<$Res> {
  _$CourseStatus_EnrolledCopyWithImpl(this._self, this._then);

  final CourseStatus_Enrolled _self;
  final $Res Function(CourseStatus_Enrolled) _then;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? section = null,}) {
  return _then(CourseStatus_Enrolled(
section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CourseStatus_Pending extends CourseStatus {
  const CourseStatus_Pending(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseStatus_Pending);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CourseStatus.pending()';
}


}




/// @nodoc


class CourseStatus_Note extends CourseStatus {
  const CourseStatus_Note({required this.text}): super._();
  

 final  String text;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseStatus_NoteCopyWith<CourseStatus_Note> get copyWith => _$CourseStatus_NoteCopyWithImpl<CourseStatus_Note>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CourseStatus_Note&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'CourseStatus.note(text: $text)';
}


}

/// @nodoc
abstract mixin class $CourseStatus_NoteCopyWith<$Res> implements $CourseStatusCopyWith<$Res> {
  factory $CourseStatus_NoteCopyWith(CourseStatus_Note value, $Res Function(CourseStatus_Note) _then) = _$CourseStatus_NoteCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$CourseStatus_NoteCopyWithImpl<$Res>
    implements $CourseStatus_NoteCopyWith<$Res> {
  _$CourseStatus_NoteCopyWithImpl(this._self, this._then);

  final CourseStatus_Note _self;
  final $Res Function(CourseStatus_Note) _then;

/// Create a copy of CourseStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(CourseStatus_Note(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CurriculumPage {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurriculumPage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CurriculumPage()';
}


}

/// @nodoc
class $CurriculumPageCopyWith<$Res>  {
$CurriculumPageCopyWith(CurriculumPage _, $Res Function(CurriculumPage) __);
}


/// Adds pattern-matching-related methods to [CurriculumPage].
extension CurriculumPagePatterns on CurriculumPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CurriculumPage_Year value)?  year,TResult Function( CurriculumPage_NotUsed value)?  notUsed,TResult Function( CurriculumPage_NotTaken value)?  notTaken,TResult Function( CurriculumPage_Summary value)?  summary,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CurriculumPage_Year() when year != null:
return year(_that);case CurriculumPage_NotUsed() when notUsed != null:
return notUsed(_that);case CurriculumPage_NotTaken() when notTaken != null:
return notTaken(_that);case CurriculumPage_Summary() when summary != null:
return summary(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CurriculumPage_Year value)  year,required TResult Function( CurriculumPage_NotUsed value)  notUsed,required TResult Function( CurriculumPage_NotTaken value)  notTaken,required TResult Function( CurriculumPage_Summary value)  summary,}){
final _that = this;
switch (_that) {
case CurriculumPage_Year():
return year(_that);case CurriculumPage_NotUsed():
return notUsed(_that);case CurriculumPage_NotTaken():
return notTaken(_that);case CurriculumPage_Summary():
return summary(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CurriculumPage_Year value)?  year,TResult? Function( CurriculumPage_NotUsed value)?  notUsed,TResult? Function( CurriculumPage_NotTaken value)?  notTaken,TResult? Function( CurriculumPage_Summary value)?  summary,}){
final _that = this;
switch (_that) {
case CurriculumPage_Year() when year != null:
return year(_that);case CurriculumPage_NotUsed() when notUsed != null:
return notUsed(_that);case CurriculumPage_NotTaken() when notTaken != null:
return notTaken(_that);case CurriculumPage_Summary() when summary != null:
return summary(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String year,  List<CurriculumCourse> first,  List<CurriculumCourse> second)?  year,TResult Function( List<CurriculumCourse> courses)?  notUsed,TResult Function( List<PendingCourse> courses)?  notTaken,TResult Function( CurriculumSummary field0)?  summary,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CurriculumPage_Year() when year != null:
return year(_that.year,_that.first,_that.second);case CurriculumPage_NotUsed() when notUsed != null:
return notUsed(_that.courses);case CurriculumPage_NotTaken() when notTaken != null:
return notTaken(_that.courses);case CurriculumPage_Summary() when summary != null:
return summary(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String year,  List<CurriculumCourse> first,  List<CurriculumCourse> second)  year,required TResult Function( List<CurriculumCourse> courses)  notUsed,required TResult Function( List<PendingCourse> courses)  notTaken,required TResult Function( CurriculumSummary field0)  summary,}) {final _that = this;
switch (_that) {
case CurriculumPage_Year():
return year(_that.year,_that.first,_that.second);case CurriculumPage_NotUsed():
return notUsed(_that.courses);case CurriculumPage_NotTaken():
return notTaken(_that.courses);case CurriculumPage_Summary():
return summary(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String year,  List<CurriculumCourse> first,  List<CurriculumCourse> second)?  year,TResult? Function( List<CurriculumCourse> courses)?  notUsed,TResult? Function( List<PendingCourse> courses)?  notTaken,TResult? Function( CurriculumSummary field0)?  summary,}) {final _that = this;
switch (_that) {
case CurriculumPage_Year() when year != null:
return year(_that.year,_that.first,_that.second);case CurriculumPage_NotUsed() when notUsed != null:
return notUsed(_that.courses);case CurriculumPage_NotTaken() when notTaken != null:
return notTaken(_that.courses);case CurriculumPage_Summary() when summary != null:
return summary(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class CurriculumPage_Year extends CurriculumPage {
  const CurriculumPage_Year({required this.year, required  List<CurriculumCourse> first, required  List<CurriculumCourse> second}): _first = first,_second = second,super._();
  

 final  String year;
 final  List<CurriculumCourse> _first;
 List<CurriculumCourse> get first {
  if (_first is EqualUnmodifiableListView) return _first;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_first);
}

 final  List<CurriculumCourse> _second;
 List<CurriculumCourse> get second {
  if (_second is EqualUnmodifiableListView) return _second;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_second);
}


/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurriculumPage_YearCopyWith<CurriculumPage_Year> get copyWith => _$CurriculumPage_YearCopyWithImpl<CurriculumPage_Year>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurriculumPage_Year&&(identical(other.year, year) || other.year == year)&&const DeepCollectionEquality().equals(other.first, _first)&&const DeepCollectionEquality().equals(other.second, _second));
}


@override
int get hashCode {
    return Object.hash(runtimeType,year,const DeepCollectionEquality().hash(_first),const DeepCollectionEquality().hash(_second));
}

@override
String toString() {
    return 'CurriculumPage.year(year: $year, first: $first, second: $second)';
}


}

/// @nodoc
abstract mixin class $CurriculumPage_YearCopyWith<$Res> implements $CurriculumPageCopyWith<$Res> {
  factory $CurriculumPage_YearCopyWith(CurriculumPage_Year value, $Res Function(CurriculumPage_Year) _then) = _$CurriculumPage_YearCopyWithImpl;
@useResult
$Res call({
 String year, List<CurriculumCourse> first, List<CurriculumCourse> second
});




}
/// @nodoc
class _$CurriculumPage_YearCopyWithImpl<$Res>
    implements $CurriculumPage_YearCopyWith<$Res> {
  _$CurriculumPage_YearCopyWithImpl(this._self, this._then);

  final CurriculumPage_Year _self;
  final $Res Function(CurriculumPage_Year) _then;

/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? year = null,Object? first = null,Object? second = null,}) {
  return _then(CurriculumPage_Year(
year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as String,first: null == first ? _self._first : first // ignore: cast_nullable_to_non_nullable
as List<CurriculumCourse>,second: null == second ? _self._second : second // ignore: cast_nullable_to_non_nullable
as List<CurriculumCourse>,
  ));
}


}

/// @nodoc


class CurriculumPage_NotUsed extends CurriculumPage {
  const CurriculumPage_NotUsed({required  List<CurriculumCourse> courses}): _courses = courses,super._();
  

 final  List<CurriculumCourse> _courses;
 List<CurriculumCourse> get courses {
  if (_courses is EqualUnmodifiableListView) return _courses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_courses);
}


/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurriculumPage_NotUsedCopyWith<CurriculumPage_NotUsed> get copyWith => _$CurriculumPage_NotUsedCopyWithImpl<CurriculumPage_NotUsed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurriculumPage_NotUsed&&const DeepCollectionEquality().equals(other.courses, _courses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_courses));
}

@override
String toString() {
    return 'CurriculumPage.notUsed(courses: $courses)';
}


}

/// @nodoc
abstract mixin class $CurriculumPage_NotUsedCopyWith<$Res> implements $CurriculumPageCopyWith<$Res> {
  factory $CurriculumPage_NotUsedCopyWith(CurriculumPage_NotUsed value, $Res Function(CurriculumPage_NotUsed) _then) = _$CurriculumPage_NotUsedCopyWithImpl;
@useResult
$Res call({
 List<CurriculumCourse> courses
});




}
/// @nodoc
class _$CurriculumPage_NotUsedCopyWithImpl<$Res>
    implements $CurriculumPage_NotUsedCopyWith<$Res> {
  _$CurriculumPage_NotUsedCopyWithImpl(this._self, this._then);

  final CurriculumPage_NotUsed _self;
  final $Res Function(CurriculumPage_NotUsed) _then;

/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? courses = null,}) {
  return _then(CurriculumPage_NotUsed(
courses: null == courses ? _self._courses : courses // ignore: cast_nullable_to_non_nullable
as List<CurriculumCourse>,
  ));
}


}

/// @nodoc


class CurriculumPage_NotTaken extends CurriculumPage {
  const CurriculumPage_NotTaken({required  List<PendingCourse> courses}): _courses = courses,super._();
  

 final  List<PendingCourse> _courses;
 List<PendingCourse> get courses {
  if (_courses is EqualUnmodifiableListView) return _courses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_courses);
}


/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurriculumPage_NotTakenCopyWith<CurriculumPage_NotTaken> get copyWith => _$CurriculumPage_NotTakenCopyWithImpl<CurriculumPage_NotTaken>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurriculumPage_NotTaken&&const DeepCollectionEquality().equals(other.courses, _courses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_courses));
}

@override
String toString() {
    return 'CurriculumPage.notTaken(courses: $courses)';
}


}

/// @nodoc
abstract mixin class $CurriculumPage_NotTakenCopyWith<$Res> implements $CurriculumPageCopyWith<$Res> {
  factory $CurriculumPage_NotTakenCopyWith(CurriculumPage_NotTaken value, $Res Function(CurriculumPage_NotTaken) _then) = _$CurriculumPage_NotTakenCopyWithImpl;
@useResult
$Res call({
 List<PendingCourse> courses
});




}
/// @nodoc
class _$CurriculumPage_NotTakenCopyWithImpl<$Res>
    implements $CurriculumPage_NotTakenCopyWith<$Res> {
  _$CurriculumPage_NotTakenCopyWithImpl(this._self, this._then);

  final CurriculumPage_NotTaken _self;
  final $Res Function(CurriculumPage_NotTaken) _then;

/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? courses = null,}) {
  return _then(CurriculumPage_NotTaken(
courses: null == courses ? _self._courses : courses // ignore: cast_nullable_to_non_nullable
as List<PendingCourse>,
  ));
}


}

/// @nodoc


class CurriculumPage_Summary extends CurriculumPage {
  const CurriculumPage_Summary(this.field0): super._();
  

 final  CurriculumSummary field0;

/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurriculumPage_SummaryCopyWith<CurriculumPage_Summary> get copyWith => _$CurriculumPage_SummaryCopyWithImpl<CurriculumPage_Summary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurriculumPage_Summary&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'CurriculumPage.summary(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $CurriculumPage_SummaryCopyWith<$Res> implements $CurriculumPageCopyWith<$Res> {
  factory $CurriculumPage_SummaryCopyWith(CurriculumPage_Summary value, $Res Function(CurriculumPage_Summary) _then) = _$CurriculumPage_SummaryCopyWithImpl;
@useResult
$Res call({
 CurriculumSummary field0
});




}
/// @nodoc
class _$CurriculumPage_SummaryCopyWithImpl<$Res>
    implements $CurriculumPage_SummaryCopyWith<$Res> {
  _$CurriculumPage_SummaryCopyWithImpl(this._self, this._then);

  final CurriculumPage_Summary _self;
  final $Res Function(CurriculumPage_Summary) _then;

/// Create a copy of CurriculumPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(CurriculumPage_Summary(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as CurriculumSummary,
  ));
}


}

/// @nodoc
mixin _$Dialog {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Dialog);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Dialog()';
}


}

/// @nodoc
class $DialogCopyWith<$Res>  {
$DialogCopyWith(Dialog _, $Res Function(Dialog) __);
}


/// Adds pattern-matching-related methods to [Dialog].
extension DialogPatterns on Dialog {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Dialog_Notice value)?  notice,TResult Function( Dialog_Processing value)?  processing,TResult Function( Dialog_CourseRefusal value)?  courseRefusal,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Dialog_Notice() when notice != null:
return notice(_that);case Dialog_Processing() when processing != null:
return processing(_that);case Dialog_CourseRefusal() when courseRefusal != null:
return courseRefusal(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Dialog_Notice value)  notice,required TResult Function( Dialog_Processing value)  processing,required TResult Function( Dialog_CourseRefusal value)  courseRefusal,}){
final _that = this;
switch (_that) {
case Dialog_Notice():
return notice(_that);case Dialog_Processing():
return processing(_that);case Dialog_CourseRefusal():
return courseRefusal(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Dialog_Notice value)?  notice,TResult? Function( Dialog_Processing value)?  processing,TResult? Function( Dialog_CourseRefusal value)?  courseRefusal,}){
final _that = this;
switch (_that) {
case Dialog_Notice() when notice != null:
return notice(_that);case Dialog_Processing() when processing != null:
return processing(_that);case Dialog_CourseRefusal() when courseRefusal != null:
return courseRefusal(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String message,  String raw,  bool inputRequired)?  notice,TResult Function()?  processing,TResult Function( List<String> reasons,  List<Requisite> requisites,  bool directorApproval)?  courseRefusal,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Dialog_Notice() when notice != null:
return notice(_that.message,_that.raw,_that.inputRequired);case Dialog_Processing() when processing != null:
return processing();case Dialog_CourseRefusal() when courseRefusal != null:
return courseRefusal(_that.reasons,_that.requisites,_that.directorApproval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String message,  String raw,  bool inputRequired)  notice,required TResult Function()  processing,required TResult Function( List<String> reasons,  List<Requisite> requisites,  bool directorApproval)  courseRefusal,}) {final _that = this;
switch (_that) {
case Dialog_Notice():
return notice(_that.message,_that.raw,_that.inputRequired);case Dialog_Processing():
return processing();case Dialog_CourseRefusal():
return courseRefusal(_that.reasons,_that.requisites,_that.directorApproval);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String message,  String raw,  bool inputRequired)?  notice,TResult? Function()?  processing,TResult? Function( List<String> reasons,  List<Requisite> requisites,  bool directorApproval)?  courseRefusal,}) {final _that = this;
switch (_that) {
case Dialog_Notice() when notice != null:
return notice(_that.message,_that.raw,_that.inputRequired);case Dialog_Processing() when processing != null:
return processing();case Dialog_CourseRefusal() when courseRefusal != null:
return courseRefusal(_that.reasons,_that.requisites,_that.directorApproval);case _:
  return null;

}
}

}

/// @nodoc


class Dialog_Notice extends Dialog {
  const Dialog_Notice({required this.message, required this.raw, required this.inputRequired}): super._();
  

 final  String message;
 final  String raw;
 final  bool inputRequired;

/// Create a copy of Dialog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Dialog_NoticeCopyWith<Dialog_Notice> get copyWith => _$Dialog_NoticeCopyWithImpl<Dialog_Notice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Dialog_Notice&&(identical(other.message, message) || other.message == message)&&(identical(other.raw, raw) || other.raw == raw)&&(identical(other.inputRequired, inputRequired) || other.inputRequired == inputRequired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,raw,inputRequired);
}

@override
String toString() {
    return 'Dialog.notice(message: $message, raw: $raw, inputRequired: $inputRequired)';
}


}

/// @nodoc
abstract mixin class $Dialog_NoticeCopyWith<$Res> implements $DialogCopyWith<$Res> {
  factory $Dialog_NoticeCopyWith(Dialog_Notice value, $Res Function(Dialog_Notice) _then) = _$Dialog_NoticeCopyWithImpl;
@useResult
$Res call({
 String message, String raw, bool inputRequired
});




}
/// @nodoc
class _$Dialog_NoticeCopyWithImpl<$Res>
    implements $Dialog_NoticeCopyWith<$Res> {
  _$Dialog_NoticeCopyWithImpl(this._self, this._then);

  final Dialog_Notice _self;
  final $Res Function(Dialog_Notice) _then;

/// Create a copy of Dialog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? raw = null,Object? inputRequired = null,}) {
  return _then(Dialog_Notice(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,raw: null == raw ? _self.raw : raw // ignore: cast_nullable_to_non_nullable
as String,inputRequired: null == inputRequired ? _self.inputRequired : inputRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class Dialog_Processing extends Dialog {
  const Dialog_Processing(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Dialog_Processing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Dialog.processing()';
}


}




/// @nodoc


class Dialog_CourseRefusal extends Dialog {
  const Dialog_CourseRefusal({required  List<String> reasons, required  List<Requisite> requisites, required this.directorApproval}): _reasons = reasons,_requisites = requisites,super._();
  

 final  List<String> _reasons;
 List<String> get reasons {
  if (_reasons is EqualUnmodifiableListView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reasons);
}

 final  List<Requisite> _requisites;
 List<Requisite> get requisites {
  if (_requisites is EqualUnmodifiableListView) return _requisites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requisites);
}

 final  bool directorApproval;

/// Create a copy of Dialog
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Dialog_CourseRefusalCopyWith<Dialog_CourseRefusal> get copyWith => _$Dialog_CourseRefusalCopyWithImpl<Dialog_CourseRefusal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Dialog_CourseRefusal&&const DeepCollectionEquality().equals(other.reasons, _reasons)&&const DeepCollectionEquality().equals(other.requisites, _requisites)&&(identical(other.directorApproval, directorApproval) || other.directorApproval == directorApproval));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_reasons),const DeepCollectionEquality().hash(_requisites),directorApproval);
}

@override
String toString() {
    return 'Dialog.courseRefusal(reasons: $reasons, requisites: $requisites, directorApproval: $directorApproval)';
}


}

/// @nodoc
abstract mixin class $Dialog_CourseRefusalCopyWith<$Res> implements $DialogCopyWith<$Res> {
  factory $Dialog_CourseRefusalCopyWith(Dialog_CourseRefusal value, $Res Function(Dialog_CourseRefusal) _then) = _$Dialog_CourseRefusalCopyWithImpl;
@useResult
$Res call({
 List<String> reasons, List<Requisite> requisites, bool directorApproval
});




}
/// @nodoc
class _$Dialog_CourseRefusalCopyWithImpl<$Res>
    implements $Dialog_CourseRefusalCopyWith<$Res> {
  _$Dialog_CourseRefusalCopyWithImpl(this._self, this._then);

  final Dialog_CourseRefusal _self;
  final $Res Function(Dialog_CourseRefusal) _then;

/// Create a copy of Dialog
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reasons = null,Object? requisites = null,Object? directorApproval = null,}) {
  return _then(Dialog_CourseRefusal(
reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as List<String>,requisites: null == requisites ? _self._requisites : requisites // ignore: cast_nullable_to_non_nullable
as List<Requisite>,directorApproval: null == directorApproval ? _self.directorApproval : directorApproval // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MatriculaMode {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatriculaMode()';
}


}

/// @nodoc
class $MatriculaModeCopyWith<$Res>  {
$MatriculaModeCopyWith(MatriculaMode _, $Res Function(MatriculaMode) __);
}


/// Adds pattern-matching-related methods to [MatriculaMode].
extension MatriculaModePatterns on MatriculaMode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MatriculaMode_Actions value)?  actions,TResult Function( MatriculaMode_Bajas value)?  bajas,TResult Function( MatriculaMode_Altas value)?  altas,TResult Function( MatriculaMode_Cambio value)?  cambio,TResult Function( MatriculaMode_Section value)?  section,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MatriculaMode_Actions() when actions != null:
return actions(_that);case MatriculaMode_Bajas() when bajas != null:
return bajas(_that);case MatriculaMode_Altas() when altas != null:
return altas(_that);case MatriculaMode_Cambio() when cambio != null:
return cambio(_that);case MatriculaMode_Section() when section != null:
return section(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MatriculaMode_Actions value)  actions,required TResult Function( MatriculaMode_Bajas value)  bajas,required TResult Function( MatriculaMode_Altas value)  altas,required TResult Function( MatriculaMode_Cambio value)  cambio,required TResult Function( MatriculaMode_Section value)  section,}){
final _that = this;
switch (_that) {
case MatriculaMode_Actions():
return actions(_that);case MatriculaMode_Bajas():
return bajas(_that);case MatriculaMode_Altas():
return altas(_that);case MatriculaMode_Cambio():
return cambio(_that);case MatriculaMode_Section():
return section(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MatriculaMode_Actions value)?  actions,TResult? Function( MatriculaMode_Bajas value)?  bajas,TResult? Function( MatriculaMode_Altas value)?  altas,TResult? Function( MatriculaMode_Cambio value)?  cambio,TResult? Function( MatriculaMode_Section value)?  section,}){
final _that = this;
switch (_that) {
case MatriculaMode_Actions() when actions != null:
return actions(_that);case MatriculaMode_Bajas() when bajas != null:
return bajas(_that);case MatriculaMode_Altas() when altas != null:
return altas(_that);case MatriculaMode_Cambio() when cambio != null:
return cambio(_that);case MatriculaMode_Section() when section != null:
return section(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<MenuOption> options)?  actions,TResult Function()?  bajas,TResult Function()?  altas,TResult Function()?  cambio,TResult Function( String course,  List<PanelSection> sections)?  section,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MatriculaMode_Actions() when actions != null:
return actions(_that.options);case MatriculaMode_Bajas() when bajas != null:
return bajas();case MatriculaMode_Altas() when altas != null:
return altas();case MatriculaMode_Cambio() when cambio != null:
return cambio();case MatriculaMode_Section() when section != null:
return section(_that.course,_that.sections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<MenuOption> options)  actions,required TResult Function()  bajas,required TResult Function()  altas,required TResult Function()  cambio,required TResult Function( String course,  List<PanelSection> sections)  section,}) {final _that = this;
switch (_that) {
case MatriculaMode_Actions():
return actions(_that.options);case MatriculaMode_Bajas():
return bajas();case MatriculaMode_Altas():
return altas();case MatriculaMode_Cambio():
return cambio();case MatriculaMode_Section():
return section(_that.course,_that.sections);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<MenuOption> options)?  actions,TResult? Function()?  bajas,TResult? Function()?  altas,TResult? Function()?  cambio,TResult? Function( String course,  List<PanelSection> sections)?  section,}) {final _that = this;
switch (_that) {
case MatriculaMode_Actions() when actions != null:
return actions(_that.options);case MatriculaMode_Bajas() when bajas != null:
return bajas();case MatriculaMode_Altas() when altas != null:
return altas();case MatriculaMode_Cambio() when cambio != null:
return cambio();case MatriculaMode_Section() when section != null:
return section(_that.course,_that.sections);case _:
  return null;

}
}

}

/// @nodoc


class MatriculaMode_Actions extends MatriculaMode {
  const MatriculaMode_Actions({required  List<MenuOption> options}): _options = options,super._();
  

 final  List<MenuOption> _options;
 List<MenuOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}


/// Create a copy of MatriculaMode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatriculaMode_ActionsCopyWith<MatriculaMode_Actions> get copyWith => _$MatriculaMode_ActionsCopyWithImpl<MatriculaMode_Actions>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode_Actions&&const DeepCollectionEquality().equals(other.options, _options));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_options));
}

@override
String toString() {
    return 'MatriculaMode.actions(options: $options)';
}


}

/// @nodoc
abstract mixin class $MatriculaMode_ActionsCopyWith<$Res> implements $MatriculaModeCopyWith<$Res> {
  factory $MatriculaMode_ActionsCopyWith(MatriculaMode_Actions value, $Res Function(MatriculaMode_Actions) _then) = _$MatriculaMode_ActionsCopyWithImpl;
@useResult
$Res call({
 List<MenuOption> options
});




}
/// @nodoc
class _$MatriculaMode_ActionsCopyWithImpl<$Res>
    implements $MatriculaMode_ActionsCopyWith<$Res> {
  _$MatriculaMode_ActionsCopyWithImpl(this._self, this._then);

  final MatriculaMode_Actions _self;
  final $Res Function(MatriculaMode_Actions) _then;

/// Create a copy of MatriculaMode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? options = null,}) {
  return _then(MatriculaMode_Actions(
options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<MenuOption>,
  ));
}


}

/// @nodoc


class MatriculaMode_Bajas extends MatriculaMode {
  const MatriculaMode_Bajas(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode_Bajas);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatriculaMode.bajas()';
}


}




/// @nodoc


class MatriculaMode_Altas extends MatriculaMode {
  const MatriculaMode_Altas(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode_Altas);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatriculaMode.altas()';
}


}




/// @nodoc


class MatriculaMode_Cambio extends MatriculaMode {
  const MatriculaMode_Cambio(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode_Cambio);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatriculaMode.cambio()';
}


}




/// @nodoc


class MatriculaMode_Section extends MatriculaMode {
  const MatriculaMode_Section({required this.course, required  List<PanelSection> sections}): _sections = sections,super._();
  

 final  String course;
 final  List<PanelSection> _sections;
 List<PanelSection> get sections {
  if (_sections is EqualUnmodifiableListView) return _sections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sections);
}


/// Create a copy of MatriculaMode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatriculaMode_SectionCopyWith<MatriculaMode_Section> get copyWith => _$MatriculaMode_SectionCopyWithImpl<MatriculaMode_Section>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatriculaMode_Section&&(identical(other.course, course) || other.course == course)&&const DeepCollectionEquality().equals(other.sections, _sections));
}


@override
int get hashCode {
    return Object.hash(runtimeType,course,const DeepCollectionEquality().hash(_sections));
}

@override
String toString() {
    return 'MatriculaMode.section(course: $course, sections: $sections)';
}


}

/// @nodoc
abstract mixin class $MatriculaMode_SectionCopyWith<$Res> implements $MatriculaModeCopyWith<$Res> {
  factory $MatriculaMode_SectionCopyWith(MatriculaMode_Section value, $Res Function(MatriculaMode_Section) _then) = _$MatriculaMode_SectionCopyWithImpl;
@useResult
$Res call({
 String course, List<PanelSection> sections
});




}
/// @nodoc
class _$MatriculaMode_SectionCopyWithImpl<$Res>
    implements $MatriculaMode_SectionCopyWith<$Res> {
  _$MatriculaMode_SectionCopyWithImpl(this._self, this._then);

  final MatriculaMode_Section _self;
  final $Res Function(MatriculaMode_Section) _then;

/// Create a copy of MatriculaMode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? course = null,Object? sections = null,}) {
  return _then(MatriculaMode_Section(
course: null == course ? _self.course : course // ignore: cast_nullable_to_non_nullable
as String,sections: null == sections ? _self._sections : sections // ignore: cast_nullable_to_non_nullable
as List<PanelSection>,
  ));
}


}

/// @nodoc
mixin _$TuiScreen {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TuiScreen()';
}


}

/// @nodoc
class $TuiScreenCopyWith<$Res>  {
$TuiScreenCopyWith(TuiScreen _, $Res Function(TuiScreen) __);
}


/// Adds pattern-matching-related methods to [TuiScreen].
extension TuiScreenPatterns on TuiScreen {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TuiScreen_Menu value)?  menu,TResult Function( TuiScreen_Login value)?  login,TResult Function( TuiScreen_Matricula value)?  matricula,TResult Function( TuiScreen_CourseResults value)?  courseResults,TResult Function( TuiScreen_ConfirmedSchedule value)?  confirmedSchedule,TResult Function( TuiScreen_WeeklySchedule value)?  weeklySchedule,TResult Function( TuiScreen_Search value)?  search,TResult Function( TuiScreen_Curriculum value)?  curriculum,TResult Function( TuiScreen_Disconnected value)?  disconnected,TResult Function( TuiScreen_Unknown value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TuiScreen_Menu() when menu != null:
return menu(_that);case TuiScreen_Login() when login != null:
return login(_that);case TuiScreen_Matricula() when matricula != null:
return matricula(_that);case TuiScreen_CourseResults() when courseResults != null:
return courseResults(_that);case TuiScreen_ConfirmedSchedule() when confirmedSchedule != null:
return confirmedSchedule(_that);case TuiScreen_WeeklySchedule() when weeklySchedule != null:
return weeklySchedule(_that);case TuiScreen_Search() when search != null:
return search(_that);case TuiScreen_Curriculum() when curriculum != null:
return curriculum(_that);case TuiScreen_Disconnected() when disconnected != null:
return disconnected(_that);case TuiScreen_Unknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TuiScreen_Menu value)  menu,required TResult Function( TuiScreen_Login value)  login,required TResult Function( TuiScreen_Matricula value)  matricula,required TResult Function( TuiScreen_CourseResults value)  courseResults,required TResult Function( TuiScreen_ConfirmedSchedule value)  confirmedSchedule,required TResult Function( TuiScreen_WeeklySchedule value)  weeklySchedule,required TResult Function( TuiScreen_Search value)  search,required TResult Function( TuiScreen_Curriculum value)  curriculum,required TResult Function( TuiScreen_Disconnected value)  disconnected,required TResult Function( TuiScreen_Unknown value)  unknown,}){
final _that = this;
switch (_that) {
case TuiScreen_Menu():
return menu(_that);case TuiScreen_Login():
return login(_that);case TuiScreen_Matricula():
return matricula(_that);case TuiScreen_CourseResults():
return courseResults(_that);case TuiScreen_ConfirmedSchedule():
return confirmedSchedule(_that);case TuiScreen_WeeklySchedule():
return weeklySchedule(_that);case TuiScreen_Search():
return search(_that);case TuiScreen_Curriculum():
return curriculum(_that);case TuiScreen_Disconnected():
return disconnected(_that);case TuiScreen_Unknown():
return unknown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TuiScreen_Menu value)?  menu,TResult? Function( TuiScreen_Login value)?  login,TResult? Function( TuiScreen_Matricula value)?  matricula,TResult? Function( TuiScreen_CourseResults value)?  courseResults,TResult? Function( TuiScreen_ConfirmedSchedule value)?  confirmedSchedule,TResult? Function( TuiScreen_WeeklySchedule value)?  weeklySchedule,TResult? Function( TuiScreen_Search value)?  search,TResult? Function( TuiScreen_Curriculum value)?  curriculum,TResult? Function( TuiScreen_Disconnected value)?  disconnected,TResult? Function( TuiScreen_Unknown value)?  unknown,}){
final _that = this;
switch (_that) {
case TuiScreen_Menu() when menu != null:
return menu(_that);case TuiScreen_Login() when login != null:
return login(_that);case TuiScreen_Matricula() when matricula != null:
return matricula(_that);case TuiScreen_CourseResults() when courseResults != null:
return courseResults(_that);case TuiScreen_ConfirmedSchedule() when confirmedSchedule != null:
return confirmedSchedule(_that);case TuiScreen_WeeklySchedule() when weeklySchedule != null:
return weeklySchedule(_that);case TuiScreen_Search() when search != null:
return search(_that);case TuiScreen_Curriculum() when curriculum != null:
return curriculum(_that);case TuiScreen_Disconnected() when disconnected != null:
return disconnected(_that);case TuiScreen_Unknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( MenuScreen field0)?  menu,TResult Function( LoginScreen field0)?  login,TResult Function( MatriculaScreen field0)?  matricula,TResult Function( CourseResultsScreen field0)?  courseResults,TResult Function( ConfirmedScheduleScreen field0)?  confirmedSchedule,TResult Function( WeeklyScheduleScreen field0)?  weeklySchedule,TResult Function( SearchScreen field0)?  search,TResult Function( CurriculumScreen field0)?  curriculum,TResult Function()?  disconnected,TResult Function( UnknownScreen field0)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TuiScreen_Menu() when menu != null:
return menu(_that.field0);case TuiScreen_Login() when login != null:
return login(_that.field0);case TuiScreen_Matricula() when matricula != null:
return matricula(_that.field0);case TuiScreen_CourseResults() when courseResults != null:
return courseResults(_that.field0);case TuiScreen_ConfirmedSchedule() when confirmedSchedule != null:
return confirmedSchedule(_that.field0);case TuiScreen_WeeklySchedule() when weeklySchedule != null:
return weeklySchedule(_that.field0);case TuiScreen_Search() when search != null:
return search(_that.field0);case TuiScreen_Curriculum() when curriculum != null:
return curriculum(_that.field0);case TuiScreen_Disconnected() when disconnected != null:
return disconnected();case TuiScreen_Unknown() when unknown != null:
return unknown(_that.field0);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( MenuScreen field0)  menu,required TResult Function( LoginScreen field0)  login,required TResult Function( MatriculaScreen field0)  matricula,required TResult Function( CourseResultsScreen field0)  courseResults,required TResult Function( ConfirmedScheduleScreen field0)  confirmedSchedule,required TResult Function( WeeklyScheduleScreen field0)  weeklySchedule,required TResult Function( SearchScreen field0)  search,required TResult Function( CurriculumScreen field0)  curriculum,required TResult Function()  disconnected,required TResult Function( UnknownScreen field0)  unknown,}) {final _that = this;
switch (_that) {
case TuiScreen_Menu():
return menu(_that.field0);case TuiScreen_Login():
return login(_that.field0);case TuiScreen_Matricula():
return matricula(_that.field0);case TuiScreen_CourseResults():
return courseResults(_that.field0);case TuiScreen_ConfirmedSchedule():
return confirmedSchedule(_that.field0);case TuiScreen_WeeklySchedule():
return weeklySchedule(_that.field0);case TuiScreen_Search():
return search(_that.field0);case TuiScreen_Curriculum():
return curriculum(_that.field0);case TuiScreen_Disconnected():
return disconnected();case TuiScreen_Unknown():
return unknown(_that.field0);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( MenuScreen field0)?  menu,TResult? Function( LoginScreen field0)?  login,TResult? Function( MatriculaScreen field0)?  matricula,TResult? Function( CourseResultsScreen field0)?  courseResults,TResult? Function( ConfirmedScheduleScreen field0)?  confirmedSchedule,TResult? Function( WeeklyScheduleScreen field0)?  weeklySchedule,TResult? Function( SearchScreen field0)?  search,TResult? Function( CurriculumScreen field0)?  curriculum,TResult? Function()?  disconnected,TResult? Function( UnknownScreen field0)?  unknown,}) {final _that = this;
switch (_that) {
case TuiScreen_Menu() when menu != null:
return menu(_that.field0);case TuiScreen_Login() when login != null:
return login(_that.field0);case TuiScreen_Matricula() when matricula != null:
return matricula(_that.field0);case TuiScreen_CourseResults() when courseResults != null:
return courseResults(_that.field0);case TuiScreen_ConfirmedSchedule() when confirmedSchedule != null:
return confirmedSchedule(_that.field0);case TuiScreen_WeeklySchedule() when weeklySchedule != null:
return weeklySchedule(_that.field0);case TuiScreen_Search() when search != null:
return search(_that.field0);case TuiScreen_Curriculum() when curriculum != null:
return curriculum(_that.field0);case TuiScreen_Disconnected() when disconnected != null:
return disconnected();case TuiScreen_Unknown() when unknown != null:
return unknown(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class TuiScreen_Menu extends TuiScreen {
  const TuiScreen_Menu(this.field0): super._();
  

 final  MenuScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_MenuCopyWith<TuiScreen_Menu> get copyWith => _$TuiScreen_MenuCopyWithImpl<TuiScreen_Menu>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Menu&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.menu(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_MenuCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_MenuCopyWith(TuiScreen_Menu value, $Res Function(TuiScreen_Menu) _then) = _$TuiScreen_MenuCopyWithImpl;
@useResult
$Res call({
 MenuScreen field0
});




}
/// @nodoc
class _$TuiScreen_MenuCopyWithImpl<$Res>
    implements $TuiScreen_MenuCopyWith<$Res> {
  _$TuiScreen_MenuCopyWithImpl(this._self, this._then);

  final TuiScreen_Menu _self;
  final $Res Function(TuiScreen_Menu) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Menu(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as MenuScreen,
  ));
}


}

/// @nodoc


class TuiScreen_Login extends TuiScreen {
  const TuiScreen_Login(this.field0): super._();
  

 final  LoginScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_LoginCopyWith<TuiScreen_Login> get copyWith => _$TuiScreen_LoginCopyWithImpl<TuiScreen_Login>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Login&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.login(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_LoginCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_LoginCopyWith(TuiScreen_Login value, $Res Function(TuiScreen_Login) _then) = _$TuiScreen_LoginCopyWithImpl;
@useResult
$Res call({
 LoginScreen field0
});




}
/// @nodoc
class _$TuiScreen_LoginCopyWithImpl<$Res>
    implements $TuiScreen_LoginCopyWith<$Res> {
  _$TuiScreen_LoginCopyWithImpl(this._self, this._then);

  final TuiScreen_Login _self;
  final $Res Function(TuiScreen_Login) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Login(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as LoginScreen,
  ));
}


}

/// @nodoc


class TuiScreen_Matricula extends TuiScreen {
  const TuiScreen_Matricula(this.field0): super._();
  

 final  MatriculaScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_MatriculaCopyWith<TuiScreen_Matricula> get copyWith => _$TuiScreen_MatriculaCopyWithImpl<TuiScreen_Matricula>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Matricula&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.matricula(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_MatriculaCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_MatriculaCopyWith(TuiScreen_Matricula value, $Res Function(TuiScreen_Matricula) _then) = _$TuiScreen_MatriculaCopyWithImpl;
@useResult
$Res call({
 MatriculaScreen field0
});




}
/// @nodoc
class _$TuiScreen_MatriculaCopyWithImpl<$Res>
    implements $TuiScreen_MatriculaCopyWith<$Res> {
  _$TuiScreen_MatriculaCopyWithImpl(this._self, this._then);

  final TuiScreen_Matricula _self;
  final $Res Function(TuiScreen_Matricula) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Matricula(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as MatriculaScreen,
  ));
}


}

/// @nodoc


class TuiScreen_CourseResults extends TuiScreen {
  const TuiScreen_CourseResults(this.field0): super._();
  

 final  CourseResultsScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_CourseResultsCopyWith<TuiScreen_CourseResults> get copyWith => _$TuiScreen_CourseResultsCopyWithImpl<TuiScreen_CourseResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_CourseResults&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.courseResults(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_CourseResultsCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_CourseResultsCopyWith(TuiScreen_CourseResults value, $Res Function(TuiScreen_CourseResults) _then) = _$TuiScreen_CourseResultsCopyWithImpl;
@useResult
$Res call({
 CourseResultsScreen field0
});




}
/// @nodoc
class _$TuiScreen_CourseResultsCopyWithImpl<$Res>
    implements $TuiScreen_CourseResultsCopyWith<$Res> {
  _$TuiScreen_CourseResultsCopyWithImpl(this._self, this._then);

  final TuiScreen_CourseResults _self;
  final $Res Function(TuiScreen_CourseResults) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_CourseResults(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as CourseResultsScreen,
  ));
}


}

/// @nodoc


class TuiScreen_ConfirmedSchedule extends TuiScreen {
  const TuiScreen_ConfirmedSchedule(this.field0): super._();
  

 final  ConfirmedScheduleScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_ConfirmedScheduleCopyWith<TuiScreen_ConfirmedSchedule> get copyWith => _$TuiScreen_ConfirmedScheduleCopyWithImpl<TuiScreen_ConfirmedSchedule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_ConfirmedSchedule&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.confirmedSchedule(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_ConfirmedScheduleCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_ConfirmedScheduleCopyWith(TuiScreen_ConfirmedSchedule value, $Res Function(TuiScreen_ConfirmedSchedule) _then) = _$TuiScreen_ConfirmedScheduleCopyWithImpl;
@useResult
$Res call({
 ConfirmedScheduleScreen field0
});




}
/// @nodoc
class _$TuiScreen_ConfirmedScheduleCopyWithImpl<$Res>
    implements $TuiScreen_ConfirmedScheduleCopyWith<$Res> {
  _$TuiScreen_ConfirmedScheduleCopyWithImpl(this._self, this._then);

  final TuiScreen_ConfirmedSchedule _self;
  final $Res Function(TuiScreen_ConfirmedSchedule) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_ConfirmedSchedule(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as ConfirmedScheduleScreen,
  ));
}


}

/// @nodoc


class TuiScreen_WeeklySchedule extends TuiScreen {
  const TuiScreen_WeeklySchedule(this.field0): super._();
  

 final  WeeklyScheduleScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_WeeklyScheduleCopyWith<TuiScreen_WeeklySchedule> get copyWith => _$TuiScreen_WeeklyScheduleCopyWithImpl<TuiScreen_WeeklySchedule>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_WeeklySchedule&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.weeklySchedule(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_WeeklyScheduleCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_WeeklyScheduleCopyWith(TuiScreen_WeeklySchedule value, $Res Function(TuiScreen_WeeklySchedule) _then) = _$TuiScreen_WeeklyScheduleCopyWithImpl;
@useResult
$Res call({
 WeeklyScheduleScreen field0
});




}
/// @nodoc
class _$TuiScreen_WeeklyScheduleCopyWithImpl<$Res>
    implements $TuiScreen_WeeklyScheduleCopyWith<$Res> {
  _$TuiScreen_WeeklyScheduleCopyWithImpl(this._self, this._then);

  final TuiScreen_WeeklySchedule _self;
  final $Res Function(TuiScreen_WeeklySchedule) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_WeeklySchedule(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as WeeklyScheduleScreen,
  ));
}


}

/// @nodoc


class TuiScreen_Search extends TuiScreen {
  const TuiScreen_Search(this.field0): super._();
  

 final  SearchScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_SearchCopyWith<TuiScreen_Search> get copyWith => _$TuiScreen_SearchCopyWithImpl<TuiScreen_Search>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Search&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.search(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_SearchCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_SearchCopyWith(TuiScreen_Search value, $Res Function(TuiScreen_Search) _then) = _$TuiScreen_SearchCopyWithImpl;
@useResult
$Res call({
 SearchScreen field0
});




}
/// @nodoc
class _$TuiScreen_SearchCopyWithImpl<$Res>
    implements $TuiScreen_SearchCopyWith<$Res> {
  _$TuiScreen_SearchCopyWithImpl(this._self, this._then);

  final TuiScreen_Search _self;
  final $Res Function(TuiScreen_Search) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Search(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as SearchScreen,
  ));
}


}

/// @nodoc


class TuiScreen_Curriculum extends TuiScreen {
  const TuiScreen_Curriculum(this.field0): super._();
  

 final  CurriculumScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_CurriculumCopyWith<TuiScreen_Curriculum> get copyWith => _$TuiScreen_CurriculumCopyWithImpl<TuiScreen_Curriculum>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Curriculum&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.curriculum(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_CurriculumCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_CurriculumCopyWith(TuiScreen_Curriculum value, $Res Function(TuiScreen_Curriculum) _then) = _$TuiScreen_CurriculumCopyWithImpl;
@useResult
$Res call({
 CurriculumScreen field0
});




}
/// @nodoc
class _$TuiScreen_CurriculumCopyWithImpl<$Res>
    implements $TuiScreen_CurriculumCopyWith<$Res> {
  _$TuiScreen_CurriculumCopyWithImpl(this._self, this._then);

  final TuiScreen_Curriculum _self;
  final $Res Function(TuiScreen_Curriculum) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Curriculum(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as CurriculumScreen,
  ));
}


}

/// @nodoc


class TuiScreen_Disconnected extends TuiScreen {
  const TuiScreen_Disconnected(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Disconnected);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TuiScreen.disconnected()';
}


}




/// @nodoc


class TuiScreen_Unknown extends TuiScreen {
  const TuiScreen_Unknown(this.field0): super._();
  

 final  UnknownScreen field0;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TuiScreen_UnknownCopyWith<TuiScreen_Unknown> get copyWith => _$TuiScreen_UnknownCopyWithImpl<TuiScreen_Unknown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TuiScreen_Unknown&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field0);
}

@override
String toString() {
    return 'TuiScreen.unknown(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $TuiScreen_UnknownCopyWith<$Res> implements $TuiScreenCopyWith<$Res> {
  factory $TuiScreen_UnknownCopyWith(TuiScreen_Unknown value, $Res Function(TuiScreen_Unknown) _then) = _$TuiScreen_UnknownCopyWithImpl;
@useResult
$Res call({
 UnknownScreen field0
});




}
/// @nodoc
class _$TuiScreen_UnknownCopyWithImpl<$Res>
    implements $TuiScreen_UnknownCopyWith<$Res> {
  _$TuiScreen_UnknownCopyWithImpl(this._self, this._then);

  final TuiScreen_Unknown _self;
  final $Res Function(TuiScreen_Unknown) _then;

/// Create a copy of TuiScreen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(TuiScreen_Unknown(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as UnknownScreen,
  ));
}


}

// dart format on
