import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';

class ManageDiscountPage extends StatefulWidget {
  const ManageDiscountPage({super.key});

  @override
  State<ManageDiscountPage> createState() => _ManageDiscountPageState();
}

class _ManageDiscountPageState extends State<ManageDiscountPage> {
  List<dynamic> discounts = [];
  List<ProductModel> myMenus = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  void getData() async {
    setState(() { isLoading = true; });
    
    try {
      // Ambil Data Diskon
      final listDiskon = await ApiService().getDiscounts();
      print("Jumlah diskon: ${listDiskon.length}");
      
      // Ambil Data Menu Stan
      final listMenu = await ApiService().getStanMenu();

      if (mounted) {
        setState(() {
          discounts = listDiskon;
          myMenus = listMenu;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error getData: $e");
      setState(() { isLoading = false; });
    }
  }

  // === FUNGSI BUAT DISKON BARU ===
  void showCreateDiscountDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController percentController = TextEditingController();
    
    // Format tanggal dengan locale Indonesia
    String startDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String endDate = DateFormat('yyyy-MM-dd').format(
      DateTime.now().add(const Duration(days: 7))
    );

    showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text("Buat Diskon Baru"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController, 
                decoration: const InputDecoration(
                  labelText: "Nama Diskon",
                  hintText: "Contoh: Ramadhan Sale"
                )
              ),
              const SizedBox(height: 16),
              TextField(
                controller: percentController, 
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Persentase Diskon (%)",
                  hintText: "10"
                )
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Periode Diskon:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text("Mulai: $startDate"),
                      Text("Berakhir: $endDate"),
                      const SizedBox(height: 8),
                      const Text(
                        "*(Periode 7 hari dari hari ini)*",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Batal")
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty || percentController.text.isEmpty) {
                _showSnackBar("Nama dan persentase wajib diisi!");
                return;
              }

              int percent = int.tryParse(percentController.text) ?? 0;
              if (percent <= 0 || percent > 100) {
                _showSnackBar("Persentase harus antara 1-100%");
                return;
              }

              // Tampilkan loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );

              bool success = await ApiService().createDiscount(
                nameController.text, 
                percent,
                startDate, 
                endDate,
              );

              Navigator.pop(context); // Tutup loading dialog

              if (success && mounted) {
                Navigator.pop(context); // Tutup dialog buat diskon
                getData();
                _showSnackBar("Diskon berhasil dibuat!", isSuccess: true);
              } else {
                _showSnackBar("Gagal membuat diskon");
              }
            }, 
            child: const Text("Simpan")
          )
        ],
      )
    );
  }

  // === FUNGSI TAMBAH MENU KE DISKON ===
  void showAddMenuToDiscountDialog(int idDiskon, String namaDiskon) {
    ProductModel? selectedMenu;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text("Tambah Menu ke '$namaDiskon'"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Pilih menu yang akan didiskon:"),
                const SizedBox(height: 16),
                DropdownButtonFormField<ProductModel>(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Pilih Menu",
                  ),
                  value: selectedMenu,
                  items: myMenus.map((menu) {
                    return DropdownMenuItem(
                      value: menu,
                      child: Text("${menu.name} - Rp ${menu.price}"),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setStateDialog(() {
                      selectedMenu = val;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context), 
                child: const Text("Batal")
              ),
              ElevatedButton(
                onPressed: () async {
                  if (selectedMenu == null) {
                    _showSnackBar("Pilih menu dulu!");
                    return;
                  }

                  // Tampilkan loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );

                  // Panggil API tanpa harga diskon (sesuai dokumentasi)
                  bool success = await ApiService().addMenuToDiscount(
                    idDiskon, 
                    selectedMenu!.id
                  );

                  Navigator.pop(context); // Tutup loading

                  if (success && mounted) {
                    Navigator.pop(context); // Tutup dialog
                    _showSnackBar(
                      "${selectedMenu!.name} ditambahkan ke diskon!",
                      isSuccess: true
                    );
                  } else {
                    _showSnackBar("Gagal menambahkan menu");
                  }
                },
                child: const Text("Tambahkan")
              )
            ],
          );
        }
      )
    );
  }

  // Helper untuk menampilkan snackbar
  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  // Helper untuk format tanggal dengan fallback
  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '-';
    try {
      return date;
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Diskon"),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: getData,
          ),
        ],
      ),
      backgroundColor: kLightGreyColor,
      floatingActionButton: FloatingActionButton(
        onPressed: showCreateDiscountDialog,
        backgroundColor: kPrimaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () async => getData(),
            child: discounts.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.discount, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 20),
                      const Text(
                        "Belum ada diskon aktif",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Tekan tombol + untuk membuat diskon baru",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: discounts.length,
                  itemBuilder: (context, index) {
                    final item = discounts[index];
                    
                    // Gunakan helper function untuk handle null
                    String namaDiskon = item['nama_diskon'] ?? 'Diskon ${index + 1}';
                    String startDate = _formatDate(item['tanggal_awal'] ?? item['awal']);
                    String endDate = _formatDate(item['tanggal_akhir'] ?? item['akhir']);
                    String persentase = item['persentase_diskon']?.toString() ?? '0';
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    namaDiskon,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: kPrimaryColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange[50],
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.orange),
                                  ),
                                  child: Text(
                                    "$persentase%",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Periode: $startDate s/d $endDate",
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                            if (item['keterangan'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  "Keterangan: ${item['keterangan']}",
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "ID: ${item['id_diskon'] ?? item['id'] ?? '-'}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    int id = int.tryParse(
                                      (item['id_diskon'] ?? item['id'] ?? '0').toString()
                                    ) ?? 0;
                                    if (id > 0) {
                                      showAddMenuToDiscountDialog(id, namaDiskon);
                                    } else {
                                      _showSnackBar("ID diskon tidak valid");
                                    }
                                  },
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text("Tambah Menu"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kPrimaryColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
    );
  }
}