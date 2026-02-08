import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';


class EditMenuPage extends StatefulWidget {
  final ProductModel product; // Terima data menu yang mau diedit
  const EditMenuPage({super.key, required this.product});

  @override
  State<EditMenuPage> createState() => _EditMenuPageState();
}

class _EditMenuPageState extends State<EditMenuPage> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController descController;
  String selectedType = 'makanan';
  File? selectedImage;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Isi form dengan data lama
    nameController = TextEditingController(text: widget.product.name);
    priceController = TextEditingController(text: widget.product.price.toString());
    descController = TextEditingController(text: widget.product.description);
    // Cek jenis untuk dropdown (kalau API tidak kirim jenis, default makanan)
    // Disini kita asumsi default dulu, atau kamu bisa sesuaikan logika jika ada data jenis di model
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? returnedImage = await picker.pickImage(source: ImageSource.gallery);
    if (returnedImage == null) return;
    setState(() {
      selectedImage = File(returnedImage.path);
    });
  }

  void handleUpdate() async {
    setState(() { isLoading = true; });

    bool success = await ApiService().updateMenu(
      widget.product.id,
      nameController.text,
      priceController.text,
      selectedType,
      descController.text,
      selectedImage, // Bisa null kalau tidak ganti foto
    );

    setState(() { isLoading = false; });

    if (success) {
      if (mounted) Navigator.pop(context, true); // Kembali & refresh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal update menu!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Menu")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar
            GestureDetector(
              onTap: pickImage,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  image: selectedImage != null
                      ? DecorationImage(image: FileImage(selectedImage!), fit: BoxFit.cover)
                      : DecorationImage(
                          // Tampilkan gambar lama dari URL jika belum pilih gambar baru
                          image: NetworkImage('https://ukk-p2.smktelkom-mlg.sch.id/${widget.product.image}'),
                          fit: BoxFit.cover,
                          onError: (_,__) {}, // Fallback handled by color
                        ),
                ),
                child: selectedImage == null
                    ? const Center(child: Icon(Icons.camera_alt, color: Colors.grey))
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: Text("Ketuk gambar untuk mengganti foto", style: TextStyle(color: Colors.grey))),
            
            const SizedBox(height: 20),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Menu', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              value: selectedType,
              items: const [
                DropdownMenuItem(value: 'makanan', child: Text("Makanan")),
                DropdownMenuItem(value: 'minuman', child: Text("Minuman")),
              ],
              onChanged: (val) => setState(() => selectedType = val!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : handleUpdate,
                style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
                child: isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Update Menu", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}