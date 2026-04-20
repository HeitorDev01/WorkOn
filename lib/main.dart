import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:workon_dart/features/auth/presentation/auth_gate.dart';
import 'package:workon_dart/notification_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.solicitarPermissoes();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const WorkOnApp()); 
}

class WorkOnApp extends StatelessWidget {
  const WorkOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'WorkOn',
      debugShowCheckedModeBanner: false,
      // A MÁGICA ACONTECE AQUI:
      home: AuthGate(), 
      
    );
  }
}