import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';

class StanProfilePage extends StatefulWidget {
  const StanProfilePage({super.key});

  @override
  State<StanProfilePage> createState() => _StanProfilePageState();
}

class _StanProfilePageState extends State<StanProfilePage> {
  Map<String, dynamic>? profileData;
  bool isLoading = true;
  File? selectedImage;

  // Controllers
  final TextEditingController namaStanController = TextEditingController();
  final TextEditingController namaPemilikController = TextEditingController();
  final TextEditingController telpController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    setState(() => isLoading = true);
    final data = await ApiService().getStanProfile();
    setState(() {
      profileData = data;
      if (data != null) {
        namaStanController.text = data['nama_stan'] ?? '';
        namaPemilikController.text = data['nama_pemilik'] ?? '';
        telpController.text = data['telp'] ?? '';
        usernameController.text = data['username'] ?? '';
      }
      isLoading = false;
    });
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> updateProfile() async {
    bool success = await ApiService().updateStanProfile(
      namaStanController.text,
      namaPemilikController.text,
      telpController.text,
      usernameController.text,
      selectedImage,
    );
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
      fetchProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Stan')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Foto Profil
                  GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: selectedImage != null
                              ? FileImage(selectedImage!)
                              : profileData?['foto'] != null
                                  ? NetworkImage('https://ukk-p2.smktelkom-mlg.sch.id/${profileData!['foto']}')
                                  : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: kPrimaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Form Input
                  TextFormField(
                    controller: namaStanController,
                    decoration: const InputDecoration(labelText: 'Nama Stan'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: namaPemilikController,
                    decoration: const InputDecoration(labelText: 'Nama Pemilik'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: telpController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Telepon'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: usernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 30),
                  
                  // Tombol Simpan
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}