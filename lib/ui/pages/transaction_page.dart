import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_kantin/models/transaction_model.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/ui/pages/invoice_page.dart'; // Import halaman nota

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  List<TransactionModel> transactions = [];
  bool isLoading = true;
  String userRole = 'siswa';
  
  // Variabel Filter Tanggal (Fitur 6)
  DateTime selectedDate = DateTime.now(); 

  @override
  void initState() {
    super.initState();
    getData();
  }

  // Fungsi ambil data awal
  void getData() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role') ?? 'siswa';
    
    setState(() { userRole = role; });
    
    // Default: Ambil data bulan ini jika siswa, atau semua jika stan
    if (role == 'siswa') {
        fetchHistoryByMonth(selectedDate);
    } else {
        fetchTransactionsStan();
    }
  }

  // --- LOGIKA UTAMA: FETCH DATA ---

  // 1. Fetch untuk Admin Stan (Semua order / berdasarkan status)
  void fetchTransactionsStan() async {
    setState(() { isLoading = true; });
    List<TransactionModel> result = await ApiService().getTransactions(isStan: true);
    if (mounted) {
      setState(() {
        transactions = result.reversed.toList();
        isLoading = false;
      });
    }
  }

  // 2. Fetch untuk Siswa (Berdasarkan Bulan - Fitur 6)
  void fetchHistoryByMonth(DateTime date) async {
    setState(() { isLoading = true; });
    
    // Format tanggal ke String "YYYY-MM-DD" (misal: 2025-01-01)
    // Kita ambil tanggal 1 di bulan yang dipilih
    String formattedDate = DateFormat('yyyy-MM-01').format(date);
    
    List<TransactionModel> result = await ApiService().getHistoryByMonth(formattedDate);
    
    if (mounted) {
      setState(() {
        transactions = result.reversed.toList(); // Biar yang terbaru di atas
        isLoading = false;
      });
    }
  }

  // --- LOGIKA UPDATE STATUS (ADMIN STAN) ---
  void handleUpdateStatus(int id, String status) async {
    bool success = await ApiService().updateStatusPesanan(id, status);
    if (success) {
      fetchTransactionsStan(); // Refresh data
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Status berhasil diupdate!")));
    }
  }

  // --- LOGIKA PILIH BULAN (SISWA) ---
  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: "Pilih Bulan Transaksi",
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      fetchHistoryByMonth(picked); // Ambil data ulang sesuai bulan
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          userRole == 'siswa' ? 'Riwayat Pesanan' : 'Pesanan Masuk',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: kPrimaryColor,
        automaticallyImplyLeading: false, // Hilangkan tombol back default
        actions: [
          // Filter Bulan (Hanya Siswa) - Fitur 6
          if (userRole == 'siswa')
            IconButton(
              icon: const Icon(Icons.calendar_month, color: Colors.white),
              onPressed: () => _selectMonth(context),
            ),
        ],
      ),
      body: Column(
        children: [
          // Info Bulan Terpilih (Siswa)
          if (userRole == 'siswa')
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.grey[200],
              child: Text(
                "Menampilkan histori: ${DateFormat('MMMM yyyy', 'id_ID').format(selectedDate)}",
                textAlign: TextAlign.center,
                style: greyTextStyle.copyWith(fontWeight: semiBold),
              ),
            ),

          // List Transaksi
          Expanded(
            child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : transactions.isEmpty
                  ? Center(child: Text("Belum ada transaksi di bulan ini", style: greyTextStyle))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        return _buildTransactionCard(transactions[index]);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel item) {
    // Tentukan warna status (Fitur 5 Visual)
    Color statusColor = Colors.grey;
    if (item.status == 'dimasak') statusColor = Colors.orange;
    if (item.status == 'diantar') statusColor = Colors.blue;
    if (item.status == 'selesai') statusColor = Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Invoice & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.invoice, style: blackTextStyle.copyWith(fontWeight: bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Info Nama (Penting buat Stan) / Tanggal
            Text(item.date, style: greyTextStyle.copyWith(fontSize: 12)),
            if (userRole != 'siswa') 
              Text("Pemesan: ${item.customerName}", style: blackTextStyle.copyWith(fontWeight: semiBold)),

            const Divider(height: 20),

            // Detail Item (Hanya ambil 2 item pertama biar ga kepanjangan)
            ...item.details.take(2).map((detail) => Text(
              "- ${detail.qty}x ${detail.menuName}",
              style: blackTextStyle.copyWith(fontSize: 14),
            )),
            if (item.details.length > 2)
              Text("+ ${item.details.length - 2} menu lainnya...", style: greyTextStyle.copyWith(fontSize: 12)),

            const SizedBox(height: 12),
            
            // Footer: Total & Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total: Rp ${item.total}", style: primaryTextStyle.copyWith(fontWeight: bold)),
                
                // ACTION BUTTONS
                Row(
                  children: [
                    // TOMBOL CETAK NOTA (Fitur 7) - Hanya Siswa & Status Selesai/Diantar
                    if (userRole == 'siswa' && (item.status == 'selesai' || item.status == 'diantar'))
                      SizedBox(
                        height: 32,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => InvoicePage(transaction: item)),
                            );
                          },
                          icon: const Icon(Icons.print, size: 14, color: Colors.white),
                          label: const Text("Nota", style: TextStyle(fontSize: 12, color: Colors.white)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                        ),
                      ),
                    
                    const SizedBox(width: 8),

                    // LOGIKA ADMIN STAN (Update Status)
                    if (userRole != 'siswa') ...[
                      if (item.status == 'menunggu' || item.status == 'belum dikonfirm')
                         _actionButtonStan(item.id, 'dimasak', Colors.orange, 'Masak'),
                      
                      if (item.status == 'dimasak')
                         _actionButtonStan(item.id, 'diantar', Colors.blue, 'Antar'),
                      
                      if (item.status == 'diantar')
                         _actionButtonStan(item.id, 'selesai', Colors.green, 'Selesai'),
                    ]
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  // Tombol kecil untuk Admin Stan
  Widget _actionButtonStan(int id, String status, Color color, String label) {
    return SizedBox(
      height: 32,
      child: ElevatedButton(
        onPressed: () => handleUpdateStatus(id, status),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.white)),
      ),
    );
  }
}