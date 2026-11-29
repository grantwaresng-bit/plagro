import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/admin/auth/staff_login_screen.dart';
import '../../features/admin/dashboard/cms_dashboard_screen.dart';
import '../../features/public/about/about_screen.dart';
import '../../features/public/contact/contact_screen.dart';
import '../../features/public/home/home_screen.dart';
import '../../features/public/memories/memories_screen.dart';
import '../../features/public/meetings/meetings_screen.dart';
import '../../features/public/news_blog/news_blog_screen.dart';
import '../../features/public/testimonies/testimonies_screen.dart';

class PlagroRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/meetings',
        name: 'meetings',
        builder: (context, state) => const MeetingsScreen(),
      ),
      GoRoute(
        path: '/live',
        name: 'live',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/news-blog',
        name: 'news-blog',
        builder: (context, state) => const NewsBlogScreen(),
      ),
      GoRoute(
        path: '/memories',
        name: 'memories',
        builder: (context, state) => const MemoriesScreen(),
      ),
      GoRoute(
        path: '/testimonies',
        name: 'testimonies',
        builder: (context, state) => const TestimoniesScreen(),
      ),
      GoRoute(
        path: '/contact',
        name: 'contact',
        builder: (context, state) => const ContactScreen(),
      ),
      GoRoute(
        path: '/staff-login',
        name: 'staff-login',
        builder: (context, state) => const StaffLoginScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        redirect: (context, state) {
          final session = Supabase.instance.client.auth.currentSession;
          if (session == null) return '/staff-login';
          return null;
        },
        builder: (context, state) => const _AuthenticatedCmsGate(),
      ),
    ],
  );
}

class _AuthenticatedCmsGate extends StatefulWidget {
  const _AuthenticatedCmsGate();

  @override
  State<_AuthenticatedCmsGate> createState() => _AuthenticatedCmsGateState();
}

class _AuthenticatedCmsGateState extends State<_AuthenticatedCmsGate> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _profile;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _verifyStaff();
  }

  Future<void> _verifyStaff() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (mounted) context.go('/staff-login');
      return;
    }

    final row = await _supabase
        .from('staff_profiles')
        .select('full_name, role, is_active')
        .eq('id', user.id)
        .maybeSingle();

    if (row == null || row['is_active'] != true) {
      await _supabase.auth.signOut();
      if (mounted) context.go('/staff-login');
      return;
    }

    if (mounted) {
      setState(() {
        _profile = row;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return CmsDashboardScreen(
      staffName: _profile?['full_name'] ?? 'Staff Member',
      staffRole: _profile?['role'] ?? 'editor',
    );
  }
}