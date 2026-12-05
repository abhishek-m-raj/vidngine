import 'dart:convert';

class SubtitleModel {
  final String label;
  final String source;
  final bool isLocal;

  SubtitleModel({
    required this.label,
    required this.source,
    required this.isLocal,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'source': source,
        'isLocal': isLocal,
      };

  factory SubtitleModel.fromJson(Map<String, dynamic> json) => SubtitleModel(
        label: json['label'] as String? ?? 'Subtitle',
        source: json['source'] as String? ?? '',
        isLocal: json['isLocal'] as bool? ?? false,
      );
}

class MediaItem {
  final String id;
  final String title;
  final String source;
  final bool isLocal;
  final List<SubtitleModel> subtitles;
  final DateTime addedAt;
  final int lastPositionSeconds;

  MediaItem({
    required this.id,
    required this.title,
    required this.source,
    required this.isLocal,
    this.subtitles = const [],
    required this.addedAt,
    this.lastPositionSeconds = 0,
  });

  MediaItem copyWith({
    String? id,
    String? title,
    String? source,
    bool? isLocal,
    List<SubtitleModel>? subtitles,
    DateTime? addedAt,
    int? lastPositionSeconds,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      source: source ?? this.source,
      isLocal: isLocal ?? this.isLocal,
      subtitles: subtitles ?? this.subtitles,
      addedAt: addedAt ?? this.addedAt,
      lastPositionSeconds: lastPositionSeconds ?? this.lastPositionSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'source': source,
        'isLocal': isLocal,
        'subtitles': subtitles.map((s) => s.toJson()).toList(),
        'addedAt': addedAt.toIso8601String(),
        'lastPositionSeconds': lastPositionSeconds,
      };

  factory MediaItem.fromJson(Map<String, dynamic> json) => MediaItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Untitled Video',
        source: json['source'] as String? ?? '',
        isLocal: json['isLocal'] as bool? ?? false,
        subtitles: (json['subtitles'] as List<dynamic>?)
                ?.map((s) => SubtitleModel.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
        addedAt: DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
        lastPositionSeconds: json['lastPositionSeconds'] as int? ?? 0,
      );

  String toJsonString() => jsonEncode(toJson());

  factory MediaItem.fromJsonString(String source) =>
      MediaItem.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
