import 'package:aidbridge/app/app.dart';
import 'package:aidbridge/core/services/local_bootstrap_service.dart';
import 'package:aidbridge/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalBootstrapService.initialize();
  runApp(const ProviderScope(child: AidBridgeApp()));
}
