import 'package:flutter/foundation.dart';

class VidProviderInfo {
  final String id;
  final String name;
  final String? iconUrl;
  final int? ranking;
  final List<String> features;
  final dynamic provider;

  const VidProviderInfo({
    required this.id,
    required this.name,
    this.iconUrl,
    this.ranking,
    this.features = const [],
    this.provider,
  });
}

class VidSourceType {
  final String id;
  final String name;

  const VidSourceType({required this.id, required this.name});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VidSourceType && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class VidProviderController {
  List<VidProviderInfo> providerInfo = [];
  List<String> subProviders = [];
  List<VidSourceType> srcTypes = [];

  String? coverImg;
  dynamic provider;
  String? subProvider;
  VidSourceType? srcType;

  bool hasDownload = false;
  bool isLocal = false;

  void Function(dynamic provider)? _changeProvider;
  void Function(String subProvider)? _changeSubProvider;
  void Function(VidSourceType srcType)? _changeSrcType;
  VoidCallback? onDownloadSelected;

  void registerCallbacks({
    required void Function(dynamic provider) changeProvider,
    required void Function(String subProvider) changeSubProvider,
    required void Function(VidSourceType srcType) changeSrcType,
    VoidCallback? onDownloadSelected,
  }) {
    _changeProvider = changeProvider;
    _changeSubProvider = changeSubProvider;
    _changeSrcType = changeSrcType;
    this.onDownloadSelected = onDownloadSelected;
  }

  void clearProvider() {
    isLocal = true;
    provider = null;
    subProvider = null;
    srcType = null;
    subProviders = [];
    srcTypes = [];
  }

  void setProviderInfo({
    String? coverImg,
    dynamic provider,
    String? subProvider,
    VidSourceType? srcType,
    List<VidProviderInfo>? providerInfo,
    List<String>? subProviders,
    List<VidSourceType>? srcTypes,
  }) {
    this.coverImg = coverImg ?? this.coverImg;
    this.provider = provider ?? this.provider;
    this.subProvider = subProvider ?? this.subProvider;
    this.srcType = srcType ?? this.srcType;
    this.providerInfo = providerInfo ?? this.providerInfo;
    this.subProviders = subProviders ?? this.subProviders;
    this.srcTypes = srcTypes ?? this.srcTypes;
    if (provider != null) isLocal = false;
  }

  void changeProvider(dynamic prov) {
    provider = prov;
    _changeProvider?.call(prov);
  }

  void changeSubProvider(String prov) {
    subProvider = prov;
    _changeSubProvider?.call(prov);
  }

  void changeSrcType(VidSourceType src) {
    srcType = src;
    _changeSrcType?.call(src);
  }
}
