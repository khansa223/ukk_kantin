import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/services/api_service.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController usernameController = TextEditingController(text: '');
  final TextEditingController passwordController = TextEditingController(text: '');
  
  bool isLoading = false;
  bool isStan = false; // FALSE = Siswa, TRUE = Stan

  @override
  Widget build(BuildContext context) {
    
    void handleLogin() async {
      // Validasi input kosong
      if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: kPrimaryColor, content: const Text('Isi username & password dulu ya!')),
        );
        return;
      }

      setState(() { isLoading = true; });

      // Panggil Service Login dengan parameter isStan
      final result = await ApiService().login(
        usernameController.text,
        passwordController.text,
        isStan, // Kirim status role yang dipilih
      );

      setState(() { isLoading = false; });

      if (result['success']) {
        // Jika berhasil, arahkan ke Home
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(result['message'] ?? 'Login Gagal'),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: kLightGreyColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          children: [
            // 1. HEADER
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  image: DecorationImage(image: AssetImage('assets/images/logo.png')),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sign In',
              textAlign: TextAlign.center,
              style: blackTextStyle.copyWith(fontSize: 24, fontWeight: bold),
            ),
            const SizedBox(height: 30),

            // --- PILIHAN LOGIN SEBAGAI ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kPrimaryColor.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isStan ? 'Masuk sebagai STAN' : 'Masuk sebagai SISWA',
                    style: blackTextStyle.copyWith(fontWeight: semiBold),
                  ),
                  Switch(
                    value: isStan,
                    activeColor: kPrimaryColor,
                    onChanged: (value) {
                      setState(() {
                        isStan = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // -----------------------------

            // 2. INPUT USERNAME
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: usernameController,
                      decoration: const InputDecoration.collapsed(hintText: 'Username'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. INPUT PASSWORD
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration.collapsed(hintText: 'Password'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 4. TOMBOL SIGN IN
            isLoading 
              ? Center(child: CircularProgressIndicator(color: kPrimaryColor)) 
              : SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      'Sign In',
                      style: whiteTextStyle.copyWith(fontSize: 16, fontWeight: bold),
                    ),
                  ),
                ),
            
            const SizedBox(height: 20),
            
            // 5. Link ke Sign Up
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Belum punya akun? ", style: greyTextStyle.copyWith(fontSize: 14)),
                GestureDetector(
                  onTap: () { Navigator.pushNamed(context, '/sign-up'); },
                  child: Text(
                    'Daftar', 
                    style: primaryTextStyle.copyWith(fontSize: 14, fontWeight: bold)
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}