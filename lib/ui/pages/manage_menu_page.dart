import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'package:ukk_kantin/ui/pages/add_menu_page.dart'; // Kita buat habis ini
import 'package:ukk_kantin/ui/pages/edit_menu_page.dart';

class ManageMenuPage extends StatefulWidget {
  const ManageMenuPage({super.key});

  @override
  State<ManageMenuPage> createState() => _ManageMenuPageState();
}

class _ManageMenuPageState extends State<ManageMenuPage> {
  
  // Fungsi Refresh Data
  Future<void> _refreshData() async {
    setState(() {});
  }

  // Fungsi Hapus
  void _handleDelete(int id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Menu?"),
        content: const Text("Menu ini akan hilang permanen."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm) {
      bool success = await ApiService().deleteMenu(id);
      if (success) {
        _refreshData();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil dihapus")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal menghapus")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightGreyColor,
      appBar: AppBar(
        title: Text('Kelola Menu', style: blackTextStyle.copyWith(fontWeight: bold)),
        backgroundColor: kWhiteColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      // TOMBOL TAMBAH (+)
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          // Pindah ke halaman Tambah, kalau balik refresh data
          await Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => const AddMenuPage())
          );
          _refreshData();
        },
      ),
      body: FutureBuilder<List<ProductModel>>(
        future: ApiService().getStanMenu(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: kPrimaryColor));
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada menu. Tambah yuk!"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
// Gambar Kecil (Thumbnail)
                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                           image: item.image != null && item.image!.isNotEmpty
                              // Ganti path sesuai server sekolah (bisa jadi butuh /storage/ di depannya)
                              ? NetworkImage('https://ukk-p2.smktelkom-mlg.sch.id/${item.image}') 
                              : const AssetImage('assets/images/logo.png') as ImageProvider,
                           fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Teks
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: blackTextStyle.copyWith(fontSize: 16, fontWeight: medium)),
                          Text("Rp ${item.price}", style: primaryTextStyle),
                        ],
                      ),
                    ),
                    // Tombol Hapus
                    IconButton(
                      onPressed: () => _handleDelete(item.id),
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),// ... kode sebelumnya (Row children)
                    
                    // Tombol Edit (Baru)
                    IconButton(
                      onPressed: () async {
                        // Pindah ke halaman Edit bawa data item
                        // Gunakan result 'true' jika berhasil update untuk refresh halaman
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditMenuPage(product: item),
                          ),
                        );
                        
                        // Jika kembali membawa kabar sukses, refresh data
                        if (result == true) {
                          _refreshData();
                        }
                      },
                      icon: const Icon(Icons.edit, color: Colors.blue),
                    ),

                    // Tombol Hapus (Yang sudah ada)
                   
                    
                  ],
                  
                ),
              );
            },
          );
        },
      ),
    );
  }
}