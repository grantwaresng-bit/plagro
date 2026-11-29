import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/plagro_page_shell.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _settings;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAbout();
  }

  Future<void> _loadAbout() async {
    final res = await _supabase
        .from('site_settings')
        .select()
        .eq('id', 1)
        .maybeSingle();
    if (mounted) {
      setState(() {
        _settings = res;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlagroPageShell(
      sectionEyebrow: 'Platform for Greatness Outreach',
      pageTitle: 'About PLAGRO',
      pageSubtitle:
      'Positioning the Church and the World for Divine Greatness.',
      body: _loading
          ? const Padding(
        padding: EdgeInsets.all(64),
        child: Center(child: CircularProgressIndicator()),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _settings?['about_headline'] ??
                              'Positioning the Church and the World for Divine Greatness',
                          style:
                          Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _settings?['about_story'] ?? '',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: [
                    SizedBox(
                      width: 490,
                      child: _pillarCard(
                        context,
                        'Our Vision',
                        _settings?['vision_statement'] ?? '',
                      ),
                    ),
                    SizedBox(
                      width: 490,
                      child: _pillarCard(
                        context,
                        'Our Mission',
                        _settings?['mission_statement'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillarCard(BuildContext context, String title, String text) {
    return Card(
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: PlagroColors.royalGold, width: 4),
          ),
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}