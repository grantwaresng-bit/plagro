import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/plagro_page_shell.dart';

class TestimoniesScreen extends StatefulWidget {
  const TestimoniesScreen({super.key});

  @override
  State<TestimoniesScreen> createState() => _TestimoniesScreenState();
}

class _TestimoniesScreenState extends State<TestimoniesScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _testimonies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTestimonies();
  }

  Future<void> _loadTestimonies() async {
    final rows = await _supabase
        .from('testimonies')
        .select()
        .eq('is_published', true)
        .order('created_at', ascending: false);
    if (mounted) {
      setState(() {
        _testimonies = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlagroPageShell(
      sectionEyebrow: 'Impact & Transformation',
      pageTitle: 'Testimonies',
      pageSubtitle:
      'Stories of grace, restoration, and divine greatness across PLAGRO outreaches.',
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
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              children: _testimonies.map((t) {
                return SizedBox(
                  width: 490,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t['title'] ?? 'Testimony',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '"${t['story'] ?? ''}"',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '${t['person_name'] ?? ''}  •  ${t['location'] ?? ''}',
                            style: const TextStyle(
                              color: PlagroColors.burnishedGold,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}