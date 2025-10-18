import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'utils/firebase_init.dart';
import 'services/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  runApp(const XavierFindApp());
}

class XavierFindApp extends StatelessWidget {
  const XavierFindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XavierFind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
            .copyWith(secondary: Colors.amber),
      ),
      home: const AuthGate(),
    );
  }
}
