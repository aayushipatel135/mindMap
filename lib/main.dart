import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mindmap/providers/journal_provider.dart';
import 'package:mindmap/providers/mood_provider.dart';
import 'package:mindmap/providers/preferences_provider.dart';
import 'package:mindmap/screens/home_shell.dart';
import 'package:mindmap/services/ai_advice_service.dart';
import 'package:mindmap/services/analytics_service.dart';
import 'package:mindmap/services/content_service.dart';
import 'package:mindmap/services/local_storage_service.dart';
import 'package:mindmap/services/notification_service.dart';
import 'package:mindmap/services/recommendation_engine.dart';
import 'package:mindmap/widgets/preference_prompt.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final localStorage = LocalStorageService(prefs);
  final notificationService =
      NotificationService(FlutterLocalNotificationsPlugin());

  runApp(
    MindMapApp(
      localStorage: localStorage,
      notificationService: notificationService,
    ),
  );
}

class MindMapApp extends StatelessWidget {
  const MindMapApp({
    super.key,
    required this.localStorage,
    required this.notificationService,
  });

  final LocalStorageService localStorage;
  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: notificationService),
        ChangeNotifierProvider(
          create: (_) => PreferencesProvider(
            localStorageService: localStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MoodProvider(
            localStorageService: localStorage,
            recommendationEngine: RecommendationEngine(),
            analyticsService: AnalyticsService(),
            aiAdviceService: AiAdviceService(),
            contentService: ContentService(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => JournalProvider(
            localStorageService: localStorage,
          ),
        ),
      ],
      child: const _BootstrapHost(),
    );
  }
}

class _BootstrapHost extends StatefulWidget {
  const _BootstrapHost();

  @override
  State<_BootstrapHost> createState() => _BootstrapHostState();
}

class _BootstrapHostState extends State<_BootstrapHost> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    final prefsProvider = context.read<PreferencesProvider>();
    final moodProvider = context.read<MoodProvider>();
    final journalProvider = context.read<JournalProvider>();
    await prefsProvider.initialize();
    await moodProvider.initialize(prefsProvider.preferences);
    await journalProvider.initialize();
    if (mounted) {
      setState(() => _ready = true);
      WidgetsBinding.instance.addPostFrameCallback((_) => _promptPreference());
    }
  }

  Future<void> _promptPreference() async {
    if (!mounted) return;
    final moodProvider = context.read<MoodProvider>();
    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      builder: (context) => PreferencePrompt(
        onSubmit: (entry) async {
          await moodProvider.addMoodEntry(entry);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindMap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: _ready
          ? const HomeShell()
          : const Scaffold(
              body: Center(child: CircularProgressIndicator.adaptive()),
            ),
    );
  }
}
