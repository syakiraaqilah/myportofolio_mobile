import 'package:json_annotation/json_annotation.dart';
part 'experience.g.dart';

/// Pengalaman portfolio yang disinkronkan dengan Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.startedAt,
    this.endedAt,
    this.thumbnail = '',
    this.startedAtDisplay = '',
    this.endedAtDisplay = '',
    this.isOngoing = false,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  static const Map<String, String> categoryLabels = {
    'full-time': 'Full-Time',
    'part-time': 'Part-Time',
    'internship': 'Internship',
    'freelance': 'Freelance',
    'volunteer': 'Volunteer',
    'research': 'Research',
  };

  /// Label yang enak dibaca, mis. 'full-time' -> 'Full-Time'
  String get categoryLabel => categoryLabels[category] ?? category;

  /// '2024-01-01T00:00:00Z' -> '2024-01-01'
  String get startedDate =>
      startedAt.length >= 10 ? startedAt.substring(0, 10) : startedAt;

  /// null -> 'Present'
  String get endedDate => (endedAt == null || endedAt!.length < 10)
      ? 'Present'
      : endedAt!.substring(0, 10);

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  final String startedAt;
  final String? endedAt;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String startedAtDisplay;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String endedAtDisplay;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
