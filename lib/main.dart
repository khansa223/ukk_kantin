import 'package:flutter/material.dart';
import 'package:ukk_kantin/shared/theme.dart';
import 'package:ukk_kantin/ui/pages/manage_students_page.dart';
import 'package:intl/date_symbol_data_local.dart'; // TAMBAH IMPORT INI

// Import semua halaman yang sudah dibuat
import 'package:ukk_kantin/ui/pages/splash_page.dart';
import 'package:ukk_kantin/ui/pages/stan_profile_page.dart';
import 'package:ukk_kantin/ui/pages/welcome_page.dart';
import 'package:ukk_kantin/ui/pages/sign_in_page.dart';
import 'package:ukk_kantin/ui/pages/sign_up_page.dart';
import 'package:ukk_kantin/ui/pages/home_page.dart';
import 'package:ukk_kantin/ui/pages/transaction_page.dart';
import 'package:ukk_kantin/ui/pages/manage_menu_page.dart';
import 'package:ukk_kantin/ui/pages/add_menu_page.dart';
import 'package:ukk_kantin/ui/pages/manage_discount_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('id_ID', null).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hilangkan label Debug di pojok kanan atas
      title: 'Kantin Sekolah',
      
      // Mengatur Tema Default Aplikasi
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
        useMaterial3: true,
      ),

      // Route Awal (Halaman yang pertama kali muncul)
      initialRoute: '/',
      
      // Daftar Peta Navigasi (Routes)
      routes: {
        '/': (context) => const SplashPage(),
        '/welcome': (context) => const WelcomePage(),
        '/sign-in': (context) => const SignInPage(),
        '/sign-up': (context) => const SignUpPage(),
        '/home': (context) => const HomePage(),
        '/transaction': (context) => const TransactionPage(),
        '/manage-students': (context) => const ManageStudentsPage(),
  '/stan-profile': (context) => const StanProfilePage(),
        
        // Route Khusus Admin Stan
        '/manage-menu': (context) => const ManageMenuPage(),
        '/add-menu': (context) => const AddMenuPage(),
        '/manage-discount': (context) => const ManageDiscountPage(),
      },
    );
  }
}