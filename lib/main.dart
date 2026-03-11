import 'package:flutter/material.dart';
import 'package:flutter_localdb/screens/note_list_screen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  databaseFactory = databaseFactoryFfiWeb;
  await initializeDateFormatting('th', null);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'บันทึกของฉัน 🌸',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const NoteListScreen(),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF6B9D),
        brightness: Brightness.light,
      ).copyWith(
        primary: const Color(0xFFFF6B9D),
        secondary: const Color(0xFF6ECFFF),
        tertiary: const Color(0xFFFFD166),
        surface: const Color(0xFFFFF8FC),
        surfaceContainerHighest: const Color(0xFFFFEEF5),
      ),
      scaffoldBackgroundColor: const Color(0xFFFFF8FC),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFF8FC),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Color(0xFF2D2D2D),
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: Color(0xFFFF6B9D)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFFFF6B9D),
        foregroundColor: Colors.white,
        shape: StadiumBorder(),
        extendedPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFF0F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
        ),
        labelStyle: const TextStyle(color: Color(0xFFFF6B9D)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFF6B9D),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}