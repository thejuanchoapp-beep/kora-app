import 'package:flutter/material.dart';
import 'ui/home_screen.dart';
void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const KoraApp()); }
class KoraApp extends StatelessWidget {
  const KoraApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'Kora', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C5CFF), brightness: Brightness.dark)),
    home: const HomeScreen(),
  );
}