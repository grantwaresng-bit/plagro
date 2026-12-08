import 'dart:ui_web' as ui_web;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:web/web.dart' as web;
import '../../../core/theme/app_theme.dart';

List<String> _extractPhotoUrls(Map<String, dynamic> memory) {
  final rawList = memory['media_urls'];
  final urls = <String>[];

  if (rawList is List) {
    for (final item in rawList) {
      final url = (item ?? '').toString().trim();
      if (url.isNotEmpty && !urls.contains(url)) {
        urls.add(url);
      }
    }
  }

  final fallback = (memory['media_url'] ?? '').toString().trim();
  if (urls.isEmpty && fallback.isNotEmpty) {
    urls.add(fallback);
  }

  return urls;
}

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  final _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> _allMemories = [];
  String _selectedFilter = 'all'; // 'all' | 'photo' | 'video'
  bool _isLoading = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final rows = await _supabase
          .from('memories')
          .select()
          .order('event_date', ascending: false, nullsFirst: false)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _allMemories = List<Map<String, dynamic>>.from(rows);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = 'Unable to load memories right now.';
          _isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _filteredMemories {
    if (_selectedFilter == 'all') return _allMemories;
    return _allMemories
        .where((m) => (m['media_type'] ?? 'photo') == _selectedFilter)
        .toList();
  }

  void _openMemoryViewer(Map<String, dynamic> memory) {
    final type = (memory['media_type'] ?? 'photo').toString();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => type == 'video'
          ? _VideoLightboxDialog(memory: memory)
          : _PhotoLightboxDialog(memory: memory),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 960;
    final crossAxisCount = width >= 1100
        ? 3
        : width >= 680
        ? 2
        : 1;

    return Scaffold(
      backgroundColor: PlagroColors.alabaster,
      endDrawer: isDesktop ? null : _buildMobileDrawer(),
      body: CustomScrollView(
        slivers: [
          // Top Navigation Bar
          SliverToBoxAdapter(
            child: _buildTopNavBar(isDesktop),
          ),

          // Executive Header Banner
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              color: PlagroColors.midnightNavy,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ARCHIVE & HIGHLIGHTS',
                        style: GoogleFonts.plusJakartaSans(
                          color: PlagroColors.royalGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Unforgettable Memories',
                        style: GoogleFonts.cinzel(
                          color: PlagroColors.pureWhite,
                          fontSize: width >= 768 ? 42 : 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Text(
                          'Moments of divine encounter, leadership conferences, and global outreach across PLAGRO gatherings.',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Filter Chips Bar
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _filterChip('all', 'All Memories', Icons.grid_view),
                      _filterChip('photo', 'Photos', Icons.photo_library_outlined),
                      _filterChip('video', 'Videos', Icons.play_circle_outline),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Gallery Body
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: PlagroColors.royalGold),
              ),
            )
          else if (_errorText != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_errorText!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadMemories,
                      child: const Text('RETRY'),
                    ),
                  ],
                ),
              ),
            )
          else if (_filteredMemories.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Text('No memories published in this category yet.'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 72),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredMemories.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                          childAspectRatio: 1.15,
                        ),
                        itemBuilder: (_, index) => _MemoryCard(
                          memory: _filteredMemories[index],
                          onTap: () => _openMemoryViewer(_filteredMemories[index]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildTopNavBar(bool isDesktop) {
    final navItems = [
      ('Home', '/'),
      ('About Us', '/about'),
      ('Meetings', '/meetings'),
      ('News & Blog', '/news-blog'),
      ('Memories', '/memories'),
      ('Testimonies', '/testimonies'),
      ('Contact', '/contact'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: const BoxDecoration(
        color: PlagroColors.midnightNavy,
        border: Border(
          bottom: BorderSide(color: Color(0xFF1E293B), width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => context.go('/'),
                child: Text(
                  'PLAGRO',
                  style: GoogleFonts.cinzel(
                    color: PlagroColors.royalGold,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              if (isDesktop)
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      ...navItems.map((item) {
                        final isCurrent = item.$2 == '/memories';
                        return InkWell(
                          onTap: () => context.go(item.$2),
                          child: Text(
                            item.$1,
                            style: GoogleFonts.plusJakartaSans(
                              color: isCurrent
                                  ? PlagroColors.royalGold
                                  : Colors.white.withValues(alpha: 0.9),
                              fontSize: 13.5,
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      }),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          side: const BorderSide(color: PlagroColors.royalGold),
                        ),
                        onPressed: () => context.go('/staff-login'),
                        child: const Text(
                          'Staff Portal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Builder(
                  builder: (ctx) => IconButton(
                    icon: const Icon(Icons.menu, color: PlagroColors.royalGold),
                    onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileDrawer() {
    final items = [
      ('Home', '/'),
      ('About Us', '/about'),
      ('Upcoming Meetings', '/meetings'),
      ('Facebook Live', '/live'),
      ('News & Blog', '/news-blog'),
      ('Unforgettable Memories', '/memories'),
      ('Testimonies', '/testimonies'),
      ('Contact Us', '/contact'),
      ('Staff Login', '/staff-login'),
    ];
    return Drawer(
      backgroundColor: PlagroColors.midnightNavy,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        children: [
          Text(
            'PLAGRO',
            style: GoogleFonts.cinzel(
              color: PlagroColors.royalGold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const Divider(color: Color(0xFF1E293B), height: 32),
          ...items.map(
                (item) => ListTile(
              title: Text(
                item.$1,
                style: TextStyle(
                  color: item.$2 == '/staff-login' || item.$2 == '/memories'
                      ? PlagroColors.royalGold
                      : Colors.white,
                  fontSize: 15,
                  fontWeight: item.$2 == '/staff-login' || item.$2 == '/memories'
                      ? FontWeight.w700
                      : FontWeight.normal,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                context.go(item.$2);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label, IconData icon) {
    final isSelected = _selectedFilter == key;
    return ChoiceChip(
      selected: isSelected,
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected ? PlagroColors.midnightNavy : PlagroColors.mutedText,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color:
          isSelected ? PlagroColors.midnightNavy : PlagroColors.charcoalText,
        ),
      ),
      selectedColor: PlagroColors.royalGold,
      backgroundColor: PlagroColors.pureWhite,
      side: BorderSide(
        color: isSelected ? PlagroColors.royalGold : PlagroColors.borderGray,
      ),
      onSelected: (_) => setState(() => _selectedFilter = key),
    );
  }
}

// =============================================================================
// MEMORY GRID CARD
// =============================================================================
class _MemoryCard extends StatelessWidget {
  final Map<String, dynamic> memory;
  final VoidCallback onTap;

  const _MemoryCard({required this.memory, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isVideo = (memory['media_type'] ?? 'photo') == 'video';
    final photoUrls = isVideo ? const <String>[] : _extractPhotoUrls(memory);
    final mediaUrl = photoUrls.isNotEmpty
        ? photoUrls.first
        : (memory['media_url'] ?? '').toString();
    final thumbUrl = (memory['thumbnail_url'] ?? '').toString();
    final previewUrl = isVideo && thumbUrl.isNotEmpty ? thumbUrl : mediaUrl;

    String? formattedDate;
    if (memory['event_date'] != null) {
      final parsed = DateTime.tryParse(memory['event_date'].toString());
      if (parsed != null) {
        formattedDate = DateFormat('MMM d, yyyy').format(parsed);
      }
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!isVideo && previewUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: previewUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: PlagroColors.deepSlate,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: PlagroColors.royalGold,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => _fallbackMediaBox(isVideo),
                    )
                  else if (isVideo && thumbUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: thumbUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _fallbackMediaBox(isVideo),
                    )
                  else
                    _fallbackMediaBox(isVideo),
                  if (isVideo)
                    Container(
                      color: Colors.black.withValues(alpha: 0.28),
                      child: Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: PlagroColors.midnightNavy
                                .withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: PlagroColors.royalGold,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: PlagroColors.royalGold,
                            size: 34,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Wrap(
                      spacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: PlagroColors.midnightNavy
                                .withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color:
                              PlagroColors.royalGold.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            isVideo ? 'VIDEO' : 'PHOTO',
                            style: const TextStyle(
                              color: PlagroColors.royalGold,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        if (!isVideo && photoUrls.length > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: PlagroColors.midnightNavy
                                  .withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.white24,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.collections_outlined,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${photoUrls.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memory['title'] ?? 'Outreach Moment',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          memory['event_name'] ?? 'PLAGRO Gathering',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: PlagroColors.burnishedGold,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (formattedDate != null)
                        Text(
                          formattedDate,
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackMediaBox(bool isVideo) {
    return Container(
      color: PlagroColors.deepSlate,
      child: Center(
        child: Icon(
          isVideo ? Icons.videocam_outlined : Icons.photo_outlined,
          color: PlagroColors.royalGold,
          size: 42,
        ),
      ),
    );
  }
}

// =============================================================================
// PHOTO LIGHTBOX DIALOG (MULTI-PHOTO GALLERY + PINCH/SCROLL ZOOM + CAPTION)
// =============================================================================
class _PhotoLightboxDialog extends StatefulWidget {
  final Map<String, dynamic> memory;

  const _PhotoLightboxDialog({required this.memory});

  @override
  State<_PhotoLightboxDialog> createState() => _PhotoLightboxDialogState();
}

class _PhotoLightboxDialogState extends State<_PhotoLightboxDialog> {
  late final List<String> _photoUrls;
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _photoUrls = _extractPhotoUrls(widget.memory);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _photoUrls.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMultiple = _photoUrls.length > 1;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960, maxHeight: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (hasMultiple)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: PlagroColors.midnightNavy.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: PlagroColors.royalGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      'Photo ${_currentIndex + 1} of ${_photoUrls.length}',
                      style: const TextStyle(
                        color: PlagroColors.royalGold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                ),
              ],
            ),
            Flexible(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 540,
                    child: _photoUrls.isEmpty
                        ? const Center(
                      child: Text(
                        'No photo available.',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                        : PageView.builder(
                      controller: _pageController,
                      itemCount: _photoUrls.length,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      itemBuilder: (_, index) {
                        return InteractiveViewer(
                          minScale: 0.8,
                          maxScale: 4.0,
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: _photoUrls[index],
                                fit: BoxFit.contain,
                                placeholder: (_, __) => const Center(
                                  child: CircularProgressIndicator(
                                    color: PlagroColors.royalGold,
                                  ),
                                ),
                                errorWidget: (_, __, ___) => const Center(
                                  child: Text(
                                    'Unable to load image.',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (hasMultiple && _currentIndex > 0)
                    Positioned(
                      left: 8,
                      child: CircleAvatar(
                        backgroundColor:
                        PlagroColors.midnightNavy.withValues(alpha: 0.82),
                        child: IconButton(
                          icon: const Icon(
                            Icons.chevron_left,
                            color: PlagroColors.royalGold,
                          ),
                          onPressed: () => _goToPage(_currentIndex - 1),
                        ),
                      ),
                    ),
                  if (hasMultiple && _currentIndex < _photoUrls.length - 1)
                    Positioned(
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor:
                        PlagroColors.midnightNavy.withValues(alpha: 0.82),
                        child: IconButton(
                          icon: const Icon(
                            Icons.chevron_right,
                            color: PlagroColors.royalGold,
                          ),
                          onPressed: () => _goToPage(_currentIndex + 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (hasMultiple) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                alignment: WrapAlignment.center,
                children: List.generate(_photoUrls.length, (index) {
                  final active = index == _currentIndex;
                  return GestureDetector(
                    onTap: () => _goToPage(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: active ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? PlagroColors.royalGold
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              widget.memory['title'] ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                color: PlagroColors.pureWhite,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.memory['event_name'] ?? '',
              style: const TextStyle(
                color: PlagroColors.royalGold,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// VIDEO PLAYBACK LIGHTBOX (MP4 via Chewie OR Embed iframe on Web)
// =============================================================================
class _VideoLightboxDialog extends StatefulWidget {
  final Map<String, dynamic> memory;

  const _VideoLightboxDialog({required this.memory});

  @override
  State<_VideoLightboxDialog> createState() => _VideoLightboxDialogState();
}

class _VideoLightboxDialogState extends State<_VideoLightboxDialog> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _useIframe = false;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final url = (widget.memory['media_url'] ?? '').toString().trim();
    final lower = url.toLowerCase();

    final isDirectVideo = lower.endsWith('.mp4') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov') ||
        lower.contains('/storage/v1/object/public/');

    if (!isDirectVideo && kIsWeb) {
      setState(() {
        _useIframe = true;
        _initializing = false;
      });
      return;
    }

    try {
      final vp = VideoPlayerController.networkUrl(Uri.parse(url));
      await vp.initialize();
      final chewie = ChewieController(
        videoPlayerController: vp,
        autoPlay: true,
        looping: false,
        materialProgressColors: ChewieProgressColors(
          playedColor: PlagroColors.royalGold,
          handleColor: PlagroColors.royalGold,
          bufferedColor: Colors.white24,
          backgroundColor: Colors.white12,
        ),
      );
      if (mounted) {
        setState(() {
          _videoController = vp;
          _chewieController = chewie;
          _initializing = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _useIframe = kIsWeb;
          _initializing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = (widget.memory['media_url'] ?? '').toString().trim();

    return Dialog(
      backgroundColor: PlagroColors.midnightNavy,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: PlagroColors.royalGold.withValues(alpha: 0.5)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.memory['title'] ?? 'Memory Video',
                      style: GoogleFonts.playfairDisplay(
                        color: PlagroColors.pureWhite,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: Colors.black,
                  child: _initializing
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: PlagroColors.royalGold,
                    ),
                  )
                      : _useIframe
                      ? _EmbeddedVideoFrame(url: url)
                      : _chewieController != null
                      ? Chewie(controller: _chewieController!)
                      : const Center(
                    child: Text(
                      'Unable to play video.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.memory['event_name'] ?? '',
                style: const TextStyle(
                  color: PlagroColors.royalGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmbeddedVideoFrame extends StatelessWidget {
  final String url;

  const _EmbeddedVideoFrame({required this.url});

  @override
  Widget build(BuildContext context) {
    final viewId = 'memory-video-${url.hashCode}';
    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(viewId, (int _) {
      final iframe = web.HTMLIFrameElement()
        ..src = url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true;
      return iframe;
    });
    return HtmlElementView(viewType: viewId);
  }
}