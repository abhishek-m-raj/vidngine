import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';

import 'package:vidngine_ui/vidngine_ui.dart';
import 'package:vidngine_official/vidngine_official.dart';
import 'package:vidngine_media_kit/vidngine_media_kit.dart';

import 'models/media_item.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Vidngine player engine:
  // - MediaKit (mpv) backend for Desktop (Linux, Windows, macOS)
  // - Official video_player backend for Mobile / Web
  await Video.initialize(
    {
      PlatformType.android: VideoPlayerConfig(factory: () => OfficialPlayer()),
      PlatformType.iOS: VideoPlayerConfig(factory: () => OfficialPlayer()),
      PlatformType.macOS: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
      PlatformType.windows: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
      PlatformType.linux: VideoPlayerConfig(
        factory: () => MediaKitPlayer(),
        initialize: () async => MediaKitPlayer.initialize(),
      ),
    },
    webConfig: VideoPlayerConfig(factory: () => OfficialPlayer()),
  );

  runApp(const VidngineExampleApp());
}

class VidngineExampleApp extends StatelessWidget {
  const VidngineExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vidngine Test Suite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
          surface: const Color(0xFF0F172A),
        ),
        scaffoldBackgroundColor: const Color(0xFF090D16),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const MainPlayerScreen(),
    );
  }
}

class MainPlayerScreen extends StatefulWidget {
  const MainPlayerScreen({super.key});

  @override
  State<MainPlayerScreen> createState() => _MainPlayerScreenState();
}

class _MainPlayerScreenState extends State<MainPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final Player _player;
  late final Controller _controller;
  late final VidUiController _uiController;
  final StorageService _storageService = StorageService();

  List<MediaItem> _rememberedMedia = [];
  MediaItem? _currentMediaItem;
  bool _isLoading = false;

  // Controllers for Network Video Input
  final TextEditingController _networkVideoUrlController = TextEditingController();
  final TextEditingController _networkVideoTitleController = TextEditingController();

  // Controllers for Network Subtitle Input
  final TextEditingController _networkSubUrlController = TextEditingController();
  final TextEditingController _networkSubLabelController = TextEditingController();

  // Selected Local Subtitle file path
  String? _selectedLocalSubPath;

  late TabController _tabController;

  // Sample Demo Presets
  final List<MediaItem> _presetSamples = [
    MediaItem(
      id: 'sample_ed',
      title: 'Elephants Dream (MP4 + EN/AR/JA VTT Subtitles)',
      source: 'https://d2zihajmogu5jn.cloudfront.net/elephantsdream/ed_hd.mp4',
      isLocal: false,
      addedAt: DateTime.now(),
      subtitles: [
        SubtitleModel(
          label: 'English (VTT)',
          source:
              'https://d2zihajmogu5jn.cloudfront.net/elephantsdream/captions.en.vtt',
          isLocal: false,
        ),
        SubtitleModel(
          label: 'Arabic (VTT)',
          source:
              'https://d2zihajmogu5jn.cloudfront.net/elephantsdream/captions.ar.vtt',
          isLocal: false,
        ),
        SubtitleModel(
          label: 'Japanese (VTT)',
          source:
              'https://d2zihajmogu5jn.cloudfront.net/elephantsdream/captions.ja.vtt',
          isLocal: false,
        ),
      ],
    ),
    MediaItem(
      id: 'sample_bipbop_hls',
      title: 'Apple BipBop (HLS Multi-Quality + Audio + Sub)',
      source:
          'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8',
      isLocal: false,
      addedAt: DateTime.now(),
      subtitles: [],
    ),
    MediaItem(
      id: 'sample_mux_hls',
      title: 'Big Buck Bunny (HLS Multi-Quality 240p-1080p)',
      source: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      isLocal: false,
      addedAt: DateTime.now(),
      subtitles: [],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _player = Video.createPlayer();
    _controller = Controller(player: _player);
    _uiController = VidUiController(controller: _controller);

    _loadRememberedHistory();
  }

  Future<void> _loadRememberedHistory() async {
    final history = await _storageService.loadMediaHistory();
    setState(() {
      _rememberedMedia = history;
    });
  }

  @override
  void dispose() {
    _networkVideoUrlController.dispose();
    _networkVideoTitleController.dispose();
    _networkSubUrlController.dispose();
    _networkSubLabelController.dispose();
    _tabController.dispose();
    _uiController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Pick Video File from local disk
  Future<void> _pickLocalVideoFile() async {
    try {
      const typeGroup = XTypeGroup(
        label: 'Videos',
        extensions: ['mp4', 'mkv', 'avi', 'webm', 'mov', 'flv', 'ts'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);

      if (file != null) {
        final filePath = file.path;
        final fileName = file.name;

        List<SubtitleModel> subs = [];
        if (_selectedLocalSubPath != null) {
          subs.add(SubtitleModel(
            label: 'Local Subtitle',
            source: _selectedLocalSubPath!,
            isLocal: true,
          ));
        } else if (_networkSubUrlController.text.trim().isNotEmpty) {
          subs.add(SubtitleModel(
            label: _networkSubLabelController.text.trim().isEmpty
                ? 'Network Subtitle'
                : _networkSubLabelController.text.trim(),
            source: _networkSubUrlController.text.trim(),
            isLocal: false,
          ));
        }

        final item = MediaItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: fileName,
          source: filePath,
          isLocal: true,
          subtitles: subs,
          addedAt: DateTime.now(),
        );

        await _playAndRememberMedia(item);
      }
    } catch (e) {
      _showSnackBar('Error picking file: $e', isError: true);
    }
  }

  // Pick Local Subtitle File
  Future<void> _pickLocalSubtitleFile() async {
    try {
      const subGroup = XTypeGroup(
        label: 'Subtitles',
        extensions: ['vtt', 'srt'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: [subGroup]);

      if (file != null) {
        setState(() {
          _selectedLocalSubPath = file.path;
        });
        _showSnackBar('Selected subtitle: ${file.name}');
      }
    } catch (e) {
      _showSnackBar('Error picking subtitle file: $e', isError: true);
    }
  }

  // Submit Network Video
  Future<void> _addNetworkVideo() async {
    final url = _networkVideoUrlController.text.trim();
    if (url.isEmpty) {
      _showSnackBar('Please enter a valid video URL', isError: true);
      return;
    }

    final title = _networkVideoTitleController.text.trim().isEmpty
        ? 'Network Stream (${Uri.parse(url).pathSegments.isNotEmpty ? Uri.parse(url).pathSegments.last : 'Video'})'
        : _networkVideoTitleController.text.trim();

    List<SubtitleModel> subs = [];
    final subUrl = _networkSubUrlController.text.trim();
    if (subUrl.isNotEmpty) {
      final subLabel = _networkSubLabelController.text.trim().isEmpty
          ? 'Network Subtitle'
          : _networkSubLabelController.text.trim();
      subs.add(SubtitleModel(label: subLabel, source: subUrl, isLocal: false));
    }

    final item = MediaItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      source: url,
      isLocal: false,
      subtitles: subs,
      addedAt: DateTime.now(),
    );

    await _playAndRememberMedia(item);
  }

  // Add Network Subtitle to Active Video
  Future<void> _addNetworkSubtitleToActiveMedia() async {
    final subUrl = _networkSubUrlController.text.trim();
    if (subUrl.isEmpty) {
      _showSnackBar('Please enter a subtitle URL', isError: true);
      return;
    }

    final label = _networkSubLabelController.text.trim().isEmpty
        ? 'Network Subtitle ${(_currentMediaItem?.subtitles.length ?? 0) + 1}'
        : _networkSubLabelController.text.trim();

    final newSub = SubtitleModel(label: label, source: subUrl, isLocal: false);

    // Add subtitle to the unified subtitle list and activate it immediately
    await _controller.addSubtitleTrack(
      SubtitleTrack.uri(subUrl, title: label, language: label),
      select: true,
    );

    if (_currentMediaItem != null) {
      final updatedSubs = List<SubtitleModel>.from(_currentMediaItem!.subtitles)..add(newSub);
      final updatedItem = _currentMediaItem!.copyWith(subtitles: updatedSubs);
      setState(() {
        _currentMediaItem = updatedItem;
      });
      await _storageService.updateMediaItem(updatedItem);
      await _loadRememberedHistory();
    }

    _showSnackBar('Added subtitle track "$label"');
    _networkSubUrlController.clear();
  }

  // Play a MediaItem & remember it in storage
  Future<void> _playAndRememberMedia(MediaItem item) async {
    setState(() {
      _isLoading = true;
      _currentMediaItem = item;
    });

    try {
      // Pass network subtitles via Datasource.tracks; add local files via SubtitleTrack.data
      final List<VidTrack> vidTracks = [
        for (final sub in item.subtitles)
          if (!sub.isLocal)
            VidTrack(
              type: VidTrackType.caption,
              label: sub.label,
              url: sub.source,
            ),
      ];

      Datasource ds;
      if (item.isLocal) {
        ds = FileDatasource(
          title: item.title,
          path: item.source,
          tracks: vidTracks,
        );
      } else {
        ds = SingleDatasource(
          title: item.title,
          server: 'Network',
          url: item.source,
          tracks: vidTracks,
        );
      }

      await _controller.loadVideo(data: ds);

      final bool hasNetworkSub = item.subtitles.any((s) => !s.isLocal);
      bool localSelected = false;
      for (final sub in item.subtitles) {
        if (!sub.isLocal) continue;
        try {
          final content = await File(sub.source).readAsString();
          await _controller.addSubtitleTrack(
            SubtitleTrack.data(content, title: sub.label, language: sub.label, uri: sub.source),
            select: !hasNetworkSub && !localSelected,
          );
          localSelected = true;
        } catch (e) {
          _showSnackBar('Failed to read local subtitle: $e', isError: true);
        }
      }

      // Save to remembered history
      await _storageService.addMediaItem(item);
      await _loadRememberedHistory();

      _showSnackBar('Playing: ${item.title}');
    } catch (e) {
      _showSnackBar('Failed to play media: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteHistoryItem(String id) async {
    await _storageService.removeMediaItem(id);
    await _loadRememberedHistory();
    _showSnackBar('Removed from history');
  }

  Future<void> _clearAllHistory() async {
    await _storageService.clearHistory();
    await _loadRememberedHistory();
    _showSnackBar('History cleared');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF6366F1),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildVideoPlayerWidget() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: _currentMediaItem == null
          ? Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E293B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.video_library_outlined,
                    size: 54,
                    color: Color(0xFF6366F1),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No Video Selected',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Select a video file, input a network URL, or pick a preset sample below',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.white38),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: () => _playAndRememberMedia(_presetSamples[0]),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Play Sample (Big Buck Bunny)'),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                VideoPlayer(
                  controller: _controller,
                  uiController: _uiController,
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildActiveMediaBar() {
    if (_currentMediaItem == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: const Color(0xFF1E293B),
      child: Row(
        children: [
          Icon(
            _currentMediaItem!.isLocal ? Icons.insert_drive_file : Icons.public,
            size: 16,
            color: const Color(0xFF6366F1),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _currentMediaItem!.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_currentMediaItem!.subtitles.isNotEmpty)
            Chip(
              label: Text(
                '${_currentMediaItem!.subtitles.length} Sub',
                style: const TextStyle(fontSize: 10),
              ),
              visualDensity: VisualDensity.compact,
              avatar: const Icon(Icons.subtitles, size: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildTabsAndContent() {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF6366F1),
          labelColor: const Color(0xFF6366F1),
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.add_to_queue, size: 18), text: 'Add Media & Subs'),
            Tab(icon: Icon(Icons.history, size: 18), text: 'Remembered History'),
            Tab(icon: Icon(Icons.auto_awesome, size: 18), text: 'Presets'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAddMediaTab(),
              _buildHistoryTab(),
              _buildPresetsTab(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final backendName = (Platform.isLinux || Platform.isWindows || Platform.isMacOS)
        ? 'Backend: MediaKit (MPV)'
        : 'Backend: Official';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.play_circle_fill, color: Color(0xFF6366F1)),
            SizedBox(width: 10),
            Text(
              'Vidngine Test Suite',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 14, color: Colors.greenAccent),
                const SizedBox(width: 4),
                Text(
                  backendName,
                  style: const TextStyle(fontSize: 12, color: Colors.greenAccent),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = constraints.maxWidth >= 850;

          if (isWideScreen) {
            // Desktop Split-Screen Layout
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Player View & Active Media Bar
                Expanded(
                  flex: 3,
                  child: Container(
                    color: Colors.black,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildVideoPlayerWidget(),
                          _buildActiveMediaBar(),
                        ],
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: Colors.white10),
                // Right: Interactive Tabs & Input Panel
                Expanded(
                  flex: 2,
                  child: _buildTabsAndContent(),
                ),
              ],
            );
          } else {
            // Mobile / Narrow Window Responsive Layout
            return Column(
              children: [
                // Top Bounded Player Area
                Container(
                  color: Colors.black,
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * 0.45,
                  ),
                  child: _buildVideoPlayerWidget(),
                ),
                _buildActiveMediaBar(),
                Expanded(
                  child: _buildTabsAndContent(),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  // TAB 1: Add Media & Subtitles (File + Network)
  Widget _buildAddMediaTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Local File Picker Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.folder_open, color: Color(0xFF6366F1), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Select Video from File',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pick a video file from your local storage to test Vidngine playing local media.',
                    style: TextStyle(fontSize: 12, color: Colors.white60),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickLocalSubtitleFile,
                          icon: const Icon(Icons.subtitles_outlined, size: 16),
                          label: Text(
                            _selectedLocalSubPath == null
                                ? 'Pick Subtitle File (Optional)'
                                : 'Sub: ${_selectedLocalSubPath!.split(Platform.pathSeparator).last}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      if (_selectedLocalSubPath != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _selectedLocalSubPath = null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _pickLocalVideoFile,
                      icon: const Icon(Icons.file_open, size: 18),
                      label: const Text('Browse & Play Local Video'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Network Video & Subtitle Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.language, color: Color(0xFF38BDF8), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Add Video & Subtitles through Network',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _networkVideoTitleController,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Title (Optional)',
                      hintText: 'e.g. My Network Movie',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _networkVideoUrlController,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: 'Network Video URL',
                      hintText: 'https://example.com/video.mp4 or .m3u8',
                      border: OutlineInputBorder(),
                      isDense: true,
                      prefixIcon: Icon(Icons.link, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 6),
                  const Text(
                    'Network Subtitle (Optional)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _networkSubLabelController,
                          style: const TextStyle(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Label',
                            hintText: 'English',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _networkSubUrlController,
                          style: const TextStyle(fontSize: 13),
                          decoration: const InputDecoration(
                            labelText: 'Subtitle URL (.vtt / .srt)',
                            hintText: 'https://example.com/sub.vtt',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: _addNetworkVideo,
                          icon: const Icon(Icons.play_circle_fill, size: 18),
                          label: const Text('Play Network Video'),
                        ),
                      ),
                      if (_currentMediaItem != null) ...[
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: _addNetworkSubtitleToActiveMedia,
                          icon: const Icon(Icons.subtitles, size: 18),
                          label: const Text('Attach Subtitle'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: Remembered History ("remember the files added etc")
  Widget _buildHistoryTab() {
    if (_rememberedMedia.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_toggle_off, size: 48, color: Colors.white24),
            const SizedBox(height: 10),
            const Text(
              'No Saved Media History Yet',
              style: TextStyle(fontSize: 15, color: Colors.white60),
            ),
            const SizedBox(height: 4),
            const Text(
              'Videos selected from file or network will be remembered here.',
              style: TextStyle(fontSize: 12, color: Colors.white38),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Remembered Media (${_rememberedMedia.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              TextButton.icon(
                onPressed: _clearAllHistory,
                icon: const Icon(Icons.delete_sweep, size: 16, color: Colors.redAccent),
                label: const Text('Clear All', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: _rememberedMedia.length,
            itemBuilder: (context, index) {
              final item = _rememberedMedia[index];
              final isCurrent = _currentMediaItem?.id == item.id;

              return Card(
                color: isCurrent ? const Color(0xFF312E81) : const Color(0xFF1E293B),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: item.isLocal
                        ? Colors.amber.withValues(alpha: 0.2)
                        : const Color(0xFF38BDF8).withValues(alpha: 0.2),
                    child: Icon(
                      item.isLocal ? Icons.folder : Icons.public,
                      size: 18,
                      color: item.isLocal ? Colors.amber : const Color(0xFF38BDF8),
                    ),
                  ),
                  title: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isCurrent ? Colors.greenAccent : Colors.white,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.source,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item.isLocal ? 'Local File' : 'Network Stream',
                              style: const TextStyle(fontSize: 10, color: Colors.white70),
                            ),
                          ),
                          if (item.subtitles.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${item.subtitles.length} Sub',
                                style: const TextStyle(fontSize: 10, color: Colors.purpleAccent),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.play_circle_fill, color: Color(0xFF6366F1), size: 24),
                        onPressed: () => _playAndRememberMedia(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 18),
                        onPressed: () => _deleteHistoryItem(item.id),
                      ),
                    ],
                  ),
                  onTap: () => _playAndRememberMedia(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // TAB 3: Sample Presets
  Widget _buildPresetsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: _presetSamples.length,
      itemBuilder: (context, index) {
        final sample = _presetSamples[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFF6366F1),
              child: Icon(Icons.movie, color: Colors.white, size: 18),
            ),
            title: Text(
              sample.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            subtitle: Text(
              sample.subtitles.isNotEmpty
                  ? 'Includes ${sample.subtitles.length} Network VTT Subtitle Track'
                  : 'Network Video Sample',
              style: const TextStyle(fontSize: 11, color: Colors.white60),
            ),
            trailing: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: () => _playAndRememberMedia(sample),
              icon: const Icon(Icons.play_arrow, size: 16),
              label: const Text('Play', style: TextStyle(fontSize: 12)),
            ),
          ),
        );
      },
    );
  }
}
