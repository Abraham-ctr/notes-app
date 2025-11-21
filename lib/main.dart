import 'package:flutter/material.dart';
import 'package:notes_app/auth_provider.dart';
import 'package:notes_app/login_screen.dart';
import 'package:notes_app/notes_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://dwnzjzzbxhldfljuvvex.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR3bnpqenpieGhsZGZsanV2dmV4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM3NDY4NDksImV4cCI6MjA3OTMyMjg0OX0.YCEt8STxB-6khmzNVhR6qk56rHC61SunDtSNdRKYm4s';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(anonKey: supabaseAnonKey, url: supabaseUrl);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => NotesProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: LoginScreen(),
    );
  }
}
