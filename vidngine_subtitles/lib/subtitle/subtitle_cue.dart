class SubtitleCue {
  final Duration start;
  final Duration end;
  final String text;

  SubtitleCue({required this.start, required this.end, required this.text});
}

List<SubtitleCue> parseSubtitles(String content) {
  final List<SubtitleCue> cues = [];
  final lines = content
      .replaceFirst('\uFEFF', '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');

  Duration? parseTime(String s) {
    final token = s.trim().split(RegExp(r'\s+')).first.replaceAll(',', '.');
    final parts = token.split(':');
    if (parts.isEmpty) return null;

    try {
      double seconds = 0;
      int minutes = 0;
      int hours = 0;

      if (parts.length == 3) {
        hours = int.parse(parts[0]);
        minutes = int.parse(parts[1]);
        seconds = double.parse(parts[2]);
      } else if (parts.length == 2) {
        minutes = int.parse(parts[0]);
        seconds = double.parse(parts[1]);
      } else {
        seconds = double.parse(parts[0]);
      }

      return Duration(
        hours: hours,
        minutes: minutes,
        seconds: seconds.truncate(),
        milliseconds: ((seconds - seconds.truncate()) * 1000).round(),
      );
    } catch (_) {
      return null;
    }
  }

  int i = 0;
  while (i < lines.length) {
    var line = lines[i].trim();
    if (line.isEmpty) {
      i++;
      continue;
    }

    if (line.contains('-->')) {
      final times = line.split('-->');
      if (times.length == 2) {
        final start = parseTime(times[0]);
        final end = parseTime(times[1]);
        if (start != null && end != null) {
          final List<String> textLines = [];
          i++;
          while (i < lines.length && lines[i].trim().isNotEmpty && !lines[i].contains('-->')) {
            textLines.add(lines[i].trim());
            i++;
          }
          final text = textLines.join('\n');
          final cleanText = text.replaceAll(RegExp(r'<[^>]*>'), '');
          cues.add(SubtitleCue(start: start, end: end, text: cleanText));
          continue;
        }
      }
    }
    i++;
  }

  return cues;
}
