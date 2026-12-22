import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:vidngine/models/datasource.dart';

class ThumbnailController {
  Uint8List? thumbnailVtt;
  String? thumbnailVttBaseUrl;

  void clear() {
    thumbnailVtt = null;
    thumbnailVttBaseUrl = null;
  }

  Future<void> loadThumbnail(Datasource? datasource) async {
    clear();
    if (datasource?.thumbnailVttUrl != null) {
      try {
        final vttUrl = datasource!.thumbnailVttUrl!;
        final response = await http.get(Uri.parse(vttUrl), headers: datasource.headers);
        if (response.statusCode == 200) {
          thumbnailVtt = response.bodyBytes;
          final lastSlash = vttUrl.lastIndexOf('/');
          thumbnailVttBaseUrl = lastSlash > 0 ? "${vttUrl.substring(0, lastSlash)}/" : null;
        }
      } catch (_) {}
    }
  }

  void dispose() {
    clear();
  }
}
