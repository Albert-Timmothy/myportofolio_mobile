import 'package:json_annotation/json_annotation.dart';
part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String studyProgram;
  final String degree;
  const Education({
    this.id,
    required this.institution,
    required this.studyProgram,
    this.degree = 'S1',
  });
  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);
  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
