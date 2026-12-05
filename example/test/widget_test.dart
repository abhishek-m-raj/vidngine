import 'package:flutter_test/flutter_test.dart';
import 'package:example/models/media_item.dart';

void main() {
  test('MediaItem serialization and deserialization', () {
    final item = MediaItem(
      id: 'test_1',
      title: 'Test Video',
      source: 'https://example.com/video.mp4',
      isLocal: false,
      addedAt: DateTime(2026, 1, 1),
      subtitles: [
        SubtitleModel(
          label: 'English Sub',
          source: 'https://example.com/sub.vtt',
          isLocal: false,
        ),
      ],
    );

    final jsonMap = item.toJson();
    expect(jsonMap['id'], 'test_1');
    expect(jsonMap['title'], 'Test Video');

    final reconstructed = MediaItem.fromJson(jsonMap);
    expect(reconstructed.id, item.id);
    expect(reconstructed.title, item.title);
    expect(reconstructed.subtitles.length, 1);
    expect(reconstructed.subtitles.first.label, 'English Sub');
  });
}
