class ProductModel {
  final int id;
  final int idStan; 
  final String name;
  final int price;        // Harga Asli
  final int? discountPrice; // Harga Diskon (Bisa null)
  final String description;
  final String? image;
  
  // Variable UI (Untuk Keranjang)
  int quantity; 

  ProductModel({
    required this.id,
    required this.idStan,
    required this.name,
    required this.price,
    this.discountPrice,
    required this.description,
    this.image,
    this.quantity = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // 1. LOGIKA HARGA ASLI
    // Kita parse di sini biar rapi
    int originalPrice = int.tryParse(json['harga']?.toString() ?? '0') ?? 0;
    
    // 2. LOGIKA HARGA DISKON
    int? finalPrice;
    // Cek key 'harga_diskon' (biasanya dari tabel diskon)
    if (json['harga_diskon'] != null) {
      finalPrice = int.tryParse(json['harga_diskon'].toString());
    } 
    // Cek key 'diskon' (kadang server kirim ini sebagai harga akhir)
    else if (json['diskon'] != null) {
      finalPrice = int.tryParse(json['diskon'].toString());
    }

    return ProductModel(
      // --- PARSING ID (Coba semua kemungkinan) ---
      id: int.tryParse(json['id_masakan']?.toString() ?? 
             json['id_menu']?.toString() ?? 
             json['id']?.toString() ?? 
             '0') ?? 0,
             
      // --- PARSING ID STAN (Penting buat Checkout) ---
      idStan: int.tryParse(json['id_stan']?.toString() ?? 
                 json['id_user']?.toString() ?? 
                 json['id_pemilik']?.toString() ?? 
                 '0') ?? 0,

      name: json['nama_makanan'] ?? json['name'] ?? 'Tanpa Nama',
      
      // --- HARGA ---
      price: originalPrice,      // Pakai variabel yang sudah dihitung diatas
      discountPrice: finalPrice, // Pakai variabel diskon
      
      description: json['deskripsi'] ?? json['type'] ?? 'Tersedia',
      image: json['foto'],
      
      quantity: 0, // Default 0 saat data diambil
    );
  }
}