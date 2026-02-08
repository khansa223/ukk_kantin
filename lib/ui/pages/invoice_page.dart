import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ukk_kantin/models/transaction_model.dart';
import 'package:ukk_kantin/shared/theme.dart';

class InvoicePage extends StatelessWidget {
  final TransactionModel transaction;

  const InvoicePage({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    // Format mata uang
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Bukti Transaksi"),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Simulasi Tombol Print
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Fitur cetak ke printer terhubung...")),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 60),
                  const SizedBox(height: 10),
                  Text("Transaksi Berhasil", style: blackTextStyle.copyWith(fontSize: 18, fontWeight: bold)),
                  Text(transaction.invoice, style: greyTextStyle.copyWith(fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Divider(thickness: 2),
            
            // Detail Informasi
            _rowDetail("Tanggal", transaction.date),
            _rowDetail("Pemesan", transaction.customerName),
            _rowDetail("Status", transaction.status.toUpperCase()),

            const Divider(thickness: 2),
            const SizedBox(height: 10),
            Text("Detail Pesanan", style: blackTextStyle.copyWith(fontWeight: semiBold)),
            const SizedBox(height: 10),

            // List Item
            ...transaction.details.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("${item.qty}x ${item.menuName}", style: blackTextStyle),
                  Text(currencyFormat.format(item.price * item.qty), style: blackTextStyle),
                ],
              ),
            )),

            const SizedBox(height: 20),
            const Divider(thickness: 2),
            
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("TOTAL BAYAR", style: blackTextStyle.copyWith(fontSize: 16, fontWeight: bold)),
                Text(currencyFormat.format(transaction.total), style: primaryTextStyle.copyWith(fontSize: 18, fontWeight: bold)),
              ],
            ),
            
            const SizedBox(height: 40),
            Center(
              child: Text("Terima kasih telah berbelanja di Kantin Sekolah!", style: greyTextStyle.copyWith(fontSize: 12)),
            )
          ],
        ),
      ),
    );
  }

  Widget _rowDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: greyTextStyle),
          Text(value, style: blackTextStyle.copyWith(fontWeight: medium)),
        ],
      ),
    );
  }
}