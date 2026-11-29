import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/plagro_page_shell.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  Map<String, dynamic>? _settings;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final row = await _supabase
        .from('site_settings')
        .select()
        .eq('id', 1)
        .maybeSingle();
    if (mounted) setState(() => _settings = row);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    try {
      await _supabase.from('contact_messages').insert({
        'sender_name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'subject': _subjectCtrl.text.trim(),
        'message': _messageCtrl.text.trim(),
      });

      _nameCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      _subjectCtrl.clear();
      _messageCtrl.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message sent to PLAGRO. Thank you for reaching out.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlagroPageShell(
      sectionEyebrow: 'Connect With Us',
      pageTitle: 'Contact PLAGRO',
      pageSubtitle:
      'Reach out for partnerships, ministry inquiries, prayer, or outreach support.',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Wrap(
              spacing: 28,
              runSpacing: 28,
              children: [
                SizedBox(
                  width: 560,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Send a Message',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 18),
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _emailCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => v == null || !v.contains('@')
                                  ? 'Enter a valid email'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _phoneCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number (Optional)',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _subjectCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Subject',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _messageCtrl,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Message',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _sending ? null : _submitForm,
                              child: Text(
                                _sending ? 'SENDING...' : 'SEND MESSAGE',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 420,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Outreach Channels',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Email: ${_settings?['contact_email'] ?? 'info@plagro.com'}',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Phone: ${_settings?['contact_phone'] ?? ''}',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Address: ${_settings?['office_address'] ?? ''}',
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Follow PLAGRO',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _socialLink('Facebook', _settings?['facebook_url']),
                              _socialLink('YouTube', _settings?['youtube_url']),
                              _socialLink('Instagram', _settings?['instagram_url']),
                              _socialLink('X', _settings?['x_url']),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialLink(String label, String? url) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: PlagroColors.midnightNavy,
        side: const BorderSide(color: PlagroColors.royalGold),
      ),
      onPressed: () async {
        if (url != null && url.isNotEmpty) {
          await launchUrl(Uri.parse(url));
        }
      },
      child: Text(label),
    );
  }
}