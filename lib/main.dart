import 'package:flutter/material.dart';
import 'package:video/app/video_app.dart';
import 'package:video/features/auth/data/session_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final token = await const SessionStorage().readToken();
  runApp(VideoApp(isLoggedIn: token != null));
}
