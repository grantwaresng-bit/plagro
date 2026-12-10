import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/storage_upload_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/media_upload_field.dart';
import '../auth/staff_login_screen.dart';

class CmsDashboardScreen extends StatefulWidget {
  final String staffName;
  final String staffRole;

  const CmsDashboardScreen({
    super.key,
    required this.staffName,
    required this.staffRole,
  });

  @override
  State<CmsDashboardScreen> createState() => _CmsDashboardScreenState();
}

class _CmsDashboardScreenState extends State<CmsDashboardScreen>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  late final TabController _tabController;

  bool get _isSuperAdmin => widget.staffRole == 'super_admin';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _isSuperAdmin ? 8 : 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await _supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const StaffLoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <Tab>[
      const Tab(icon: Icon(Icons.live_tv), text: 'Live & Site'),
      const Tab(icon: Icon(Icons.event), text: 'Meetings'),
      const Tab(icon: Icon(Icons.article), text: 'News & Blog'),
      const Tab(icon: Icon(Icons.photo_library), text: 'Memories'),
      const Tab(icon: Icon(Icons.format_quote), text: 'Testimonies'),
      const Tab(icon: Icon(Icons.mark_email_unread_outlined), text: 'Messages'),
      if (_isSuperAdmin)
        const Tab(icon: Icon(Icons.admin_panel_settings_outlined), text: 'Staff'),
    ];

    final views = <Widget>[
      const _LiveAndSiteTab(),
      const _MeetingsTab(),
      const _PostsTab(),
      const _MemoriesTab(),
      const _TestimoniesTab(),
      const _MessagesTab(),
      if (_isSuperAdmin) const _StaffManagementTab(),
    ];

    return Scaffold(
      backgroundColor: PlagroColors.alabaster,
      appBar: AppBar(
        backgroundColor: PlagroColors.midnightNavy,
        foregroundColor: PlagroColors.pureWhite,
        title: Row(
          children: [
            Text(
              'PLAGRO CMS',
              style: GoogleFonts.cinzel(
                color: PlagroColors.royalGold,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(width: 15),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: PlagroColors.royalGold.withValues(alpha: 1.15),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '${widget.staffName} (${widget.staffRole})',
                style: const TextStyle(
                  color: PlagroColors.royalGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout, color: Colors.white70, size: 18),
            label: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          const SizedBox(width: 13),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: PlagroColors.royalGold,
          indicatorWeight: 4,
          labelColor: PlagroColors.royalGold,
          unselectedLabelColor: Colors.white70,
          tabs: tabs,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: views,
      ),
    );
  }
}

// =============================================================================
// TAB 2: FACEBOOK LIVE & SITE SETTINGS
// =============================================================================
class _LiveAndSiteTab extends StatefulWidget {
  const _LiveAndSiteTab();

  @override
  State<_LiveAndSiteTab> createState() => _LiveAndSiteTabState();
}

class _LiveAndSiteTabState extends State<_LiveAndSiteTab> {
  final _supabase = Supabase.instance.client;
  final _liveTitleCtrl = TextEditingController();
  final _fbEmbedUrlCtrl = TextEditingController();
  final _aboutHeadlineCtrl = TextEditingController();
  final _aboutStoryCtrl = TextEditingController();
  final _fbUrlCtrl = TextEditingController();
  final _ytUrlCtrl = TextEditingController();
  final _igUrlCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _isLive = false;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _liveTitleCtrl.dispose();
    _fbEmbedUrlCtrl.dispose();
    _aboutHeadlineCtrl.dispose();
    _aboutStoryCtrl.dispose();
    _fbUrlCtrl.dispose();
    _ytUrlCtrl.dispose();
    _igUrlCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final row = await _supabase
        .from('site_settings')
        .select()
        .eq('id', 2)
        .maybeSingle();

    if (row != null && mounted) {
      setState(() {
        _isLive = row['is_live'] == true;
        _liveTitleCtrl.text = row['live_title'] ?? '';
        _fbEmbedUrlCtrl.text = row['fb_live_embed_url'] ?? '';
        _aboutHeadlineCtrl.text = row['about_headline'] ?? '';
        _aboutStoryCtrl.text = row['about_story'] ?? '';
        _fbUrlCtrl.text = row['facebook_url'] ?? '';
        _ytUrlCtrl.text = row['youtube_url'] ?? '';
        _igUrlCtrl.text = row['instagram_url'] ?? '';
        _emailCtrl.text = row['contact_email'] ?? '';
        _phoneCtrl.text = row['contact_phone'] ?? '';
        _addressCtrl.text = row['office_address'] ?? '';
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    try {
      await _supabase.from('site_settings').update({
        'is_live': _isLive,
        'live_title': _liveTitleCtrl.text.trim(),
        'fb_live_embed_url': _fbEmbedUrlCtrl.text.trim(),
        'about_headline': _aboutHeadlineCtrl.text.trim(),
        'about_story': _aboutStoryCtrl.text.trim(),
        'facebook_url': _fbUrlCtrl.text.trim(),
        'youtube_url': _ytUrlCtrl.text.trim(),
        'instagram_url': _igUrlCtrl.text.trim(),
        'contact_email': _emailCtrl.text.trim(),
        'contact_phone': _phoneCtrl.text.trim(),
        'office_address': _addressCtrl.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', 2);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Site & Facebook Live settings saved.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving settings: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 901),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Facebook Live Broadcast Control',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 13),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Mark Broadcast as LIVE NOW',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Highlights the live player on plagro.com when a service or outreach is streaming.',
                        ),
                        activeColor: PlagroColors.liveCrimson,
                        value: _isLive,
                        onChanged: (v) => setState(() => _isLive = v),
                      ),
                      const SizedBox(height: 13),
                      TextField(
                        controller: _liveTitleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Broadcast Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _fbEmbedUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Facebook Live Embed URL (iframe src)',
                          hintText:
                          'https://www.facebook.com/plugins/video.php?href=...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 21),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About, Contact & Social Links',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 17),
                      TextField(
                        controller: _aboutHeadlineCtrl,
                        decoration: const InputDecoration(
                          labelText: 'About Headline',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _aboutStoryCtrl,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'About Us Story / Mandate',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _fbUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Facebook Page URL',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _ytUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'YouTube Channel URL',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _igUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Instagram Profile URL',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Contact Email',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _phoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Contact Phone',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _addressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Office / Outreach Address',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 25),
                      ElevatedButton.icon(
                        onPressed: _saving ? null : _saveSettings,
                        icon: const Icon(Icons.save),
                        label: Text(
                          _saving ? 'SAVING...' : 'SAVE ALL SITE SETTINGS',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 3: UPCOMING MEETINGS CRUD
// =============================================================================
class _MeetingsTab extends StatefulWidget {
  const _MeetingsTab();

  @override
  State<_MeetingsTab> createState() => _MeetingsTabState();
}

class _MeetingsTabState extends State<_MeetingsTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _meetings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMeetings();
  }

  Future<void> _fetchMeetings() async {
    setState(() => _loading = true);
    final data = await _supabase
        .from('meetings')
        .select()
        .order('event_date', ascending: true);
    if (mounted) {
      setState(() {
        _meetings = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    }
  }

  Future<void> _openMeetingDialog({Map<String, dynamic>? existing}) async {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final themeCtrl = TextEditingController(text: existing?['theme'] ?? '');
    final venueCtrl = TextEditingController(text: existing?['venue'] ?? '');
    final descCtrl = TextEditingController(text: existing?['description'] ?? '');
    final flyerCtrl = TextEditingController(text: existing?['flyer_url'] ?? '');
    DateTime selectedDate = existing?['event_date'] != null
        ? DateTime.tryParse(existing!['event_date']) ?? DateTime.now()
        : DateTime.now().add(const Duration(days: 8));

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'New Meeting' : 'Edit Meeting'),
          content: SizedBox(
            width: 521,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Meeting Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: themeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Theme',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: venueCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Venue',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  MediaUploadField(
                    controller: flyerCtrl,
                    label: 'Event Flyer Image',
                    folder: 'flyers',
                    category: PlagroMediaCategory.image,
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: descCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Event Date'),
                    subtitle: Text(
                      DateFormat('MMM dd, yyyy – HH:mm').format(selectedDate),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2036),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            selectedDate.hour,
                            selectedDate.minute,
                          );
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final payload = {
                  'title': titleCtrl.text.trim(),
                  'theme': themeCtrl.text.trim(),
                  'venue': venueCtrl.text.trim(),
                  'flyer_url': flyerCtrl.text.trim().isEmpty
                      ? null
                      : flyerCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'event_date': selectedDate.toUtc().toIso8601String(),
                };
                if (existing == null) {
                  await _supabase.from('meetings').insert(payload);
                } else {
                  await _supabase
                      .from('meetings')
                      .update(payload)
                      .eq('id', existing['id']);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                _fetchMeetings();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteMeeting(String id) async {
    await _supabase.from('meetings').delete().eq('id', id);
    _fetchMeetings();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming Meetings',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openMeetingDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('ADD MEETING'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: _meetings.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final m = _meetings[i];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(17),
                        title: Text(
                          m['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${m['theme'] ?? ''} • ${m['venue'] ?? ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _openMeetingDialog(existing: m),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: PlagroColors.liveCrimson,
                              ),
                              onPressed: () => _deleteMeeting(m['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 4: NEWS & BLOG ARTICLES CRUD
// =============================================================================
class _PostsTab extends StatefulWidget {
  const _PostsTab();

  @override
  State<_PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends State<_PostsTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    setState(() => _loading = true);
    final data = await _supabase
        .from('posts')
        .select()
        .order('published_at', ascending: false);
    if (mounted) {
      setState(() {
        _posts = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    }
  }

  Future<void> _openPostDialog({Map<String, dynamic>? existing}) async {
    String postType = existing?['post_type'] ?? 'blog';
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final authorCtrl = TextEditingController(
      text: existing?['author_name'] ?? 'PLAGRO Editorial',
    );
    final summaryCtrl = TextEditingController(text: existing?['summary'] ?? '');
    final contentCtrl = TextEditingController(text: existing?['content'] ?? '');
    final imageCtrl = TextEditingController(
      text: existing?['cover_image_url'] ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Publish Article / News' : 'Edit Post',
          ),
          content: SizedBox(
            width: 561,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: postType,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'blog',
                        child: Text('Blog Article'),
                      ),
                      DropdownMenuItem(
                        value: 'news',
                        child: Text('News Update'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => postType = v);
                    },
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: authorCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Author Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  MediaUploadField(
                    controller: imageCtrl,
                    label: 'Cover Image',
                    folder: 'posts',
                    category: PlagroMediaCategory.image,
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: summaryCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Short Summary',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: contentCtrl,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Full Article Body',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final rawTitle = titleCtrl.text.trim();
                final slug =
                    '${rawTitle.toLowerCase().replaceAll(RegExp(r'[^a-z1-9]+'), '-')}-${DateTime.now().millisecondsSinceEpoch}';

                final payload = {
                  'post_type': postType,
                  'title': rawTitle,
                  'slug': existing?['slug'] ?? slug,
                  'author_name': authorCtrl.text.trim(),
                  'summary': summaryCtrl.text.trim(),
                  'content': contentCtrl.text.trim(),
                  'cover_image_url': imageCtrl.text.trim().isEmpty
                      ? null
                      : imageCtrl.text.trim(),
                  'is_published': true,
                };

                if (existing == null) {
                  await _supabase.from('posts').insert(payload);
                } else {
                  await _supabase
                      .from('posts')
                      .update(payload)
                      .eq('id', existing['id']);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                _fetchPosts();
              },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePost(String id) async {
    await _supabase.from('posts').delete().eq('id', id);
    _fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'News & Blog Articles',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openPostDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('NEW POST'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: _posts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final p = _posts[i];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(17),
                        title: Text(
                          p['title'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '[${(p['post_type'] ?? 'blog').toString().toUpperCase()}] By ${p['author_name'] ?? ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _openPostDialog(existing: p),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: PlagroColors.liveCrimson,
                              ),
                              onPressed: () => _deletePost(p['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 5: UNFORGETTABLE MEMORIES (PHOTOS & VIDEOS)
// =============================================================================
class _MemoriesTab extends StatefulWidget {
  const _MemoriesTab();

  @override
  State<_MemoriesTab> createState() => _MemoriesTabState();
}

class _MemoriesTabState extends State<_MemoriesTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _memories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMemories();
  }

  Future<void> _fetchMemories() async {
    setState(() => _loading = true);
    final data = await _supabase
        .from('memories')
        .select()
        .order('created_at', ascending: false);
    if (mounted) {
      setState(() {
        _memories = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    }
  }

  Future<void> _openMemoryDialog() async {
    String mediaType = 'photo';
    final titleCtrl = TextEditingController();
    final eventCtrl = TextEditingController();
    final urlCtrl = TextEditingController(); // Used for video URL/upload
    final thumbCtrl = TextEditingController();
    final List<String> photoUrls = [];
    bool uploadingPhotos = false;
    bool savingMemory = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> pickPhotos() async {
            setDialogState(() => uploadingPhotos = true);
            try {
              final uploaded = await StorageUploadService.pickAndUploadMultiple(
                folder: 'memories',
                category: PlagroMediaCategory.image,
              );
              if (uploaded.isNotEmpty && ctx.mounted) {
                setDialogState(() => photoUrls.addAll(uploaded));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${uploaded.length} photo(s) uploaded.'),
                  ),
                );
              }
            } catch (e) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Photo upload failed: $e')),
                );
              }
            } finally {
              if (ctx.mounted) setDialogState(() => uploadingPhotos = false);
            }
          }

          return AlertDialog(
            title: const Text('Add Unforgettable Memory'),
            content: SizedBox(
              width: 540,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: mediaType,
                      decoration: const InputDecoration(
                        labelText: 'Media Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'photo', child: Text('Photo')),
                        DropdownMenuItem(
                          value: 'video',
                          child: Text('Video (MP4 or Embed URL)'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => mediaType = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Caption / Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: eventCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Event Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (mediaType == 'photo') ...[
                      Row(
                        children: [
                          Expanded(
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Event Photos (JPG/PNG/WebP)',
                                border: OutlineInputBorder(),
                              ),
                              child: Text(
                                photoUrls.isEmpty
                                    ? 'Select one or multiple photos'
                                    : '${photoUrls.length} photo(s) selected',
                                style: TextStyle(
                                  color: photoUrls.isEmpty
                                      ? PlagroColors.mutedText
                                      : PlagroColors.charcoalText,
                                  fontWeight: photoUrls.isEmpty
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: PlagroColors.midnightNavy,
                                foregroundColor: PlagroColors.royalGold,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                              onPressed: uploadingPhotos ? null : pickPhotos,
                              icon: uploadingPhotos
                                  ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: PlagroColors.royalGold,
                                ),
                              )
                                  : const Icon(
                                Icons.cloud_upload_outlined,
                                size: 20,
                              ),
                              label: Text(
                                uploadingPhotos ? 'UPLOADING...' : 'UPLOAD',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (photoUrls.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(photoUrls.length, (idx) {
                            final url = photoUrls[idx];
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(
                                    url,
                                    width: 78,
                                    height: 78,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: InkWell(
                                    onTap: () => setDialogState(
                                          () => photoUrls.removeAt(idx),
                                    ),
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: PlagroColors.liveCrimson,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(2),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ] else ...[
                      MediaUploadField(
                        controller: urlCtrl,
                        label: 'Video File (MP4/WebM) or Embed URL',
                        folder: 'memories',
                        category: PlagroMediaCategory.video,
                      ),
                      const SizedBox(height: 12),
                      MediaUploadField(
                        controller: thumbCtrl,
                        label: 'Video Cover Thumbnail (Optional)',
                        folder: 'memories/thumbnails',
                        category: PlagroMediaCategory.image,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: savingMemory ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: savingMemory || uploadingPhotos
                    ? null
                    : () async {
                  if (mediaType == 'photo' && photoUrls.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please upload at least one photo.'),
                      ),
                    );
                    return;
                  }

                  setDialogState(() => savingMemory = true);
                  try {
                    await _supabase.from('memories').insert({
                      'media_type': mediaType,
                      'title': titleCtrl.text.trim(),
                      'event_name': eventCtrl.text.trim(),
                      'media_url': mediaType == 'photo'
                          ? photoUrls.first
                          : urlCtrl.text.trim(),
                      'media_urls':
                      mediaType == 'photo' ? photoUrls : <String>[],
                      'thumbnail_url': mediaType == 'video' &&
                          thumbCtrl.text.trim().isNotEmpty
                          ? thumbCtrl.text.trim()
                          : null,
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                    _fetchMemories();
                  } finally {
                    if (ctx.mounted) {
                      setDialogState(() => savingMemory = false);
                    }
                  }
                },
                child: Text(savingMemory ? 'SAVING...' : 'Add Memory'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteMemory(String id) async {
    await _supabase.from('memories').delete().eq('id', id);
    _fetchMemories();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Unforgettable Memories',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: _openMemoryDialog,
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('ADD PHOTO / VIDEO'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: _memories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final item = _memories[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          item['media_type'] == 'video'
                              ? Icons.videocam
                              : Icons.image,
                          color: PlagroColors.royalGold,
                        ),
                        title: Text(item['title'] ?? ''),
                        subtitle: Text(item['event_name'] ?? ''),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: PlagroColors.liveCrimson,
                          ),
                          onPressed: () => _deleteMemory(item['id']),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 6: TESTIMONIES MANAGEMENT
// =============================================================================
class _TestimoniesTab extends StatefulWidget {
  const _TestimoniesTab();

  @override
  State<_TestimoniesTab> createState() => _TestimoniesTabState();
}

class _TestimoniesTabState extends State<_TestimoniesTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _testimonies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTestimonies();
  }

  Future<void> _fetchTestimonies() async {
    setState(() => _loading = true);
    final data = await _supabase
        .from('testimonies')
        .select()
        .order('created_at', ascending: false);
    if (mounted) {
      setState(() {
        _testimonies = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    }
  }

  Future<void> _openTestimonyDialog() async {
    final personCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final storyCtrl = TextEditingController();
    bool isFeatured = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Testimony'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: personCtrl,
                  decoration: const InputDecoration(labelText: 'Person Name'),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'City / Country'),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Testimony Title'),
                ),
                const SizedBox(height: 11),
                TextField(
                  controller: storyCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Testimony Story'),
                ),
                const SizedBox(height: 11),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Feature on Homepage'),
                  value: isFeatured,
                  onChanged: (v) => setDialogState(() => isFeatured = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _supabase.from('testimonies').insert({
                  'person_name': personCtrl.text.trim(),
                  'location': locationCtrl.text.trim(),
                  'title': titleCtrl.text.trim(),
                  'story': storyCtrl.text.trim(),
                  'is_featured': isFeatured,
                  'is_published': true,
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _fetchTestimonies();
              },
              child: const Text('Save Testimony'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _togglePublished(Map<String, dynamic> t) async {
    await _supabase
        .from('testimonies')
        .update({'is_published': !(t['is_published'] == true)})
        .eq('id', t['id']);
    _fetchTestimonies();
  }

  Future<void> _deleteTestimony(String id) async {
    await _supabase.from('testimonies').delete().eq('id', id);
    _fetchTestimonies();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Testimonies',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: _openTestimonyDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('ADD TESTIMONY'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: _testimonies.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final t = _testimonies[i];
                    final published = t['is_published'] == true;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(17),
                        title: Text(
                          '${t['title'] ?? ''} — ${t['person_name'] ?? ''}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(t['story'] ?? ''),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FilterChip(
                              label: Text(published ? 'Published' : 'Hidden'),
                              selected: published,
                              onSelected: (_) => _togglePublished(t),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: PlagroColors.liveCrimson,
                              ),
                              onPressed: () => _deleteTestimony(t['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 7: CONTACT MESSAGES INBOX
// =============================================================================
class _MessagesTab extends StatefulWidget {
  const _MessagesTab();

  @override
  State<_MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<_MessagesTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _messages = [];
  bool _onlyUnread = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    setState(() => _loading = true);
    final rows = await _supabase
        .from('contact_messages')
        .select()
        .order('created_at', ascending: false);

    if (mounted) {
      setState(() {
        _messages = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _visibleMessages {
    if (!_onlyUnread) return _messages;
    return _messages.where((m) => m['is_read'] != true).toList();
  }

  int get _unreadCount => _messages.where((m) => m['is_read'] != true).length;

  Future<void> _setReadStatus(String id, bool isRead) async {
    await _supabase
        .from('contact_messages')
        .update({'is_read': isRead})
        .eq('id', id);
    _fetchMessages();
  }

  Future<void> _deleteMessage(String id) async {
    await _supabase.from('contact_messages').delete().eq('id', id);
    _fetchMessages();
  }

  Future<void> _openMessageDialog(Map<String, dynamic> msg) async {
    final bool wasUnread = msg['is_read'] != true;
    if (wasUnread) {
      await _setReadStatus(msg['id'], true);
    }

    if (!mounted) return;

    final createdAt = DateTime.tryParse(
      (msg['created_at'] ?? '').toString(),
    )?.toLocal();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text(
                msg['subject'] ?? 'Inquiry',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        content: SizedBox(
          width: 541,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: PlagroColors.alabaster,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: PlagroColors.borderGray),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'From: ${msg['sender_name'] ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text('Email: ${msg['email'] ?? ''}'),
                      if ((msg['phone'] ?? '').toString().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text('Phone: ${msg['phone']}'),
                      ],
                      if (createdAt != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          'Received: ${DateFormat('MMM d, yyyy • h:mm a').format(createdAt)}',
                          style: const TextStyle(
                            color: PlagroColors.mutedText,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 19),
                Text(
                  msg['message'] ?? '',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await _setReadStatus(msg['id'], false);
            },
            icon: const Icon(Icons.mark_email_unread_outlined, size: 19),
            label: const Text('Mark Unread'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('DONE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Contact Messages',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (_unreadCount > 1) ...[
                        const SizedBox(width: 13),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: PlagroColors.royalGold,
                            borderRadius: BorderRadius.circular(21),
                          ),
                          child: Text(
                            '$_unreadCount Unread',
                            style: const TextStyle(
                              color: PlagroColors.midnightNavy,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Row(
                    children: [
                      FilterChip(
                        label: const Text('Unread Only'),
                        selected: _onlyUnread,
                        selectedColor: PlagroColors.royalGold,
                        onSelected: (v) => setState(() => _onlyUnread = v),
                      ),
                      const SizedBox(width: 9),
                      IconButton(
                        tooltip: 'Refresh Inbox',
                        icon: const Icon(Icons.refresh),
                        onPressed: _fetchMessages,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: _visibleMessages.isEmpty
                    ? Card(
                  child: Center(
                    child: Text(
                      _onlyUnread
                          ? 'No unread messages.'
                          : 'No contact messages received yet.',
                    ),
                  ),
                )
                    : ListView.separated(
                  itemCount: _visibleMessages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final msg = _visibleMessages[i];
                    final isRead = msg['is_read'] == true;
                    final dt = DateTime.tryParse(
                      (msg['created_at'] ?? '').toString(),
                    )?.toLocal();

                    return Card(
                      color: isRead
                          ? PlagroColors.pureWhite
                          : PlagroColors.softGoldTint,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(17),
                        onTap: () => _openMessageDialog(msg),
                        leading: CircleAvatar(
                          backgroundColor: isRead
                              ? PlagroColors.borderGray
                              : PlagroColors.midnightNavy,
                          child: Icon(
                            isRead
                                ? Icons.drafts_outlined
                                : Icons.mark_email_unread,
                            color: isRead
                                ? PlagroColors.mutedText
                                : PlagroColors.royalGold,
                            size: 21,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${msg['subject'] ?? 'No Subject'} — ${msg['sender_name'] ?? ''}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: isRead
                                      ? FontWeight.w600
                                      : FontWeight.w800,
                                ),
                              ),
                            ),
                            if (dt != null)
                              Text(
                                DateFormat('MMM d').format(dt),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: PlagroColors.mutedText,
                                ),
                              ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(
                            msg['message'] ?? '',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: isRead
                                  ? 'Mark as Unread'
                                  : 'Mark as Read',
                              icon: Icon(
                                isRead
                                    ? Icons.mark_email_unread_outlined
                                    : Icons.check_circle_outline,
                                color: PlagroColors.midnightNavy,
                              ),
                              onPressed: () =>
                                  _setReadStatus(msg['id'], !isRead),
                            ),
                            IconButton(
                              tooltip: 'Delete Message',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: PlagroColors.liveCrimson,
                              ),
                              onPressed: () => _deleteMessage(msg['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TAB 8: SUPER ADMIN STAFF MANAGEMENT
// =============================================================================
class _StaffManagementTab extends StatefulWidget {
  const _StaffManagementTab();

  @override
  State<_StaffManagementTab> createState() => _StaffManagementTabState();
}

class _StaffManagementTabState extends State<_StaffManagementTab> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _staffList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Future<void> _fetchStaff() async {
    setState(() => _loading = true);
    final rows = await _supabase
        .from('staff_profiles')
        .select()
        .order('created_at', ascending: false);

    if (mounted) {
      setState(() {
        _staffList = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  Future<void> _updateRole(String id, String newRole) async {
    await _supabase
        .from('staff_profiles')
        .update({'role': newRole})
        .eq('id', id);
    _fetchStaff();
  }

  Future<void> _toggleActive(Map<String, dynamic> member) async {
    final currentUserId = _supabase.auth.currentUser?.id;
    final id = member['id'].toString();
    final currentlyActive = member['is_active'] == true;

    if (id == currentUserId && currentlyActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You cannot suspend your own active Super Admin account.'),
        ),
      );
      return;
    }

    await _supabase
        .from('staff_profiles')
        .update({'is_active': !currentlyActive})
        .eq('id', id);
    _fetchStaff();
  }

  Future<void> _openCreateStaffDialog() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String selectedRole = 'editor';
    bool creating = false;
    String? errMsg;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Provision New Staff Account'),
          content: SizedBox(
            width: 461,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (errMsg != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F3),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        errMsg!,
                        style: const TextStyle(
                          color: PlagroColors.liveCrimson,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                  ],
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Staff Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Initial Password (min 9 chars)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 13),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'editor', child: Text('Editor')),
                      DropdownMenuItem(
                        value: 'super_admin',
                        child: Text('Super Admin'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedRole = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: creating ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: creating
                  ? null
                  : () async {
                if (nameCtrl.text.trim().isEmpty ||
                    !emailCtrl.text.contains('@') ||
                    passwordCtrl.text.length < 9) {
                  setDialogState(() {
                    errMsg =
                    'Enter full name, valid email, and a password of at least 9 characters.';
                  });
                  return;
                }

                setDialogState(() {
                  creating = true;
                  errMsg = null;
                });

                try {
                  final res = await _supabase.functions.invoke(
                    'create-staff-user',
                    body: {
                      'full_name': nameCtrl.text.trim(),
                      'email': emailCtrl.text.trim(),
                      'password': passwordCtrl.text,
                      'role': selectedRole,
                    },
                  );

                  final data = res.data;
                  if (res.status >= 401 ||
                      (data is Map && data['error'] != null)) {
                    throw Exception(
                      data is Map
                          ? data['error'].toString()
                          : 'Failed to create staff account.',
                    );
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  _fetchStaff();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Staff account created.'),
                      ),
                    );
                  }
                } catch (e) {
                  setDialogState(() {
                    creating = false;
                    errMsg =
                    '${e.toString().replaceFirst('Exception: ', '')}\n(Ensure the create-staff-user Edge Function is deployed.)';
                  });
                }
              },
              child: Text(creating ? 'CREATING...' : 'CREATE ACCOUNT'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1001),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Staff & Access Control',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: _openCreateStaffDialog,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('NEW STAFF'),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Expanded(
                child: ListView.separated(
                  itemCount: _staffList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 13),
                  itemBuilder: (_, i) {
                    final member = _staffList[i];
                    final isActive = member['is_active'] == true;
                    final role = (member['role'] ?? 'editor').toString();

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(17),
                        leading: CircleAvatar(
                          backgroundColor: isActive
                              ? PlagroColors.midnightNavy
                              : PlagroColors.borderGray,
                          child: Icon(
                            Icons.person,
                            color: isActive
                                ? PlagroColors.royalGold
                                : PlagroColors.mutedText,
                          ),
                        ),
                        title: Text(
                          member['full_name'] ?? 'Staff Member',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'ID: ${member['id']} • ${isActive ? 'Active' : 'Suspended'}',
                        ),
                        trailing: Wrap(
                          spacing: 11,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            DropdownButton<String>(
                              value: role,
                              items: const [
                                DropdownMenuItem(
                                  value: 'editor',
                                  child: Text('Editor'),
                                ),
                                DropdownMenuItem(
                                  value: 'super_admin',
                                  child: Text('Super Admin'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  _updateRole(member['id'].toString(), v);
                                }
                              },
                            ),
                            FilterChip(
                              label: Text(isActive ? 'Active' : 'Suspended'),
                              selected: isActive,
                              selectedColor: PlagroColors.royalGold,
                              onSelected: (_) => _toggleActive(member),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}