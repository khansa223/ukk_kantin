import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightGreyColor, // Background abu-abu muda sesuai desain
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Gambar Logo (Hero Image)
            Container(
              width: 130,
              height: 150,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/logo.png'),
                ),
              ),
            ),
            const SizedBox(height: 50),

            // 2. Judul Besar
            Text(
              'Selamat Datang!',
              style: blackTextStyle.copyWith(
                fontSize: 24,
                fontWeight: extraBold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Silakan masuk atau daftar untuk lanjut',
              style: greyTextStyle.copyWith(
                fontSize: 14,
                fontWeight: medium,
              ),
            ),
            
            const SizedBox(height: 50),

            // 3. Tombol SIGN IN (Masuk)
            Container(
              width: 300,
              height: 50,
              margin: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/sign-in');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor, // Merah
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18), // Radius sesuai desain
                  ),
                ),
                child: Text(
                  'Sign In',
                  style: whiteTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: bold,
                  ),
                ),
              ),
            ),

            // 4. Tombol SIGN UP (Daftar)
            Container(
              width: 300,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/sign-up');
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: kPrimaryColor, width: 2), // Garis Merah
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  'Sign Up',
                  style: primaryTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}