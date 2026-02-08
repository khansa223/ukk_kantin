import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_kantin/models/product_model.dart';
import 'package:ukk_kantin/services/api_service.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/ui/pages/add_menu_page.dart';
import 'package:ukk_kantin/ui/pages/edit_menu_page.dart';
import 'package:ukk_kantin/ui/pages/checkout_page.dart';
import 'package:ukk_kantin/ui/pages/manage_discount_page.dart';
import 'package:ukk_kantin/ui/pages/transaction_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ================= VARIABLES =================
  List<ProductModel> products = [];
  List<ProductModel> promoProducts = []; 
  bool isLoading = true;
  String userRole = 'siswa';
  String userName = '';
  
  TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  // ================= INIT STATE =================
  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ================= LOGIC METHODS =================
  void getData() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role') ?? 'siswa';
    final name = prefs.getString('username') ?? 'User';

    if (mounted) {
      setState(() {
        userRole = role;
        userName = name;
      });
    }

    fetchProducts();
    fetchPromoProducts(); // Panggil promo juga saat awal load
  }

  void fetchPromoProducts() async {
    if (userRole == 'siswa') {
      try {
        var listPromo = await ApiService().getDiscountMenus();
        if (mounted) {
          setState(() {
            promoProducts = listPromo;
          });
        }
      } catch (e) {
        print("Error fetching promo: $e");
      }
    }
  }

  void fetchProducts({String query = ''}) async {
    setState(() { isLoading = true; });
    
    List<ProductModel> result = [];

    try {
      if (userRole == 'admin_stan' || userRole == 'stan') {
         result = await ApiService().getStanMenu();
         if(query.isNotEmpty) {
           result = result.where((item) => item.name.toLowerCase().contains(query.toLowerCase())).toList();
         }
      } else {
         final foods = await ApiService().getFoods(query: query);
         final drinks = await ApiService().getDrinks(query: query);
         result = [...foods, ...drinks];
      }
    } catch (e) {
      print("Error fetch products: $e");
    }

    if (mounted) {
      setState(() {
        products = result;
        isLoading = false;
      });
    }
  }

  void onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      fetchProducts(query: value);
    });
  }

  void handleLogout() async {
    await ApiService().logout();
    Navigator.pushNamedAndRemoveUntil(context, '/sign-in', (route) => false);
  }

  int get totalItems => products.fold(0, (sum, item) => sum + item.quantity);
  int get totalPrice => products.fold(0, (sum, item) => sum + (item.price * item.quantity));

  // ================= BUILD METHOD (UI UTAMA) =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightGreyColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER & SEARCH BAR
            Container(
              color: kWhiteColor,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Row Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Halo, $userName', style: blackTextStyle.copyWith(fontSize: 16)),
                          Text(
                            userRole == 'siswa' ? 'Mau makan apa?' : 'Kelola Menu Anda',
                            style: blackTextStyle.copyWith(fontSize: 20, fontWeight: bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context, 
                                MaterialPageRoute(builder: (context) => const TransactionPage())
                              );
                            },
                            icon: const Icon(Icons.history, color: Colors.blue),
                          ),
                          IconButton(
                            onPressed: handleLogout,
                            icon: const Icon(Icons.logout, color: Colors.red),
                          ),
                          // Icon Diskon (Hanya Stan)
                          if (userRole == 'stan' || userRole == 'admin_stan')
                            IconButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageDiscountPage()));
                              },
                              icon: const Icon(Icons.percent, color: Colors.orange),
                            ),
                        ],
                      )
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // SEARCH BAR
                  TextFormField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Cari menu...',
                      hintStyle: greyTextStyle,
                      prefixIcon: Icon(Icons.search, color: kGreyColor),
                      filled: true,
                      fillColor: kLightGreyColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),

            // LIST MENU
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off, size: 60, color: Colors.grey),
                              const SizedBox(height: 10),
                              Text('Menu tidak ditemukan', style: greyTextStyle),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            // SECTION PROMO (SISWA ONLY)
                            if (userRole == 'siswa' && promoProducts.isNotEmpty) ...[
                              Text(
                                "Promo Spesial 🔥",
                                style: blackTextStyle.copyWith(
                                  fontSize: 18,
                                  fontWeight: semiBold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: promoProducts.map((product) {
                                    return _buildPromoItem(product);
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // SECTION MENU REGULER
                            ...products.map((item) {
                              return _buildMenuItem(item);
                            }).toList(),
                          ],
                        ),
            ),

            // FLOATING CART (Siswa Only)
            if (userRole == 'siswa' && totalItems > 0)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$totalItems Item Dipilih', style: greyTextStyle),
                        Text('Rp $totalPrice', style: blackTextStyle.copyWith(fontSize: 18, fontWeight: bold)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final cart = products.where((p) => p.quantity > 0).toList();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutPage(cartItems: cart),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
                      child: Text('Checkout', style: whiteTextStyle.copyWith(fontWeight: bold)),
                    )
                  ],
                ),
              )
          ],
        ),
      ),
      floatingActionButton: (userRole == 'admin_stan' || userRole == 'stan')
          ? FloatingActionButton(
              backgroundColor: kPrimaryColor,
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => const AddMenuPage())
                ).then((_) => fetchProducts());
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  } 
  // ^^^ TUTUP KURUNG BUILD METHOD DI SINI ^^^

  // ================= WIDGET BUILDERS (DI LUAR BUILD, DI DALAM CLASS) =================

  Widget _buildMenuItem(ProductModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // FOTO
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: kLightGreyColor,
              image: item.image != null
                  ? DecorationImage(
                      image: NetworkImage('https://ukk-p2.smktelkom-mlg.sch.id/${item.image}'), 
                      fit: BoxFit.cover,
                      onError: (_, __) => const Icon(Icons.fastfood),
                    )
                  : null,
            ),
            child: item.image == null ? const Icon(Icons.fastfood, color: Colors.grey) : null,
          ),
          const SizedBox(width: 12),
          
          // INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: blackTextStyle.copyWith(fontSize: 16, fontWeight: semiBold)),
                Text(item.description, style: greyTextStyle.copyWith(fontSize: 12), maxLines: 2),
                const SizedBox(height: 4),
                Text('Rp ${item.price}', style: primaryTextStyle.copyWith(fontWeight: bold)),
              ],
            ),
          ),

          // ACTION BUTTONS
          if (userRole == 'siswa') ...[
            Row(
              children: [
                if (item.quantity > 0)
                  InkWell(
                    onTap: () { setState(() { item.quantity--; }); },
                    child: Icon(Icons.remove_circle_outline, color: kGreyColor),
                  ),
                if (item.quantity > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('${item.quantity}', style: blackTextStyle.copyWith(fontWeight: bold)),
                  ),
                InkWell(
                  onTap: () { setState(() { item.quantity++; }); },
                  child: Icon(Icons.add_circle, color: kPrimaryColor),
                ),
              ],
            )
          ] else ...[
             // EDIT/DELETE STAN
             Column(
               children: [
                 InkWell(
                   onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => EditMenuPage(product: item)))
                          .then((_) => fetchProducts());
                   },
                   child: Icon(Icons.edit, color: kBlueColor, size: 20),
                 ),
                 const SizedBox(height: 10),
                 InkWell(
                   onTap: () async {
                      bool confirm = await showDialog(context: context, builder: (_) => AlertDialog(
                        title: const Text('Hapus?'),
                        actions: [
                          if (userRole == 'stan' || userRole == 'admin_stan')
    IconButton(
      onPressed: () {
        Navigator.pushNamed(context, '/manage-students');
      },
      icon: const Icon(Icons.people, color: Colors.green),
    ),if (userRole == 'stan' || userRole == 'admin_stan')
    IconButton(
      onPressed: () {
        Navigator.pushNamed(context, '/stan-profile');
      },
      icon: const Icon(Icons.business, color: Colors.purple),
    ),
                          TextButton(onPressed: ()=>Navigator.pop(context, true), child: const Text('Hapus')),
                        ],
                      )) ?? false;
                      if(confirm) {
                          await ApiService().deleteMenu(item.id);
                          fetchProducts();
                      }
                   },
                   child: const Icon(Icons.delete, color: Colors.red, size: 20),
                 ),
               ],
             )
          ]
        ],
      ),
    );
  }

  Widget _buildPromoItem(ProductModel product) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: kLightGreyColor,
              image: product.image != null
                  ? DecorationImage(
                      image: NetworkImage('https://ukk-p2.smktelkom-mlg.sch.id/${product.image}'),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: product.image == null ? const Icon(Icons.fastfood, color: Colors.grey) : null,
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: blackTextStyle.copyWith(fontWeight: medium),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                "Rp ${product.price}",
                style: greyTextStyle.copyWith(
                  fontSize: 10,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "Rp ${product.discountPrice}",
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  product.quantity++;
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
              child: const Text(
                "Pesan",
                style: TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

} // <--- TUTUP KURUNG CLASS _HomePageState (PALING AKHIR)