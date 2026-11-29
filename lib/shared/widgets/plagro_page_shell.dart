import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class PlagroPageShell extends StatelessWidget {
  final String sectionEyebrow;
  final String pageTitle;
  final String pageSubtitle;
  final Widget body;

  const PlagroPageShell({
    super.key,
    required this.sectionEyebrow,
    required this.pageTitle,
    required this.pageSubtitle,
    required this.body,
  });

  static const _navLinks = [
    ('Home', '/'),
    ('About Us', '/about'),
    ('Meetings', '/meetings'),
    ('News & Blog', '/news-blog'),
    ('Memories', '/memories'),
    ('Testimonies', '/testimonies'),
    ('Contact', '/contact'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 960;
    final currentPath = GoRouterState.of(context).uri.path;

    return Scaffold(
      backgroundColor: PlagroColors.alabaster,
      endDrawer: isDesktop
          ? null
          : Drawer(
        backgroundColor: PlagroColors.midnightNavy,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          children: [
            Text(
              'PLAGRO',
              style: GoogleFonts.cinzel(
                color: PlagroColors.royalGold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(color: Color(0xFF1E293B), height: 28),
            ..._navLinks.map(
                  (item) => ListTile(
                title: Text(
                  item.$1,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.go(item.$2);
                },
              ),
            ),
            ListTile(
              title: const Text(
                'Staff Login',
                style: TextStyle(color: PlagroColors.royalGold),
              ),
              onTap: () {
                Navigator.pop(context);
                context.go('/staff-login');
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: PlagroColors.midnightNavy,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context.go('/'),
                        child: Row(
                          children: [
                            Text(
                              'PLAGRO',
                              style: GoogleFonts.cinzel(
                                color: PlagroColors.royalGold,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isDesktop)
                        Row(
                          children: [
                            ..._navLinks.map((item) {
                              final active = currentPath == item.$2;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: TextButton(
                                  onPressed: () => context.go(item.$2),
                                  child: Text(
                                    item.$1,
                                    style: TextStyle(
                                      color: active
                                          ? PlagroColors.royalGold
                                          : Colors.white.withValues(alpha: 0.88),
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              onPressed: () => context.go('/staff-login'),
                              child: const Text(
                                'Staff Portal',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        )
                      else
                        Builder(
                          builder: (ctx) => IconButton(
                            icon: const Icon(
                              Icons.menu,
                              color: PlagroColors.royalGold,
                            ),
                            onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: PlagroColors.midnightNavy,
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sectionEyebrow.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          color: PlagroColors.royalGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pageTitle,
                        style: GoogleFonts.cinzel(
                          color: PlagroColors.pureWhite,
                          fontSize: isDesktop ? 40 : 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 740),
                        child: Text(
                          pageSubtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 15.5,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body,
          ],
        ),
      ),
    );
  }
}