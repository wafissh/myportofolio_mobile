import 'package:json_annotation/json_annotation.dart';

part 'project.g.dart';

/// Portfolio project synchronized with the Django REST Framework API.
///
/// The fields mirror `ProjectSerializer` from the Django backend.
@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  const Project({
    this.id,
    required this.title,
    this.slug = '',
    this.role = '',
    required this.description,
    this.thumbnail = '',
    this.thumbnailUrl = '',
    this.projectUrl = '',
    this.isFeatured = false,
    this.techStacks = const <int>[],
    this.techStackNames = const <String>[],
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String slug;
  final String role;
  final String description;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String thumbnailUrl;
  @JsonKey(defaultValue: '')
  final String projectUrl;
  @JsonKey(defaultValue: false)
  final bool isFeatured;
  @JsonKey(defaultValue: <int>[])
  final List<int> techStacks;
  @JsonKey(defaultValue: <String>[], includeToJson: false)
  final List<String> techStackNames;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ProjectToJson(this);
}
