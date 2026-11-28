import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';  // ✅ ADD THIS

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ybopydblpexthbuyuryb.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlib3B5ZGJscGV4dGhidXl1cnliIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxMTY2MzIsImV4cCI6MjA3NTY5MjYzMn0.o9m3e0rWJuSpFEwUkDxDiPJ8YBtHsFVCBcbyNQg5tUE',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beneficiary Management System',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),  // ✅ CHANGED FROM HomeScreen() widget
    );
  }
}