import 'package:flutter/material.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';

class CheckoutPage extends StatefulWidget {
  final List<ProductModel> cartItems;

  const CheckoutPage({super.key, required this.cartItems});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    // Kelompokkan Item berdasarkan Stan (Satu Transaksi per Stan biasanya lebih aman)
    // Tapi untuk simplifikasi UKK, kita anggap order langsung dikirim.
    
    // Hitung total
    int totalPrice = widget.cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

    void handleCheckout() async {
      setState(() { isLoading = true; });

      // Kita perlu mengirim request PER STAN karena API pesanMakanan butuh id_stan tunggal
      // Jadi kita kelompokkan item berdasarkan idStan
      Map<int, List<Map<String, dynamic>>> ordersByStan = {};

      for (var item in widget.cartItems) {
        if (!ordersByStan.containsKey(item.idStan)) {
          ordersByStan[item.idStan] = [];
        }
        ordersByStan[item.idStan]!.add({
          "id_menu": item.id,
          "qty": item.quantity,
          "harga": item.price // Kadang server butuh ini, kadang tidak
        });
      }
      // ...
      for (var item in widget.cartItems) {
        if (!ordersByStan.containsKey(item.idStan)) {
          ordersByStan[item.idStan] = [];
        }
        
        // DEBUGGING: Cek apakah ID sudah benar sebelum kirim
        print("Menambahkan item ke keranjang: ID=${item.id}, Nama=${item.name}");

        ordersByStan[item.idStan]!.add({
          "id_menu": item.id, // Pastikan ini item.id (bukan hardcode 0)
          "qty": item.quantity,
          "harga": item.price 
        });
      }
      // ...

      bool allSuccess = true;

      // Kirim API loop per Stan
      for (var stanId in ordersByStan.keys) {
        bool success = await ApiService().pesanMakanan(
          stanId, 
          ordersByStan[stanId]!
        );
        if (!success) allSuccess = false;
      }

      setState(() { isLoading = false; });

      if (allSuccess) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Berhasil!'),
            content: const Text('Pesanan berhasil dibuat.'),
            actions: [
              TextButton(
                onPressed: () {
                  // Reset Cart (Manual di Home) dan Balik ke Home
                  Navigator.pop(context); // Tutup dialog
                  Navigator.pop(context); // Balik ke Home
                },
                child: const Text('OK'),
              )
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(backgroundColor: kPrimaryColor, content: const Text('Gagal membuat pesanan sebagian/seluruhnya.')),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Konfirmasi Pesanan', style: blackTextStyle.copyWith(fontWeight: bold)),
        backgroundColor: kWhiteColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // List Item
          ...widget.cartItems.map((item) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kLightGreyColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: blackTextStyle.copyWith(fontWeight: semiBold)),
                    Text('Rp ${item.price} x ${item.quantity}', style: greyTextStyle),
                  ],
                ),
                Text('Rp ${item.price * item.quantity}', style: blackTextStyle.copyWith(fontWeight: bold)),
              ],
            ),
          )),
          
          const Divider(thickness: 1, height: 40),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Bayar', style: blackTextStyle.copyWith(fontSize: 16)),
              Text('Rp $totalPrice', style: primaryTextStyle.copyWith(fontSize: 20, fontWeight: bold)),
            ],
          ),

          const SizedBox(height: 30),

          // Button
          isLoading 
            ? const Center(child: CircularProgressIndicator())
            : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: handleCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Pesan Sekarang', style: whiteTextStyle.copyWith(fontSize: 16, fontWeight: bold)),
                ),
              ),
        ],
      ),
    );
  }
}