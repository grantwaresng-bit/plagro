import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/plagro_page_shell.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _meetings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMeetings();
  }

  Future<void> _loadMeetings() async {
    final rows = await _supabase
        .from('meetings')
        .select()
        .order('event_date', ascending: true);
    if (mounted) {
      setState(() {
        _meetings = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlagroPageShell(
      sectionEyebrow: 'Gatherings & Convocations',
      pageTitle: 'Upcoming Meetings',
      pageSubtitle:
      'Join PLAGRO conferences, leadership sessions, and outreach meetings.',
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
            child: _meetings.isEmpty
                ? const Card(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text('No upcoming meetings scheduled yet.'),
                ),
              ),
            )
                : Column(
              children: _meetings.map((m) {
                final dt = DateTime.tryParse(
                  (m['event_date'] ?? '').toString(),
                )?.toLocal();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          if ((m['theme'] ?? '')
                              .toString()
                              .isNotEmpty)
                            Text(
                              m['theme'].toString().toUpperCase(),
                              style: const TextStyle(
                                color: PlagroColors.burnishedGold,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          const SizedBox(height: 6),
                          Text(
                            m['title'] ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Venue: ${m['venue'] ?? ''}'
                                '${dt != null ? '  •  ${DateFormat('EEEE, MMM d, yyyy – h:mm a').format(dt)}' : ''}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: PlagroColors.mutedText,
                            ),
                          ),
                          if ((m['description'] ?? '')
                              .toString()
                              .isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              m['description'],
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge,
                            ),
                          ],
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