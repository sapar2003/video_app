import 'package:flutter/material.dart';
import 'package:video/features/auth/presentation/login_page.dart';
import 'package:video/features/home/presentation/home_page.dart';

class VideoApp extends StatelessWidget {
  const VideoApp({super.key, required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const HomePage() : const LoginPage(),
    );
  }
}
