import 'track.dart';

abstract class Datasource {
  final String? title;
  final String? subtitle;
  final String? server;
  final List<VidTrack>? tracks;
  final Map<String, String>? headers;

  Datasource({this.title, this.subtitle, this.server, this.tracks, this.headers});

  String? get thumbnailVttUrl {
    try {
      return tracks?.firstWhere((i) => i.type == VidTrackType.thumbnail).url;
    } catch (_) {
      return null;
    }
  }
}

class SingleDatasource extends Datasource {
  final String url;
  SingleDatasource({
    super.title,
    super.subtitle,
    required super.server,
    required this.url,
    super.tracks,
    super.headers,
  });
}

class MultiDatasource extends Datasource {
  final Map<int, String> links;
  MultiDatasource({
    super.title,
    super.subtitle,
    required super.server,
    required this.links,
    super.tracks,
    super.headers,
  });
}

class FileDatasource extends Datasource {
  final String path;
  FileDatasource({
    super.title,
    super.subtitle,
    super.server,
    required this.path,
    super.tracks,
    super.headers,
  });
}

/// Extend this class to resolve custom links or providers (for example,
/// scraped stream URLs, signed tokens, or API-backed sources) into a normal
/// playable [Datasource] such as [SingleDatasource], [MultiDatasource], or
/// [FileDatasource].
abstract class CustomDatasource extends Datasource {
  CustomDatasource({
    super.title,
    super.subtitle,
    super.server,
    super.tracks,
    super.headers,
  });

  Future<Datasource> resolve();
}

