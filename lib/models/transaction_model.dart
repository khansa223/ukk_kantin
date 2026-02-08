class TransactionModel {
  final int id;
  final String date;
  final String status;
  final String invoice; 
  final int total; 
  final String customerName; 
  final List<DetailTransaction> details; 

  TransactionModel({
    required this.id,
    required this.date,
    required this.status,
    required this.invoice,
    required this.total,
    required this.customerName,
    required this.details,
  });
factory TransactionModel.fromJson(Map<String, dynamic> json) {
    // 1. Cek apakah ada detail transaksi. Jika null, beri list kosong []
    var list = json['detail'] ?? json['details'] ?? json['detail_transaksi'];
    List<DetailTransaction> detailList = [];
    if (list is List) {
      detailList = list.map((i) => DetailTransaction.fromJson(i)).toList();
    }

    // 2. Cek Total Harga (kadang string, kadang int, kadang null)
    int parsedTotal = 0;
    if (json['total_bayar'] != null) parsedTotal = int.tryParse(json['total_bayar'].toString()) ?? 0;
    else if (json['total_harga'] != null) parsedTotal = int.tryParse(json['total_harga'].toString()) ?? 0;
    else if (json['total'] != null) parsedTotal = int.tryParse(json['total'].toString()) ?? 0;

    return TransactionModel(
      // Pakai tryParse agar ID tidak error jika format string
      id: int.tryParse(json['id']?.toString() ?? json['id_transaksi']?.toString() ?? '0') ?? 0,
      
      date: json['tanggal']?.toString() ?? json['created_at']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'pending',
      invoice: json['invoice']?.toString() ?? '-',
      total: parsedTotal,
      customerName: json['nama_siswa']?.toString() ?? json['user']?['nama_siswa'] ?? 'User',
      
      details: detailList,
    );
  }
}

class DetailTransaction {
  final String menuName;
  final int qty;
  final int price;

  DetailTransaction({
    required this.menuName,
    required this.qty,
    required this.price,
  });

  factory DetailTransaction.fromJson(Map<String, dynamic> json) {
    return DetailTransaction(
      menuName: json['nama_makanan'] ?? json['menu']?['nama_makanan'] ?? 'Menu',
      qty: int.tryParse(json['qty']?.toString() ?? json['jumlah']?.toString() ?? '0') ?? 0,
      price: int.tryParse(json['harga']?.toString() ?? json['subtotal']?.toString() ?? '0') ?? 0,
    );
  }
}