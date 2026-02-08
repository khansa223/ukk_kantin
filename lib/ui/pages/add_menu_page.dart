import 'dart:io'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ukk_kantin/services/api_service.dart'; 

class AddMenuPage extends StatefulWidget {
  const AddMenuPage({super.key});

  @override
  State<AddMenuPage> createState() => _AddMenuPageState();
}

class _AddMenuPageState extends State<AddMenuPage> {
  // 1. Controller Input
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  
  // INI PENTING: Controller untuk Deskripsi
  final TextEditingController descController = TextEditingController(); 

  // 2. Variabel Lain
  String selectedType = 'makanan'; 
  File? selectedImage; 
  bool isLoading = false; 

  // Fungsi Ambil Gambar
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? returnedImage = await picker.pickImage(source: ImageSource.gallery);
    if (returnedImage == null) return;
    setState(() {
      selectedImage = File(returnedImage.path);
    });
  }

  // Fungsi Simpan (Tombol ditekan)
  void handleSave() async {
    // Validasi Dasar
    if (nameController.text.isEmpty || priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama dan Harga wajib diisi!")),
      );
      return;
    }

    // Validasi Gambar (Opsional, tapi sebaiknya ada)
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wajib pilih gambar menu!")),
      );
      return;
    }

    setState(() { isLoading = true; });

    // Panggil API
    bool success = await ApiService().addMenu(
      nameController.text,
      priceController.text,
      selectedType,          
      descController.text,   // <-- Kirim Deskripsi di sini
      selectedImage,         
    );

    setState(() { isLoading = false; });

    if (success) {
      if (!mounted) return;
      Navigator.pop(context, true); // Balik dan refresh
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.green, content: Text("Menu Berhasil Ditambah!")),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(backgroundColor: Colors.red, content: Text("Gagal. Cek koneksi/server.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Menu Baru")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A. GAMBAR
            GestureDetector(
              onTap: pickImage,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                  image: selectedImage != null 
                    ? DecorationImage(image: FileImage(selectedImage!), fit: BoxFit.cover)
                    : null,
                ),
                child: selectedImage == null 
                  ? const Icon(Icons.camera_alt, size: 50, color: Colors.grey)
                  : null,
              ),
            ),
            const SizedBox(height: 20),

            // B. NAMA MAKANAN
            const Text("Nama Menu", style: TextStyle(fontWeight: FontWeight.bold)),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: "Contoh: Nasi Goreng",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // C. HARGA
            const Text("Harga", style: TextStyle(fontWeight: FontWeight.bold)),
            TextFormField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Contoh: 15000",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // D. JENIS (Dropdown)
            const Text("Jenis", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: const [
                DropdownMenuItem(value: 'makanan', child: Text("Makanan")),
                DropdownMenuItem(value: 'minuman', child: Text("Minuman")),
              ],
              onChanged: (value) {
                setState(() { selectedType = value!; });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // --- INI BAGIAN YANG TADI HILANG ---
            // E. DESKRIPSI
            const Text("Deskripsi", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: descController,
              maxLines: 3, 
              decoration: InputDecoration(
                hintText: "Jelaskan detail menu...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            // ------------------------------------

            const SizedBox(height: 40),

            // F. TOMBOL SIMPAN
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, // Sesuaikan warna
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Simpan Menu", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}