import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  
  @override
  void initState() {
    super.initState();
    // Timer: Setelah 3 detik, pindah ke halaman 'welcome' (Halaman Sign In/Sign Up)
    Timer(const Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor, // Warna Merah sesuai theme.dart
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Menampilkan Logo
            Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/logo.png'),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Teks Nama Aplikasi (Opsional, sesuai desain ada teks "WAROENG JAMBOEL")
            Text(
              'Kantin',
              style: whiteTextStyle.copyWith(
                fontSize: 24,
                fontWeight: extraBold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}