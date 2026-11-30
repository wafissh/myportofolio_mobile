import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Education entry synchronized with the Django REST Framework API.
///
/// The fields mirror `EducationSerializer` from the Django backend.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.title,
    required this.startedAt,
    this.endedAt,
    required this.educationLoc,
    this.isOngoing = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;
  final String title;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String educationLoc;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
