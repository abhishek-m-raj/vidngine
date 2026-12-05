class SubtitleTrack {
  final String id;
  final String? title;
  final String? language;
  final String? data;
  final String? uri;

  const SubtitleTrack(this.id, this.title, this.language, {this.data, this.uri});

  factory SubtitleTrack.auto() => const SubtitleTrack('auto', 'auto', null);
  factory SubtitleTrack.no() => const SubtitleTrack('no', 'no', null);

  factory SubtitleTrack.data(String data, {String? title, String? language, String? uri}) =>
      SubtitleTrack(uri ?? 'data_${data.hashCode}', title, language, data: data, uri: uri);

  factory SubtitleTrack.uri(String uri, {String? title, String? language, String? data}) =>
      SubtitleTrack(uri, title, language, uri: uri, data: data);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SubtitleTrack) return false;
    if (id == other.id) return true;
    if (uri != null && other.uri != null && uri == other.uri) return true;
    if (title != null && other.title != null && title == other.title && language == other.language) return true;
    return false;
  }

  @override
  int get hashCode => id.hashCode;
}
