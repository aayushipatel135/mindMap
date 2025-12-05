import 'package:flutter/material.dart';
import 'package:mindmap/models/mood_entry.dart';
import 'package:mindmap/providers/mood_provider.dart';
import 'package:mindmap/screens/settings_screen.dart';
import 'package:provider/provider.dart';

class MoodEntryScreen extends StatefulWidget {
  const MoodEntryScreen({super.key});

  @override
  State<MoodEntryScreen> createState() => _MoodEntryScreenState();
}

class _MoodEntryScreenState extends State<MoodEntryScreen> {
  void _openMoodSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const _MoodEntryForm(),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moodProvider = context.watch<MoodProvider>();
    final entries = moodProvider.entries;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MindMap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openMoodSheet,
        icon: const Icon(Icons.add_reaction_outlined),
        label: const Text('Log mood'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'How are you today?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              moodProvider.dailyQuote,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (entries.isEmpty)
              const _EmptyState()
            else
              ...entries.take(5).map(
                    (entry) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(entry.moodType.characters.first),
                        ),
                        title: Text(entry.moodType),
                        subtitle: Text(
                          'Intensity ${entry.intensity}/10 · Stress ${entry.stressLevel}/10',
                        ),
                        trailing: Text(
                          '${entry.createdAt.month}/${entry.createdAt.day}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _MoodEntryForm extends StatefulWidget {
  const _MoodEntryForm();

  @override
  State<_MoodEntryForm> createState() => _MoodEntryFormState();
}

class _MoodEntryFormState extends State<_MoodEntryForm> {
  final _notesController = TextEditingController();
  final List<String> _moods = const [
    'Happy',
    'Calm',
    'Stressed',
    'Anxious',
    'Sad',
    'Low',
    'Grateful',
  ];
  final List<String> _activities = const [
    'Work',
    'Family',
    'Friends',
    'Sleep',
    'Study',
    'Exercise',
    'Food',
    'Travel',
  ];
  final List<String> _tags = const [
    'Energy',
    'Focus',
    'Motivation',
    'Creativity',
    'Rest',
  ];

  String _selectedMood = 'Calm';
  int _intensity = 5;
  int _stress = 5;
  final Set<String> _selectedActivities = {};
  final Set<String> _selectedTags = {};
  bool _submitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final moodProvider = context.read<MoodProvider>();
    setState(() => _submitting = true);
    final entry = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      moodType: _selectedMood,
      intensity: _intensity,
      stressLevel: _stress,
      activities: _selectedActivities.toList(),
      tags: _selectedTags.toList(),
      notes: _notesController.text,
      createdAt: DateTime.now(),
    );
    try {
      await moodProvider.addMoodEntry(entry);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 4,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Log your mood',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: _moods
                .map(
                  (mood) => ChoiceChip(
                    label: Text(mood),
                    selected: _selectedMood == mood,
                    onSelected: (_) => setState(() => _selectedMood = mood),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          _SliderRow(
            label: 'Intensity',
            value: _intensity.toDouble(),
            onChanged: (value) =>
                setState(() => _intensity = value.round().clamp(1, 10)),
          ),
          _SliderRow(
            label: 'Stress',
            value: _stress.toDouble(),
            onChanged: (value) =>
                setState(() => _stress = value.round().clamp(1, 10)),
          ),
          _ChipSelector(
            title: 'Activities',
            values: _activities,
            selected: _selectedActivities,
          ),
          _ChipSelector(
            title: 'Tags',
            values: _tags,
            selected: _selectedTags,
          ),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const CircularProgressIndicator.adaptive()
                : const Text('Save entry'),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label ${value.round()}/10'),
        Slider(
          value: value,
          min: 1,
          max: 10,
          divisions: 9,
          label: value.round().toString(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ChipSelector extends StatefulWidget {
  const _ChipSelector({
    required this.title,
    required this.values,
    required this.selected,
  });

  final String title;
  final List<String> values;
  final Set<String> selected;

  @override
  State<_ChipSelector> createState() => _ChipSelectorState();
}

class _ChipSelectorState extends State<_ChipSelector> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: widget.values
              .map(
                (value) => FilterChip(
                  label: Text(value),
                  selected: widget.selected.contains(value),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        widget.selected.add(value);
                      } else {
                        widget.selected.remove(value);
                      }
                    });
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.self_improvement, size: 64),
        const SizedBox(height: 12),
        Text(
          'No mood entries yet.\nLog how you feel to unlock insights.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
