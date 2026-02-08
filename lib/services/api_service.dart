import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'dart:io'; 
import 'dart:convert';

import 'package:ukk_kantin/models/transaction_model.dart'; // Wajib untuk jsonEncode


class ApiService {
  // Base URL Server Sekolah
  static const String baseUrl = 'https://ukk-p2.smktelkom-mlg.sch.id/api';
  
  // --- PENTING: MAKER ID ---
  // Ganti 'salma' dengan NISN atau nama kamu jika diminta spesifik oleh penguji.
  // Server mewajibkan header ini ada.
  static const String makerID = '1'; 

 // ===============================================================
  // 1. FUNGSI LOGIN (SUDAH DISESUAIKAN DENGAN RESPON 200 KAMU)
  // ===============================================================
  // Update fungsi Login untuk menangkap ID Stan/User
  Future<Map<String, dynamic>> login(String username, String password, bool isStan) async {
    final String endpoint = isStan ? '/login_stan' : '/login_siswa';
    final url = Uri.parse('$baseUrl$endpoint');
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json', 'makerID': makerID},
        body: jsonEncode({'username': username, 'password': password}),
      );

      print("LOGIN RESPONSE: ${response.body}"); // KITA INTIP ISI LOGINNYA

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? token = data['access_token'] ?? data['token']; 
        
        if (token != null) {
          // CARI DATA USER
          Map<String, dynamic> userData = {};
          if (data['user'] != null) {
            userData = data['user'];
          } else if (data['data'] != null) {
            userData = data['data']; // Kadang server taruh di 'data'
          }

          // CARI ID (LOGIKA DETEKTIF)
          int id = 0;
          // Cek 1: id_stan (biasanya untuk stan)
          if (userData.containsKey('id_stan')) {
            id = int.tryParse(userData['id_stan'].toString()) ?? 0;
          } 
          // Cek 2: id_siswa (biasanya untuk siswa)
          else if (userData.containsKey('id_siswa')) {
             id = int.tryParse(userData['id_siswa'].toString()) ?? 0;
          }
          // Cek 3: id (universal)
          else if (userData.containsKey('id')) {
             id = int.tryParse(userData['id'].toString()) ?? 0;
          }

          print("ID BERHASIL DITEMUKAN: $id"); // Pastikan ini BUKAN 0

          // Simpan Token & ID
          await _saveToken(
            token, 
            userData['role'] ?? (isStan ? 'stan' : 'siswa'), 
            userData['username'] ?? username,
            id 
          );
          return {'success': true, 'data': data};
        }
      }
      return {'success': false, 'message': 'Login Gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // Update fungsi _saveToken untuk simpan ID
 Future<void> _saveToken(String token, String role, String name, int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('role', role);
    await prefs.setString('username', name);
    await prefs.setInt('my_id', id); // PENTING: Simpan ID
  }
  
  // Fungsi baru untuk ambil ID
  Future<int> getMyId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('my_id') ?? 0;
  }

  // ===============================================================
  // 2. FUNGSI REGISTER (Daftar Baru)
  // ===============================================================
// Ganti fungsi register lama dengan ini di api_service.dart
Future<bool> register({
  required String nama,
  required String alamat,
  required String telp,
  required String username,
  required String password,
  File? foto,
  required bool isStan,
}) async {
  // Jika Stan, endpoint mungkin beda, tapi di sini kita fokus ke reg_siswa sesuai data baru
  final String endpoint = isStan ? '/register_stan' : '/register_siswa';
  final url = Uri.parse('$baseUrl$endpoint');

  try {
    var request = http.MultipartRequest('POST', url);
    request.headers['makerID'] = makerID;

    // Field untuk Siswa sesuai data terbaru kamu
    request.fields['nama_siswa'] = nama;
    request.fields['alamat'] = alamat;
    request.fields['telp'] = telp;
    request.fields['username'] = username;
    request.fields['password'] = password;

    if (foto != null) {
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }

    var response = await request.send();
    return response.statusCode == 200;
  } catch (e) {
    print("Error Register: $e");
    return false;
  }
}

  // ===============================================================
  // 3. AMBIL DATA MAKANAN (SISWA)
  // ===============================================================
 Future<List<ProductModel>> getFoods({String query = ''}) async {
    // KEMBALI KE /getmenufood TAPI PAKAI METODE GET DI BAWAH
    return _fetchMenu('/getmenufood', query: query);
  }
 Future<List<ProductModel>> getDrinks({String query = ''}) async {
    return _fetchMenu('/getmenudrink', query: query);
  }

  // Fungsi Helper biar tidak nulis ulang
  Future<List<ProductModel>> _fetchMenu(String endpoint, {String query = ''}) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl$endpoint');

    try {
      var request = http.MultipartRequest('POST', url);
      
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['makerID'] = makerID;
      
      // DISINI KUNCINYA: Kirim text yang diketik user ke server
      request.fields['search'] = query; 

      var response = await request.send();
      var responseData = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(responseData.body);
        
        List<dynamic> listData = [];
        if (data is Map && data.containsKey('data')) {
           listData = data['data'];
        } else if (data is List) {
           listData = data;
        }

        return listData.map((item) => ProductModel.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }
  
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
  // ===============================================================
  // 4. FITUR STAN: CRUD MENU
  // ===============================================================
  
  // A. Ambil Menu Khusus Stan Tersebut
  Future<List<ProductModel>> getStanMenu() async {
    final token = await getToken();
    // Sesuai API Stan: 2.1.(POST)showmenu
    final url = Uri.parse('$baseUrl/showmenu'); 

    try {
      final response = await http.post( // Perhatikan: Ini POST sesuai list kamu
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'makerID': makerID, 
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = data['data'] ?? [];
        return listData.map((item) => ProductModel.fromJson(item)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error Get Stan Menu: $e");
      return [];
    }
  }

// B. Tambah Menu dengan FOTO (Multipart Request)
// B. Tambah Menu Baru (FIXED VERSION)
  Future<bool> addMenu(String name, String price, String type, String description, File? imageFile) async {
    // 1. URL YANG BENAR (Tanpa garis bawah, sesuai kode yang berhasil tadi)
    final url = Uri.parse('$baseUrl/tambahmenu'); 

    // 2. Ambil Token (Wajib untuk admin)
    final token = await getToken();

    try {
      var request = http.MultipartRequest('POST', url);
      
      // 3. Header LENGKAP (Token + MakerID)
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['makerID'] = makerID;

      // 4. Data Teks (Sudah termasuk deskripsi)
      request.fields['nama_makanan'] = name;
      request.fields['harga'] = price;
      request.fields['jenis'] = type;
      request.fields['deskripsi'] = description; // <-- Field baru

      // 5. Data Gambar
      if (imageFile != null) {
        var pic = await http.MultipartFile.fromPath('foto', imageFile.path);
        request.files.add(pic);
      }

      print("Sedang mengirim ke: $url");
      
      var response = await request.send();
      var responseData = await http.Response.fromStream(response);

      print("Status Tambah Menu: ${response.statusCode}");
      print("Respon Server: ${responseData.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error Tambah Menu: $e");
      return false;
    }
  }
// D. Update Menu (Versi Aman dengan Token)
  Future<bool> updateMenu(int id, String name, String price, String type, String desc, File? imageFile) async {
    final token = await getToken(); // 1. Ambil Token
    final url = Uri.parse('$baseUrl/updatemenu/$id'); 

    try {
      var request = http.MultipartRequest('POST', url);
      
      // 2. Pasang Header Token
      request.headers['Authorization'] = 'Bearer $token'; 
      request.headers['makerID'] = makerID;

      request.fields['nama_makanan'] = name;
      request.fields['harga'] = price;
      request.fields['jenis'] = type;
      request.fields['deskripsi'] = desc;

      if (imageFile != null) {
        var pic = await http.MultipartFile.fromPath('foto', imageFile.path);
        request.files.add(pic);
      }

      var response = await request.send();
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // C. Hapus Menu
  Future<bool> deleteMenu(int id) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/hapus_menu/$id'); // Parameter ID di URL

    try {
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'makerID': makerID, 
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
  // ==========================================
  // FITUR SISWA (PESAN & CARI)
  // ==========================================

  // E. PESAN MAKANAN (Checkout)
  // Sesuai CURL: Method GET dengan Body JSON
  Future<bool> pesanMakanan(int idStan, List<Map<String, dynamic>> listPesanan) async {
    final url = Uri.parse('$baseUrl/pesan');
    final token = await getToken();

    try {
      // KARENA SERVER MINTA "GET" TAPI BAWA DATA JSON:
      // Kita tidak bisa pakai http.get(), harus pakai http.Request manual.
      final request = http.Request('GET', url);
      
      // Header
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['makerID'] = makerID;
      request.headers['Content-Type'] = 'application/json'; // Wajib karena kirim JSON

      // Susun Body sesuai format CURL kamu:
      // { "id_stan": 1, "pesan": [ {"id_menu": 3, "qty": 1} ] }
      final bodyData = jsonEncode({
        "id_stan": idStan,
        "pesan": listPesanan, 
      });

      request.body = bodyData;

      print("Mengirim Order (GET w/ Body): $bodyData");

      // Kirim Request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Status Pesan: ${response.statusCode}");
      print("Respon Pesan: ${response.body}");

      // Sukses jika 200
      return response.statusCode == 200;
    } catch (e) {
      print("Error Pesan: $e");
      return false;
    }
  }

  // F. CARI MAKANAN (Search)
  // Sesuai CURL: Method POST dengan Form Data
  Future<List<ProductModel>> searchMenu(String keyword) async {
    final url = Uri.parse('$baseUrl/getmenufood');
    final token = await getToken();

    try {
      // Ini pakai POST biasa karena form-data
      var request = http.MultipartRequest('POST', url);
      
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['makerID'] = makerID;

      // Field search sesuai CURL
      request.fields['search'] = keyword; 

      var response = await request.send();
      var responseData = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        // Parsing data hasil pencarian
        // Asumsi format JSON: { "data": [...] } atau langsung [...]
        // Sesuaikan dengan respon aslimu nanti.
        final List data = jsonDecode(responseData.body)['data'] ?? []; 
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error Search: $e");
      return [];
    }
  }
  Future<List<TransactionModel>> getTransactions({required bool isStan}) async {
    final token = await getToken();
    
    String urlString;
    
    if (isStan) {
      // PERUBAHAN 1: Stan pakai endpoint getorder berdasarkan status 'menunggu'
      // Dokumentasi 
      urlString = '$baseUrl/getorder/menunggu'; 
    } else {
      // PERUBAHAN 2: Siswa pakai endpoint showorderbymonth
      // Dokumentasi 
      DateTime now = DateTime.now();
      String monthStr = "${now.year}-${now.month.toString().padLeft(2, '0')}";
      urlString = '$baseUrl/showorderbymonthbysiswa/$monthStr';
    }

    final url = Uri.parse(urlString);

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'makerID': makerID,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = [];

        // Logic untuk handle format data yang berbeda-beda
        if (data is Map && data.containsKey('data')) {
           listData = data['data'];
        } else if (data is List) {
           listData = data;
        }

        return listData.map((item) => TransactionModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }


  // Update Status Pesanan (Hanya Stan)
  // Status: dimasak, diantar, selesai
Future<bool> updateStatusTransaksi(int id, String status) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/updatestatus/$id');

  try {
    final response = await http.put( // METHODNYA PUT, bukan POST
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
        'makerID': makerID,
      },
      body: 'status=$status', // Format URL encoded
    );
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}
  // ... kode lainnya ...

  // FITUR 5: DISKON SESUAI MOMEN
  // Dokumentasi 
  Future<List<ProductModel>> getDiscountMenus() async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/getmenudiskonsiswa'); // Endpoint khusus diskon

    try {
      // Endpoint ini methodnya POST walau ambil data (sesuai dokumentasi PDF)
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token', 
          'makerID': makerID
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> listData = [];
        
        if (data is Map && data.containsKey('data')) {
           listData = data['data'];
        } else if (data is List) {
           listData = data;
        }
        
        return listData.map((item) => ProductModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error Get Diskon: $e");
      return [];
    }
  }
  // A. Lihat Daftar Diskon Saya (VERSI DEBUG)
 // A. Lihat Daftar Diskon (REVISI: KIRIM ID STAN)
  // A. Lihat Daftar Diskon (VERSI MINIMALIS)
// PERBAIKAN fungsi getDiscounts() di api_service.dart
Future<List<dynamic>> getDiscounts() async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/showdiskon');

  try {
    // METHOD POST dengan form-data sesuai dokumentasi
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    request.fields['search'] = '';

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);

    print("=== RESPONSE GET DISKON ===");
    print("Status: ${response.statusCode}");
    print("Body: ${responseData.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(responseData.body);
      
      // DEBUG: Tampilkan tipe data
      print("Tipe data response: ${data.runtimeType}");
      
      // HANDLE BERBAGAI FORMAT RESPONSE
      if (data is Map<String, dynamic>) {
        // Format 1: { "data": [...] }
        if (data.containsKey('data') && data['data'] is List) {
          print("Format: Map dengan key 'data'");
          return data['data'];
        }
        // Format 2: { "diskon": [...] }
        else if (data.containsKey('diskon') && data['diskon'] is List) {
          print("Format: Map dengan key 'diskon'");
          return data['diskon'];
        }
        // Format 3: { ... } langsung isi data
        else {
          print("Format: Map langsung, konversi ke list");
          // Konversi Map ke List dengan 1 item
          return [data];
        }
      }
      // Format 4: Langsung List
      else if (data is List) {
        print("Format: Langsung List");
        return data;
      }
      // Format tidak dikenali
      else {
        print("Format tidak dikenali: ${data.runtimeType}");
        return [];
      }
    }
    
    print("Status code bukan 200: ${response.statusCode}");
    return [];
  } catch (e) {
    print("Error getDiscounts: $e");
    return [];
  }
}
  // B. Buat Event Diskon Baru (Wadah)
// B. Buat Event Diskon Baru (Wadah)
  // Tambahkan parameter int percentage
 // B. Buat Event Diskon Baru (REVISI FINAL: KIRIM ID STAN)
 // PERBAIKAN DI api_service.dart
Future<bool> createDiscount(String name, int percentage, String start, String end) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/tambahdiskon');

  try {
    print("--- MEMBUAT DISKON ---");
    
    // HANYA 4 FIELD SESUAI DOKUMENTASI
    final bodyMap = {
      'nama_diskon': name,
      'persentase_diskon': percentage,
      'tanggal_awal': start,
      'tanggal_akhir': end,
    };
    
    print("Body Kirim: $bodyMap");

    // METHOD: POST dengan form-data (bukan JSON)
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    
    request.fields['nama_diskon'] = name;
    request.fields['persentase_diskon'] = percentage.toString();
    request.fields['tanggal_awal'] = start;
    request.fields['tanggal_akhir'] = end;

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);

    print("Status Create: ${response.statusCode}");
    print("Respon Server: ${responseData.body}");

    return response.statusCode == 200;
  } catch (e) {
    print("Error Create Diskon: $e");
    return false;
  }
}
  // C. Masukkan Menu ke Diskon
 // PERBAIKAN: Sesuai dokumentasi, endpoint hanya butuh id_diskon dan id_menu
Future<bool> addMenuToDiscount(int idDiskon, int idMasakan) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/insert_menu_diskon');

  try {
    print("--- MENAMBAH MENU KE DISKON ---");
    print("ID Diskon: $idDiskon, ID Masakan: $idMasakan");

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    
    // HANYA DUA FIELD SESUAI DOKUMENTASI
    request.fields['id_diskon'] = idDiskon.toString();
    request.fields['id_menu'] = idMasakan.toString();

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);

    print("Status Insert Menu Diskon: ${response.statusCode}");
    print("Respon Server: ${responseData.body}");

    return response.statusCode == 200;
  } catch (e) {
    print("Error Insert Menu Diskon: $e");
    return false;
  }
}
  // ===============================================================
  // 4. FITUR SISWA (HISTORI & NOTA)
  // ===============================================================

  // Fitur 6: Histori Transaksi per Bulan
  // Format tanggal harus: YYYY-MM-DD (Contoh: 2025-01-01)
  Future<List<TransactionModel>> getHistoryByMonth(String date) async {
    final token = await getToken();
    // Endpoint sesuai dokumentasi: GET /showorderbymonthbysiswa/{tanggal}
    final url = Uri.parse('$baseUrl/showorderbymonthbysiswa/$date');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'makerID': makerID
        },
      );

      print("Histori Bulan $date: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => TransactionModel.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error History: $e");
      return [];
    }
  }
  // ===============================================================
  // 5. UPDATE STATUS PESANAN (KHUSUS STAN)
  // ===============================================================
  
  // Fungsi untuk mengubah status: menunggu -> dimasak -> diantar -> selesai
  Future<bool> updateStatusPesanan(int idTransaksi, String statusBaru) async {
    final token = await getToken();
    // Endpoint sesuai dokumen: PUT /updatestatus/{id}
    final url = Uri.parse('$baseUrl/updatestatus/$idTransaksi');

    try {
      print("Update Order ID: $idTransaksi ke Status: $statusBaru");

      final response = await http.post( // Kadang dokumen tulis PUT tapi server terima POST, kita coba POST dulu agar aman untuk PHP
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'makerID': makerID
        },
        body: jsonEncode({
          'status': statusBaru
        }),
      );

      print("Response Update: ${response.body}");

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error Update Status: $e");
      return false;
    }
  }
  // ================ FITUR CRUD SISWA (UNTUK ADMIN STAN) ================
// A. GET SISWA (Dengan pencarian)
Future<List<dynamic>> getStudents(String search) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/get_siswa');
  
  try {
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    request.fields['search'] = search;
    
    var response = await request.send();
    var responseData = await http.Response.fromStream(response);
    
    if (response.statusCode == 200) {
      final data = jsonDecode(responseData.body);
      return data['data'] ?? [];
    }
    return [];
  } catch (e) {
    return [];
  }
}

// B. TAMBAH SISWA (Admin Stan bisa tambah siswa)
Future<bool> addStudent(String nama, String alamat, String telp, String username, String password, File? foto) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/tambah_siswa');

  try {
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    
    request.fields['nama_siswa'] = nama;
    request.fields['alamat'] = alamat;
    request.fields['telp'] = telp;
    request.fields['username'] = username;
    request.fields['password'] = password;
    
    if (foto != null) {
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }
    
    var response = await request.send();
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

// C. HAPUS SISWA
Future<bool> deleteStudent(int id) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/hapus_siswa/$id');
  
  try {
    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'makerID': makerID,
      },
    );
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

// ================ FITUR PROFIL STAN ================
// A. GET PROFIL STAN
Future<Map<String, dynamic>?> getStanProfile() async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/get_stan');
  
  try {
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'makerID': makerID,
      },
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['data'];
    }
    return null;
  } catch (e) {
    return null;
  }
}

// B. UPDATE PROFIL STAN
Future<bool> updateStanProfile(String namaStan, String namaPemilik, String telp, String username, File? foto) async {
  final token = await getToken();
  final myId = await getMyId();
  final url = Uri.parse('$baseUrl/update_stan/$myId');
  
  try {
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    
    request.fields['nama_stan'] = namaStan;
    request.fields['nama_pemilik'] = namaPemilik;
    request.fields['telp'] = telp;
    request.fields['username'] = username;
    
    if (foto != null) {
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }
    
    var response = await request.send();
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

// ================ FITUR CETAK NOTA (API CALL) ================
Future<String?> cetakNota(int idTransaksi) async {
  final token = await getToken();
  final url = Uri.parse('$baseUrl/cetaknota/$idTransaksi');
  
  try {
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'makerID': makerID,
      },
    );
    
    if (response.statusCode == 200) {
      // Biasanya response berupa URL PDF atau HTML
      final data = jsonDecode(response.body);
      return data['url'] ?? data['pdf_url'];
    }
    return null;
  } catch (e) {
    return null;
  }
}

// ================ FITUR LAPORAN PEMASUKAN (STAN) ================
Future<Map<String, dynamic>?> getPemasukanByMonth(String tanggal) async {
  // Format: YYYY-MM-DD (contoh: 2025-01-01)
  final token = await getToken();
  final url = Uri.parse('$baseUrl/showpemasukanbybulan/$tanggal');
  
  try {
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'makerID': makerID,
      },
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  } catch (e) {
    return null;
  }
}

// ================ FITUR UPDATE PROFIL SISWA ================
Future<bool> updateProfileSiswa(String nama, String alamat, String telp, String username, File? foto) async {
  final token = await getToken();
  final myId = await getMyId();
  final url = Uri.parse('$baseUrl/update_siswa/$myId');
  
  try {
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['makerID'] = makerID;
    
    request.fields['nama_siswa'] = nama;
    request.fields['alamat'] = alamat;
    request.fields['telp'] = telp;
    request.fields['username'] = username;
    
    if (foto != null) {
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }
    
    var response = await request.send();
    return response.statusCode == 200;
  } catch (e) {
    return false;
  }
}

  // ===============================================================
  // 6. AMBIL LIST TRANSAKSI (GET ORDER)
  // ===============================================================
  
  // Digunakan oleh TransactionPage untuk mengambil data
 
  // Helper untuk Cetak Nota (Mendapatkan URL Webview jika perlu, atau kita generate lokal)
  // Karena di Flutter mobile mencetak PDF butuh library tambahan (pdf/printing),
  // kita akan gunakan pendekatan "Tampilan Halaman Nota" agar lebih aman saat ujian.
  
  
  // ... kode lainnya ...
}