import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api.dart';
import 'services/reminders.dart';
import 'screens/login.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await Reminders.initialize();
  runApp(TaskFlow(prefs: prefs));
}

class TaskFlow extends StatefulWidget {
  final SharedPreferences prefs;
  const TaskFlow({super.key, required this.prefs});
  @override
  State<TaskFlow> createState() => _TaskFlowState();
}

class _TaskFlowState extends State<TaskFlow> {
  late bool dark = widget.prefs.getBool('dark') ?? false;
  late final Api api = Api(
    restUrl: widget.prefs.getString('restUrl') ?? 'http://10.0.2.2:8082',
    soapUrl:
        widget.prefs.getString('soapUrl') ??
        'http://10.0.2.2:8090/taskflow-soap/PlanificationTacheService',
  );
  Map<String, dynamic>? user;
  void toggleTheme() {
    setState(() => dark = !dark);
    widget.prefs.setBool('dark', dark);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TaskFlow',
    debugShowCheckedModeBanner: false,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    home: user == null
        ? LoginScreen(
            api: api,
            prefs: widget.prefs,
            onLogin: (u) => setState(() => user = u),
          )
        : HomeScreen(
            api: api,
            user: user!,
            dark: dark,
            onTheme: toggleTheme,
            onLogout: () async {
              try {
                await api.request('POST', '/auth/logout');
              } catch (_) {
                /* Clear local session even if server is down. */
              }
              try {
                await Reminders.cancelAll();
              } finally {
                api.token = null;
                if (mounted) setState(() => user = null);
              }
            },
          ),
  );
  ThemeData theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff635bff),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff5f6fb)
          : const Color(0xff11131c),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
