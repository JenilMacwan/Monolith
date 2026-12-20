import 'package:testapp/article/article_list.dart';
import 'package:testapp/provider/reader_provider.dart';
import 'package:testapp/services/news_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:testapp/provider/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Widget _buildStat(BuildContext context, String count, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  final TextEditingController _nameEditController = TextEditingController();
  final TextEditingController _emailEditController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ReaderProvider>().updateProfile(
      _nameEditController.text,
      _emailEditController.text,
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  void _library(bool saved) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          final reader = context.watch<ReaderProvider>();
          return Scaffold(
            appBar: AppBar(
              title: Text(saved ? 'Saved Articles' : 'Reading History'),
            ),
            body: ArticleList(
              articles: saved ? reader.saved : reader.history,
              emptyMessage: saved
                  ? 'Tap the bookmark on an article to save it here.'
                  : reader.keepHistory
                  ? 'Articles you open will appear here.'
                  : 'Reading history is paused.',
            ),
          );
        },
      ),
    );
  }

  void _info(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameEditController.dispose();
    _emailEditController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reader = context.watch<ReaderProvider>();
    final topics = reader.topics;
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  child: reader.name.isEmpty
                      ? const Icon(Icons.person_outline)
                      : Text(reader.name.characters.first.toUpperCase()),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reader.name.isEmpty ? 'Monolith reader' : reader.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reader.email.isEmpty ? 'Local profile' : reader.email,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    _nameEditController.text = reader.name;
                    _emailEditController.text = reader.email;
                    showModalBottomSheet(
                      isScrollControlled: true,
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (BuildContext context) {
                        return SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            20,
                            20,
                            20 + MediaQuery.of(context).viewInsets.bottom,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Update Your Profile',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameEditController,
                                  keyboardType: TextInputType.text,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Name',
                                    hintText: 'Enter your name',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailEditController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    labelText: 'Email (optional)',
                                    hintText: 'Enter your Email',
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        (value.trim().isNotEmpty &&
                                            !RegExp(
                                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                            ).hasMatch(value.trim()))) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _submit,
                                  child: const Text('Save'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card.filled(
              color: colorScheme.surfaceContainerLow,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _buildStat(context, '${reader.saved.length}', 'Saved'),
                    const SizedBox(height: 32, child: VerticalDivider()),
                    _buildStat(context, '${reader.history.length}', 'Read'),
                    const SizedBox(height: 32, child: VerticalDivider()),
                    _buildStat(context, '${topics.length}', 'Topics'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            const Text(
              'Your Library',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.bookmark_border),
                    title: const Text('Saved Articles'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _library(true),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: const Text('Reading History'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _library(false),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            const Text(
              'Preferred Topics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Find these sections in Search under My topics.'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: NewsService.sectionMap.keys.map((topic) {
                final isSelected = topics.contains(topic);
                return FilterChip(
                  label: Text(topic),
                  selected: isSelected,
                  onSelected: (selected) => reader.setTopic(topic, selected),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            const Text(
              'Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      isDark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: Text(isDark ? 'Dark Mode' : 'Light Mode'),
                    subtitle: Text(
                      isDark
                          ? 'App is set to Dark Mode'
                          : 'App is set to Light Mode',
                    ),
                    value: isDark,
                    onChanged: (value) {
                      context.read<ThemeProvider>().toggleTheme(value);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.history),
                    title: const Text('Reading history'),
                    subtitle: const Text(
                      'Remember the last 50 articles on this device',
                    ),
                    value: reader.keepHistory,
                    onChanged: reader.setHistory,
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Article Text Size',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'Small',
                                label: Text('Small'),
                              ),
                              ButtonSegment(
                                value: 'Medium',
                                label: Text('Medium'),
                              ),
                              ButtonSegment(
                                value: 'Large',
                                label: Text('Large'),
                              ),
                            ],
                            selected: {reader.textSize},
                            onSelectionChanged: (newSelection) {
                              reader.setSize(newSelection.single);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            const Text(
              'Support',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: const Text('Help & FAQ'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _info(
                      'Help & FAQ',
                      'Search by keyword or swipe between sections. Select preferred topics in Profile to build your My topics feed. Tap a bookmark to save a story or tap again to remove it.',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy & data'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _info(
                      'Privacy & data',
                      'Monolith stores your profile, preferences, saved stories and reading history on this device. Searches and section requests go to The Guardian. Opening articles also informs recommendations during this session.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: reader.history.isEmpty
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Clear history'),
                            content: const Text(
                              'Remove all articles from reading history? Saved articles will be kept.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  reader.clearHistory();
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  'Clear history',
                                  style: TextStyle(color: colorScheme.error),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                icon: Icon(Icons.delete_outline, color: colorScheme.error),
                label: Text(
                  'Clear history',
                  style: TextStyle(color: colorScheme.error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
