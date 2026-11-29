import 'dart:ui_web' as ui_web;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:web/web.dart' as web;
import '../../../core/theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _siteSettings;
  List<Map<String, dynamic>> _upcomingMeetings = [];
  List<Map<String, dynamic>> _latestPosts = [];
  Map<String, dynamic>? _featuredTestimony;
  bool _isLoading = true;

  static const List<(String, String, IconData)> _whatWeDoItems = [
    ('Word Impact', 'Biblical teaching and apostolic truth for transformation.', Icons.menu_book_outlined),
    ('Charity', 'Practical care, relief, and support for vulnerable neighbors.', Icons.volunteer_activism_outlined),
    ('Education', 'Mentorship, learning support, and capacity building.', Icons.school_outlined),
    ('Sport', 'Community athletics, teamwork, and youth engagement.', Icons.sports_soccer_outlined),
    ('Conflict Resolution', 'Peacebuilding, reconciliation, and wise mediation.', Icons.handshake_outlined),
    ('Evangelism', 'Sharing the gospel and reaching communities with hope.', Icons.campaign_outlined),
    ('Prayers', 'Intercession, spiritual covering, and focused prayer gatherings.', Icons.favorite_border),
    ('Health Care', 'Wellness outreach, health awareness, and compassionate aid.', Icons.health_and_safety_outlined),
    ('Drama', 'Stage and storytelling ministry that communicates truth vividly.', Icons.theater_comedy_outlined),
    ('Crusades', 'Large-scale outreach rallies and revival gatherings.', Icons.groups_outlined),
    ('Songs', 'Worship, choir, and sound that lift hearts and unite congregations.', Icons.music_note_outlined),
    ('Media Presentation', 'Broadcast production, visuals, and digital outreach.', Icons.live_tv_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    try {
      final settingsRes = await _supabase
          .from('site_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();

      final meetingsRes = await _supabase
          .from('meetings')
          .select()
          .gte('event_date', DateTime.now().toIso8601String())
          .order('event_date', ascending: true)
          .limit(3);

      final postsRes = await _supabase
          .from('posts')
          .select()
          .eq('is_published', true)
          .order('published_at', ascending: false)
          .limit(3);

      final testimonyRes = await _supabase
          .from('testimonies')
          .select()
          .eq('is_published', true)
          .order('is_featured', ascending: false)
          .limit(1)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _siteSettings = settingsRes;
          _upcomingMeetings = List<Map<String, dynamic>>.from(meetingsRes);
          _latestPosts = List<Map<String, dynamic>>.from(postsRes);
          _featuredTestimony = testimonyRes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 960;

    return Scaffold(
      endDrawer: isDesktop ? null : _buildMobileDrawer(),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(color: PlagroColors.royalGold),
      )
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildTopNavBar(isDesktop),
            _buildHeroSection(isDesktop),
            if ((_siteSettings?['fb_live_embed_url'] ?? '')
                .toString()
                .isNotEmpty)
              _buildFacebookLiveSection(isDesktop),
            _buildAboutExecutiveBand(isDesktop),
            _buildWhatWeDoSection(isDesktop),
            _buildUpcomingMeetingsSection(isDesktop),
            _buildTestimonySpotlight(isDesktop),
            _buildNewsAndBlogSection(isDesktop),
            _buildExecutiveFooter(isDesktop),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. EXECUTIVE NAVIGATION BAR
  // ===========================================================================
  Widget _buildTopNavBar(bool isDesktop) {
    final navItems = [
      ('Home', '/'),
      ('About Us', '/about'),
      ('Meetings', '/meetings'),
      ('Live Stream', '/live'),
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
              // Brand Identity
              InkWell(
                onTap: () => context.go('/'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        border:
                        Border.all(color: PlagroColors.royalGold, width: 2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          'P',
                          style: GoogleFonts.cinzel(
                            color: PlagroColors.royalGold,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PLAGRO',
                          style: GoogleFonts.cinzel(
                            color: PlagroColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'PLATFORM FOR GREATNESS OUTREACH',
                          style: GoogleFonts.plusJakartaSans(
                            color: PlagroColors.royalGold,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Desktop Links or Mobile Hamburger
              if (isDesktop)
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 16,
                    runSpacing: 8,
                    children: navItems
                        .map(
                          (item) => InkWell(
                        onTap: () => context.go(item.$2),
                        child: Text(
                          item.$1,
                          style: GoogleFonts.plusJakartaSans(
                            color: item.$1 == 'Live Stream'
                                ? PlagroColors.royalGold
                                : Colors.white.withValues(alpha: 0.9),
                            fontSize: 13.5,
                            fontWeight: item.$1 == 'Live Stream'
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                        .toList(),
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
                  color: item.$2 == '/staff-login'
                      ? PlagroColors.royalGold
                      : Colors.white,
                  fontSize: 15,
                  fontWeight: item.$2 == '/staff-login'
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

  // ===========================================================================
  // 2. HERO BANNER WITH MOTTO
  // ===========================================================================
  Widget _buildHeroSection(bool isDesktop) {
    final bool isLive = _siteSettings?['is_live'] == true;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PlagroColors.midnightNavy,
            PlagroColors.deepSlate,
            Color(0xFF090D16),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isDesktop ? 96 : 64,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              // Gold Badge
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: PlagroColors.royalGold.withValues(alpha: 0.12),
                  border: Border.all(
                      color: PlagroColors.royalGold.withValues(alpha: 0.5)),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'PLATFORM FOR GREATNESS OUTREACH',
                  style: GoogleFonts.plusJakartaSans(
                    color: PlagroColors.royalGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Official Motto Headline
              Text(
                'Positioning the Church and the World for Divine Greatness',
                textAlign: TextAlign.center,
                style: GoogleFonts.cinzel(
                  fontSize: isDesktop ? 48 : 30,
                  fontWeight: FontWeight.w700,
                  color: PlagroColors.pureWhite,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 22),

              // Executive Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'Raising kingdom leaders, advancing apostolic truth, and equipping communities globally to walk in spiritual authority and measurable excellence.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isDesktop ? 17 : 15,
                    color: Colors.white.withValues(alpha: 0.8),
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Action Buttons
              Wrap(
                spacing: 16,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () =>
                        context.go(isLive ? '/live' : '/meetings'),
                    icon: Icon(
                      isLive ? Icons.sensors : Icons.play_circle_fill,
                      size: 20,
                    ),
                    label: Text(
                      isLive ? 'WATCH FACEBOOK LIVE NOW' : 'UPCOMING MEETINGS',
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => context.go('/about'),
                    child: const Text('EXPLORE OUR MANDATE'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 3. FREE FACEBOOK LIVE STREAM EMBED SECTION
  // ===========================================================================
  Widget _buildFacebookLiveSection(bool isDesktop) {
    final bool isLive = _siteSettings?['is_live'] == true;
    final String liveTitle =
        _siteSettings?['live_title'] ?? 'PLAGRO Live Broadcast';
    final String embedUrl = _siteSettings?['fb_live_embed_url'] ?? '';

    return Container(
      width: double.infinity,
      color: const Color(0xFF0E1526),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: isLive
                          ? PlagroColors.liveCrimson
                          : PlagroColors.royalGold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isLive ? '● LIVE STREAM' : 'FEATURED BROADCAST',
                      style: GoogleFonts.plusJakartaSans(
                        color: isLive
                            ? Colors.white
                            : PlagroColors.midnightNavy,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      liveTitle,
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: isDesktop ? 24 : 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(
                        color: PlagroColors.royalGold.withValues(alpha: 0.4),
                      ),
                    ),
                    child: _FacebookIframePlayer(embedUrl: embedUrl),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 4. ABOUT US EXECUTIVE SUMMARY BAND
  // ===========================================================================
  Widget _buildAboutExecutiveBand(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: PlagroColors.pureWhite,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Flex(
            direction: isDesktop ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: isDesktop ? 5 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WHO WE ARE',
                      style: GoogleFonts.plusJakartaSans(
                        color: PlagroColors.burnishedGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'A Global Mandate for Spiritual & Leadership Excellence',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _siteSettings?['about_story'] ??
                          'Platform for Greatness Outreach (PLAGRO) exists to awaken destiny, build strong apostolic foundations, and position the Church and the World for Divine Greatness.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              SizedBox(width: isDesktop ? 48 : 0, height: isDesktop ? 0 : 32),
              Expanded(
                flex: isDesktop ? 5 : 0,
                child: Column(
                  children: [
                    _buildMandateCard(
                      Icons.explore_outlined,
                      'Our Vision',
                      _siteSettings?['vision_statement'] ??
                          'Seeing every believer walk in divine purpose and measurable greatness.',
                    ),
                    const SizedBox(height: 16),
                    _buildMandateCard(
                      Icons.account_balance_outlined,
                      'Our Mission',
                      _siteSettings?['mission_statement'] ??
                          'To raise kingdom leaders and position the Church for spiritual and societal impact.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMandateCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PlagroColors.alabaster,
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: PlagroColors.royalGold, width: 4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PlagroColors.midnightNavy, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(description,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4B. WHAT WE DO SECTION
  // ===========================================================================
  Widget _buildWhatWeDoSection(bool isDesktop) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth >= 1100
        ? 374.0
        : screenWidth >= 700
        ? (screenWidth - 72) / 2
        : screenWidth - 48;

    return Container(
      width: double.infinity,
      color: PlagroColors.pureWhite,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(color: PlagroColors.borderGray, height: 1),
              const SizedBox(height: 56),
              Text(
                'OUR FOCUS AREAS',
                style: GoogleFonts.plusJakartaSans(
                  color: PlagroColors.burnishedGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'What We Do',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'Twelve core expressions of ministry and community outreach advancing spiritual growth, service, and societal impact.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 36),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                children: _whatWeDoItems
                    .map(
                      (item) => SizedBox(
                    width: cardWidth,
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: PlagroColors.alabaster,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: PlagroColors.borderGray),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: PlagroColors.midnightNavy,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: PlagroColors.royalGold
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: Icon(
                              item.$3,
                              color: PlagroColors.royalGold,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$1,
                                  style:
                                  Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.$2,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 5. UPCOMING MEETINGS SECTION
  // ===========================================================================
  Widget _buildUpcomingMeetingsSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: PlagroColors.alabaster,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GATHERINGS & CONFERENCES',
                style: GoogleFonts.plusJakartaSans(
                  color: PlagroColors.burnishedGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Upcoming Meetings',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 32),
              if (_upcomingMeetings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'New outreach meetings and conferences will be announced shortly.',
                      ),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: _upcomingMeetings.map((meeting) {
                    return SizedBox(
                      width: isDesktop ? 375 : double.infinity,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: PlagroColors.softGoldTint,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  meeting['theme'] ?? 'PLAGRO CONVOCATION',
                                  style: const TextStyle(
                                    color: PlagroColors.burnishedGold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                meeting['title'] ?? '',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 16, color: PlagroColors.mutedText),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      meeting['venue'] ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 6. FEATURED TESTIMONY SPOTLIGHT
  // ===========================================================================
  Widget _buildTestimonySpotlight(bool isDesktop) {
    final story = _featuredTestimony?['story'] ??
        'Through PLAGRO’s leadership teachings and prayer gatherings, our ministry and family experienced total restoration and clarity of purpose.';
    final person = _featuredTestimony?['person_name'] ?? 'Outreach Partner';
    final location = _featuredTestimony?['location'] ?? 'Lagos, Nigeria';

    return Container(
      width: double.infinity,
      color: PlagroColors.midnightNavy,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              const Icon(Icons.format_quote,
                  color: PlagroColors.royalGold, size: 48),
              const SizedBox(height: 16),
              Text(
                '"$story"',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  color: PlagroColors.pureWhite,
                  fontSize: isDesktop ? 24 : 19,
                  fontStyle: FontStyle.italic,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                person.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                  color: PlagroColors.royalGold,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                location,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 7. LATEST NEWS & BLOG ARTICLES
  // ===========================================================================
  Widget _buildNewsAndBlogSection(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: PlagroColors.pureWhite,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PUBLICATIONS & UPDATES',
                style: GoogleFonts.plusJakartaSans(
                  color: PlagroColors.burnishedGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'News & Apostolic Articles',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 32),
              if (_latestPosts.isEmpty)
                const Text('Articles and news updates coming soon.')
              else
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: _latestPosts.map((post) {
                    return SizedBox(
                      width: isDesktop ? 375 : double.infinity,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (post['post_type'] ?? 'BLOG')
                                    .toString()
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: PlagroColors.burnishedGold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                post['title'] ?? '',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                post['summary'] ?? '',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 8. EXECUTIVE FOOTER & STAFF PORTAL LINK
  // ===========================================================================
  Widget _buildExecutiveFooter(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF070B14),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.start,
                spacing: 24,
                runSpacing: 24,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PLAGRO',
                          style: GoogleFonts.cinzel(
                            color: PlagroColors.royalGold,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Positioning the Church and the World for Divine Greatness.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _socialButton('Facebook', _siteSettings?['facebook_url']),
                      _socialButton('YouTube', _siteSettings?['youtube_url']),
                      _socialButton(
                          'Instagram', _siteSettings?['instagram_url']),
                    ],
                  ),
                ],
              ),
              const Divider(color: Color(0xFF1E293B), height: 48),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Text(
                    '© ${DateTime.now().year} Platform for Greatness Outreach (plagro.com). All rights reserved.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.go('/staff-login'),
                    icon: const Icon(Icons.lock_outline,
                        size: 14, color: PlagroColors.royalGold),
                    label: const Text(
                      'Staff Portal',
                      style: TextStyle(
                        color: PlagroColors.royalGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialButton(String label, String? url) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
      ),
      onPressed: () async {
        if (url != null && url.isNotEmpty) {
          await launchUrl(Uri.parse(url));
        }
      },
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

// =============================================================================
// FACEBOOK LIVE WEB IFRAME WIDGET
// =============================================================================
class _FacebookIframePlayer extends StatelessWidget {
  final String embedUrl;

  const _FacebookIframePlayer({required this.embedUrl});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(
        child: Text(
          'Facebook Live stream is available on plagro.com',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    final viewId = 'fb-live-${embedUrl.hashCode}';

    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(viewId, (int viewInt) {
      final iframe = web.HTMLIFrameElement()
        ..src = embedUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow =
            'autoplay; clipboard-write; encrypted-media; picture-in-picture; web-share'
        ..allowFullscreen = true;
      return iframe;
    });

    return HtmlElementView(key: ValueKey(viewId), viewType: viewId);
  }
}