import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _setTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
    _saveTheme(isDark);
  }

  void _resetTheme() {
    setState(() {
      _themeMode = ThemeMode.light;
    });
    _saveTheme(false);
  }

  Future<void> _saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isDarkMode", isDark);
  }

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool("isDarkMode") ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Flutter Assignment",
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: HomePage(
        isDarkMode: _themeMode == ThemeMode.dark,
        setTheme: _setTheme,
        resetTheme: _resetTheme,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) setTheme;
  final VoidCallback resetTheme;

  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.setTheme,
    required this.resetTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;
  bool _showImage1 = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = prefs.getInt("counter") ?? 0;
      _showImage1 = prefs.getBool("showImage1") ?? true;
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("counter", _counter);
    await prefs.setBool("showImage1", _showImage1);
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      _showImage1 = !_showImage1;
    });
    _saveState();
  }

  Future<void> _reset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Reset"),
        content: const Text(
            "Are you sure you want to reset? This will clear all saved data."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.restart_alt),
            label: const Text("Reset"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      setState(() {
        _counter = 0;
        _showImage1 = true;
      });
      widget.resetTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Flutter CW-01"),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Counter
              const Text('You have pressed increment this many times:'),
              Text(
                '$_counter',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _incrementCounter,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Increment"),
              ),
              const SizedBox(height: 30),

              // Image with smooth cross-fade
              AnimatedCrossFade(
                firstChild:
                    Image.asset("assets/image1.png", height: 200),
                secondChild:
                    Image.asset("assets/image2.png", height: 200),
                crossFadeState: _showImage1
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                duration: const Duration(milliseconds: 500),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _toggleImage,
                icon: const Icon(Icons.swap_horiz),
                label: const Text("Toggle Image"),
              ),
              const SizedBox(height: 30),

              // Theme toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wb_sunny, color: Colors.amber),
                  const SizedBox(width: 5),
                  const Text("Light"),
                  Switch(
                    value: widget.isDarkMode,
                    onChanged: widget.setTheme,
                  ),
                  const Text("Dark"),
                  const SizedBox(width: 5),
                  const Icon(Icons.dark_mode, color: Colors.indigo),
                ],
              ),
              const SizedBox(height: 30),

              // Reset
              ElevatedButton.icon(
                onPressed: _reset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.restart_alt),
                label: const Text("Reset"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
