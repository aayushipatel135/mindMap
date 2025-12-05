import 'package:flutter/material.dart';
import 'package:mindmap/models/mood_entry.dart';

class PreferencePrompt extends StatefulWidget {
  const PreferencePrompt({
    super.key,
    required this.onSubmit,
  });

  final Future<void> Function(MoodEntry) onSubmit;

  @override
  State<PreferencePrompt> createState() => _PreferencePromptState();
}

class _PreferencePromptState extends State<PreferencePrompt> {
  final _noteController = TextEditingController();
  final _moods = const [
    'Calm',
    'Happy',
    'Anxious',
    'Stressed',
    'Low',
    'Tired',
  ];
  final _focus = const [
    'Breathing',
    'Yoga',
    'Workout',
    'Mindfulness',
    'Journaling',
  ];

  String _selectedMood = 'Calm';
  String _selectedFocus = 'Breathing';
  double _intensity = 5;
  double _stress = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _submitting = true);
    final entry = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      moodType: _selectedMood,
      intensity: _intensity.round(),
      stressLevel: _stress.round(),
      activities: [_selectedFocus],
      tags: const [],
      notes: _noteController.text,
      createdAt: DateTime.now(),
    );
    await widget.onSubmit(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'How can MindMap support you right now?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Text(
            'Choose how you feel and what type of care you prefer. Suggestions will be tailored instantly.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Text('Current mood'),
          const SizedBox(height: 8),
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
          _SliderField(
            label: 'Emotion intensity',
            value: _intensity,
            onChanged: (value) => setState(() => _intensity = value),
          ),
          _SliderField(
            label: 'Stress level',
            value: _stress,
            onChanged: (value) => setState(() => _stress = value),
          ),
          const SizedBox(height: 8),
          Text('Preferred activity'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _focus
                .map(
                  (focus) => ChoiceChip(
                    label: Text(focus),
                    selected: _selectedFocus == focus,
                    onSelected: (_) => setState(() => _selectedFocus = focus),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Anything else you need?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submitting ? null : _save,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('See my suggestions'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderField extends StatelessWidget {
  const _SliderField({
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
