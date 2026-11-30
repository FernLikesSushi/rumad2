// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Course {

 String get courseCode; String get section;/// Empty when no room is assigned yet.
 String get room; String get schedule; int get credits;/// Null when no professor is assigned yet.
 String? get professor; List<Meeting> get meetings;
/// Create a copy of Course
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CourseCopyWith<Course> get copyWith => _$CourseCopyWithImpl<Course>(this as Course, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Course;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Course&&(identical(other.courseCode, _this.courseCode) || other.courseCode == _this.courseCode)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.room, _this.room) || other.room == _this.room)&&(identical(other.schedule, _this.schedule) || other.schedule == _this.schedule)&&(identical(other.credits, _this.credits) || other.credits == _this.credits)&&(identical(other.professor, _this.professor) || other.professor == _this.professor)&&const DeepCollectionEquality().equals(other.meetings, _this.meetings));
}


@override
int get hashCode {
  final _this = this as Course;
  return Object.hash(runtimeType,_this.courseCode,_this.section,_this.room,_this.schedule,_this.credits,_this.professor,const DeepCollectionEquality().hash(_this.meetings));
}

@override
String toString() {
  final _this = this as Course;
  return 'Course(courseCode: ${_this.courseCode}, section: ${_this.section}, room: ${_this.room}, schedule: ${_this.schedule}, credits: ${_this.credits}, professor: ${_this.professor}, meetings: ${_this.meetings})';
}


}

/// @nodoc
abstract mixin class $CourseCopyWith<$Res>  {
  factory $CourseCopyWith(Course value, $Res Function(Course) _then) = _$CourseCopyWithImpl;
@useResult
$Res call({
 String courseCode, String section, String room, String schedule, int credits, String? professor, List<Meeting> meetings
});




}
/// @nodoc
class _$CourseCopyWithImpl<$Res>
    implements $CourseCopyWith<$Res> {
  _$CourseCopyWithImpl(this._self, this._then);

  final Course _self;
  final $Res Function(Course) _then;

/// Create a copy of Course
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? courseCode = null,Object? section = null,Object? room = null,Object? schedule = null,Object? credits = null,Object? professor = freezed,Object? meetings = null,}) {
  return _then(Course(
courseCode: null == courseCode ? _self.courseCode : courseCode // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,room: null == room ? _self.room : room // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as String,credits: null == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as int,professor: freezed == professor ? _self.professor : professor // ignore: cast_nullable_to_non_nullable
as String?,meetings: null == meetings ? _self.meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<Meeting>,
  ));
}

}


/// Adds pattern-matching-related methods to [Course].
extension CoursePatterns on Course {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Course value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Course() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Course value)  $default,){
final _that = this;
switch (_that) {
case _Course():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Course value)?  $default,){
final _that = this;
switch (_that) {
case _Course() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String courseCode,  String section,  String room,  String schedule,  int credits,  String? professor,  List<Meeting> meetings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Course() when $default != null:
return $default(_that.courseCode,_that.section,_that.room,_that.schedule,_that.credits,_that.professor,_that.meetings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String courseCode,  String section,  String room,  String schedule,  int credits,  String? professor,  List<Meeting> meetings)  $default,) {final _that = this;
switch (_that) {
case _Course():
return $default(_that.courseCode,_that.section,_that.room,_that.schedule,_that.credits,_that.professor,_that.meetings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String courseCode,  String section,  String room,  String schedule,  int credits,  String? professor,  List<Meeting> meetings)?  $default,) {final _that = this;
switch (_that) {
case _Course() when $default != null:
return $default(_that.courseCode,_that.section,_that.room,_that.schedule,_that.credits,_that.professor,_that.meetings);case _:
  return null;

}
}

}

/// @nodoc


class _Course extends Course {
  const _Course({required this.courseCode, required this.section, this.room = '', required this.schedule, required this.credits, this.professor,  List<Meeting> meetings = const []}): _meetings = meetings,super._();
  

@override final  String courseCode;
@override final  String section;
/// Empty when no room is assigned yet.
@override@JsonKey() final  String room;
@override final  String schedule;
@override final  int credits;
/// Null when no professor is assigned yet.
@override final  String? professor;
 final  List<Meeting> _meetings;
@override@JsonKey() List<Meeting> get meetings {
  if (_meetings is EqualUnmodifiableListView) return _meetings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meetings);
}


/// Create a copy of Course
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CourseCopyWith<_Course> get copyWith => __$CourseCopyWithImpl<_Course>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Course&&(identical(other.courseCode, courseCode) || other.courseCode == courseCode)&&(identical(other.section, section) || other.section == section)&&(identical(other.room, room) || other.room == room)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.credits, credits) || other.credits == credits)&&(identical(other.professor, professor) || other.professor == professor)&&const DeepCollectionEquality().equals(other.meetings, _meetings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,courseCode,section,room,schedule,credits,professor,const DeepCollectionEquality().hash(_meetings));
}

@override
String toString() {
    return 'Course(courseCode: $courseCode, section: $section, room: $room, schedule: $schedule, credits: $credits, professor: $professor, meetings: $meetings)';
}


}

/// @nodoc
abstract mixin class _$CourseCopyWith<$Res> implements $CourseCopyWith<$Res> {
  factory _$CourseCopyWith(_Course value, $Res Function(_Course) _then) = __$CourseCopyWithImpl;
@override @useResult
$Res call({
 String courseCode, String section, String room, String schedule, int credits, String? professor, List<Meeting> meetings
});




}
/// @nodoc
class __$CourseCopyWithImpl<$Res>
    implements _$CourseCopyWith<$Res> {
  __$CourseCopyWithImpl(this._self, this._then);

  final _Course _self;
  final $Res Function(_Course) _then;

/// Create a copy of Course
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? courseCode = null,Object? section = null,Object? room = null,Object? schedule = null,Object? credits = null,Object? professor = freezed,Object? meetings = null,}) {
  return _then(_Course(
courseCode: null == courseCode ? _self.courseCode : courseCode // ignore: cast_nullable_to_non_nullable
as String,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String,room: null == room ? _self.room : room // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as String,credits: null == credits ? _self.credits : credits // ignore: cast_nullable_to_non_nullable
as int,professor: freezed == professor ? _self.professor : professor // ignore: cast_nullable_to_non_nullable
as String?,meetings: null == meetings ? _self._meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<Meeting>,
  ));
}


}

/// @nodoc
mixin _$ClassProfile {

 List<Course> get courses;
/// Create a copy of ClassProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassProfileCopyWith<ClassProfile> get copyWith => _$ClassProfileCopyWithImpl<ClassProfile>(this as ClassProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClassProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassProfile&&const DeepCollectionEquality().equals(other.courses, _this.courses));
}


@override
int get hashCode {
  final _this = this as ClassProfile;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.courses));
}

@override
String toString() {
  final _this = this as ClassProfile;
  return 'ClassProfile(courses: ${_this.courses})';
}


}

/// @nodoc
abstract mixin class $ClassProfileCopyWith<$Res>  {
  factory $ClassProfileCopyWith(ClassProfile value, $Res Function(ClassProfile) _then) = _$ClassProfileCopyWithImpl;
@useResult
$Res call({
 List<Course> courses
});




}
/// @nodoc
class _$ClassProfileCopyWithImpl<$Res>
    implements $ClassProfileCopyWith<$Res> {
  _$ClassProfileCopyWithImpl(this._self, this._then);

  final ClassProfile _self;
  final $Res Function(ClassProfile) _then;

/// Create a copy of ClassProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? courses = null,}) {
  return _then(ClassProfile(
courses: null == courses ? _self.courses : courses // ignore: cast_nullable_to_non_nullable
as List<Course>,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassProfile].
extension ClassProfilePatterns on ClassProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassProfile value)  $default,){
final _that = this;
switch (_that) {
case _ClassProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ClassProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Course> courses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassProfile() when $default != null:
return $default(_that.courses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Course> courses)  $default,) {final _that = this;
switch (_that) {
case _ClassProfile():
return $default(_that.courses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Course> courses)?  $default,) {final _that = this;
switch (_that) {
case _ClassProfile() when $default != null:
return $default(_that.courses);case _:
  return null;

}
}

}

/// @nodoc


class _ClassProfile extends ClassProfile {
  const _ClassProfile({ List<Course> courses = const []}): _courses = courses,super._();
  

 final  List<Course> _courses;
@override@JsonKey() List<Course> get courses {
  if (_courses is EqualUnmodifiableListView) return _courses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_courses);
}


/// Create a copy of ClassProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassProfileCopyWith<_ClassProfile> get copyWith => __$ClassProfileCopyWithImpl<_ClassProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassProfile&&const DeepCollectionEquality().equals(other.courses, _courses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_courses));
}

@override
String toString() {
    return 'ClassProfile(courses: $courses)';
}


}

/// @nodoc
abstract mixin class _$ClassProfileCopyWith<$Res> implements $ClassProfileCopyWith<$Res> {
  factory _$ClassProfileCopyWith(_ClassProfile value, $Res Function(_ClassProfile) _then) = __$ClassProfileCopyWithImpl;
@override @useResult
$Res call({
 List<Course> courses
});




}
/// @nodoc
class __$ClassProfileCopyWithImpl<$Res>
    implements _$ClassProfileCopyWith<$Res> {
  __$ClassProfileCopyWithImpl(this._self, this._then);

  final _ClassProfile _self;
  final $Res Function(_ClassProfile) _then;

/// Create a copy of ClassProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? courses = null,}) {
  return _then(_ClassProfile(
courses: null == courses ? _self._courses : courses // ignore: cast_nullable_to_non_nullable
as List<Course>,
  ));
}


}

/// @nodoc
mixin _$ClassEditorState {

 Map<String, ClassProfile> get profiles; String? get selectedProfileName;
/// Create a copy of ClassEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassEditorStateCopyWith<ClassEditorState> get copyWith => _$ClassEditorStateCopyWithImpl<ClassEditorState>(this as ClassEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ClassEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassEditorState&&const DeepCollectionEquality().equals(other.profiles, _this.profiles)&&(identical(other.selectedProfileName, _this.selectedProfileName) || other.selectedProfileName == _this.selectedProfileName));
}


@override
int get hashCode {
  final _this = this as ClassEditorState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.profiles),_this.selectedProfileName);
}

@override
String toString() {
  final _this = this as ClassEditorState;
  return 'ClassEditorState(profiles: ${_this.profiles}, selectedProfileName: ${_this.selectedProfileName})';
}


}

/// @nodoc
abstract mixin class $ClassEditorStateCopyWith<$Res>  {
  factory $ClassEditorStateCopyWith(ClassEditorState value, $Res Function(ClassEditorState) _then) = _$ClassEditorStateCopyWithImpl;
@useResult
$Res call({
 Map<String, ClassProfile> profiles, String? selectedProfileName
});




}
/// @nodoc
class _$ClassEditorStateCopyWithImpl<$Res>
    implements $ClassEditorStateCopyWith<$Res> {
  _$ClassEditorStateCopyWithImpl(this._self, this._then);

  final ClassEditorState _self;
  final $Res Function(ClassEditorState) _then;

/// Create a copy of ClassEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profiles = null,Object? selectedProfileName = freezed,}) {
  return _then(ClassEditorState(
profiles: null == profiles ? _self.profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, ClassProfile>,selectedProfileName: freezed == selectedProfileName ? _self.selectedProfileName : selectedProfileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassEditorState].
extension ClassEditorStatePatterns on ClassEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassEditorState value)  $default,){
final _that = this;
switch (_that) {
case _ClassEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _ClassEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, ClassProfile> profiles,  String? selectedProfileName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassEditorState() when $default != null:
return $default(_that.profiles,_that.selectedProfileName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, ClassProfile> profiles,  String? selectedProfileName)  $default,) {final _that = this;
switch (_that) {
case _ClassEditorState():
return $default(_that.profiles,_that.selectedProfileName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, ClassProfile> profiles,  String? selectedProfileName)?  $default,) {final _that = this;
switch (_that) {
case _ClassEditorState() when $default != null:
return $default(_that.profiles,_that.selectedProfileName);case _:
  return null;

}
}

}

/// @nodoc


class _ClassEditorState extends ClassEditorState {
  const _ClassEditorState({ Map<String, ClassProfile> profiles = const {}, this.selectedProfileName}): _profiles = profiles,super._();
  

 final  Map<String, ClassProfile> _profiles;
@override@JsonKey() Map<String, ClassProfile> get profiles {
  if (_profiles is EqualUnmodifiableMapView) return _profiles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_profiles);
}

@override final  String? selectedProfileName;

/// Create a copy of ClassEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassEditorStateCopyWith<_ClassEditorState> get copyWith => __$ClassEditorStateCopyWithImpl<_ClassEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassEditorState&&const DeepCollectionEquality().equals(other.profiles, _profiles)&&(identical(other.selectedProfileName, selectedProfileName) || other.selectedProfileName == selectedProfileName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_profiles),selectedProfileName);
}

@override
String toString() {
    return 'ClassEditorState(profiles: $profiles, selectedProfileName: $selectedProfileName)';
}


}

/// @nodoc
abstract mixin class _$ClassEditorStateCopyWith<$Res> implements $ClassEditorStateCopyWith<$Res> {
  factory _$ClassEditorStateCopyWith(_ClassEditorState value, $Res Function(_ClassEditorState) _then) = __$ClassEditorStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, ClassProfile> profiles, String? selectedProfileName
});




}
/// @nodoc
class __$ClassEditorStateCopyWithImpl<$Res>
    implements _$ClassEditorStateCopyWith<$Res> {
  __$ClassEditorStateCopyWithImpl(this._self, this._then);

  final _ClassEditorState _self;
  final $Res Function(_ClassEditorState) _then;

/// Create a copy of ClassEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profiles = null,Object? selectedProfileName = freezed,}) {
  return _then(_ClassEditorState(
profiles: null == profiles ? _self._profiles : profiles // ignore: cast_nullable_to_non_nullable
as Map<String, ClassProfile>,selectedProfileName: freezed == selectedProfileName ? _self.selectedProfileName : selectedProfileName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
