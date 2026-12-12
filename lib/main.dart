import 'package:material_ui/material_ui.dart';
import 'package:pokemonapi/screens/digimon_list_screen.dart';

void main() {
  runApp(const DigimonApp());
}

class DigimonApp extends StatefulWidget {
  const DigimonApp({super.key});

  @override
  State<DigimonApp> createState() => _DigimonAppState();
}

class _DigimonAppState extends State<DigimonApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleThemeMode() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color seedColor = Color(0xFFFF6B00);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digimon API',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: DigimonListScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleThemeMode,
      ),
    );
  }
}