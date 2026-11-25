import 'package:json_annotation/json_annotation.dart';
part 'project.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  final String id, title, description, techStack;
  final String? projectUrl, projectImageUrl;
  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.techStack,
    this.projectUrl,
    this.projectImageUrl,
  });
  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
  Map<String, dynamic> toJson() => _$ProjectToJson(this);
}
