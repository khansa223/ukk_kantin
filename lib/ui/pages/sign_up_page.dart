import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'dart:io';


class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  // Controller input
  final TextEditingController nameController = TextEditingController(text: '');
  final TextEditingController usernameController = TextEditingController(text: '');
  final TextEditingController passwordController = TextEditingController(text: '');
  // Tambahkan controller baru di _SignUpPageState
final TextEditingController alamatController = TextEditingController();
final TextEditingController telpController = TextEditingController();
File? selectedImage; // Untuk menampung foto profil siswa
  
  
  bool isLoading = false;
  bool isStan = false; // Pilihan Role

  @override
  Widget build(BuildContext context) {
    
    void handleRegister() async {
      // Validasi input
      if (nameController.text.isEmpty || 
          usernameController.text.isEmpty || 
          passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: kPrimaryColor, content: const Text('Isi semua data dulu!')),
        );
        return;
      }

      setState(() { isLoading = true; });

      // Panggil API Register
      bool success = await ApiService().register(
  nama: nameController.text,
  alamat: alamatController.text,
  telp: telpController.text,
  username: usernameController.text,
  password: passwordController.text,
  foto: selectedImage,
  isStan: isStan,
);


      setState(() { isLoading = false; });

      if (success) {
        // Jika sukses, kembali ke Login dan kasih notif
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Register Berhasil! Silakan Login.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: kPrimaryColor,
            content: const Text('Register Gagal. Cek Terminal untuk errornya.'),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: kLightGreyColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          children: [
            // Judul
            Text(
              'Sign Up',
              style: blackTextStyle.copyWith(fontSize: 24, fontWeight: bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Daftar akun baru',
              style: greyTextStyle.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 30),

            // --- PILIHAN ROLE ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kPrimaryColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isStan ? 'Daftar STAN KANTIN' : 'Daftar SISWA',
                    style: blackTextStyle.copyWith(fontWeight: semiBold),
                  ),
                  Switch(
                    value: isStan,
                    activeColor: kPrimaryColor,
                    onChanged: (value) {
                      setState(() { isStan = value; });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 1. INPUT NAMA
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kWhiteColor, borderRadius: BorderRadius.circular(14)),
              child: TextFormField(
                controller: nameController,
                decoration: const InputDecoration.collapsed(hintText: 'Nama Lengkap'),
              ),
            ),
            const SizedBox(height: 20),

            // 2. INPUT USERNAME
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kWhiteColor, borderRadius: BorderRadius.circular(14)),
              child: TextFormField(
                controller: usernameController,
                decoration: const InputDecoration.collapsed(hintText: 'Username'),
              ),
            ),
            const SizedBox(height: 20),

            // 3. INPUT PASSWORD
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kWhiteColor, borderRadius: BorderRadius.circular(14)),
              child: TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration.collapsed(hintText: 'Password'),
              ),
            ),
            const SizedBox(height: 30),

            // 4. TOMBOL DAFTAR
            isLoading 
              ? Center(child: CircularProgressIndicator(color: kPrimaryColor)) 
              : SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      'Sign Up',
                      style: whiteTextStyle.copyWith(fontSize: 16, fontWeight: bold),
                    ),
                  ),
                ),
            
            const SizedBox(height: 20),

            // Kembali ke Login
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Center(
                child: Text('Sudah punya akun? Login', style: greyTextStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}