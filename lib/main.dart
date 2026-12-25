import 'package:flutter/material.dart';
import 'package:localfixers/app/app.dart';
import 'package:localfixers/core/firebase/firebase_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseInitializer.initialize();
  runApp(const LocalFixersApp());
}