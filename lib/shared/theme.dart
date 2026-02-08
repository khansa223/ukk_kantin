import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- WARNA (Sesuai Hex Code Figma) ---
// Merah Background Utama (Hampir semua halaman pakai ini)
Color kPrimaryColor = const Color(0xFFFF0101); 

// Putih & Hitam Dasar
Color kWhiteColor = const Color(0xFFFFFFFF);
Color kBlackColor = const Color(0xFF000000);

// Abu-abu (Untuk tombol non-aktif atau background input)
Color kGreyColor = const Color(0xFFA7A9A8); 
Color kLightGreyColor = const Color(0xFFE8E8E8); // Background Home/Login
Color kDarkGreyColor = const Color(0xFFD9D9D9); // Background Halaman Pelanggan

// Warna Aksen (Tombol Edit & Voucher)
Color kCyanColor = const Color(0xFF38E4FF); 
Color kBlueColor = const Color(0xFF00BFFF); 

// --- TEXT STYLES (Font: Montserrat) ---
TextStyle blackTextStyle = GoogleFonts.montserrat(
  color: kBlackColor,
);

TextStyle whiteTextStyle = GoogleFonts.montserrat(
  color: kWhiteColor,
);

TextStyle greyTextStyle = GoogleFonts.montserrat(
  color: kGreyColor,
);

TextStyle primaryTextStyle = GoogleFonts.montserrat(
  color: kPrimaryColor,
);

// --- FONT WEIGHTS (Ketebalan Huruf) ---
FontWeight light = FontWeight.w300;
FontWeight regular = FontWeight.w400;
FontWeight medium = FontWeight.w500;
FontWeight semiBold = FontWeight.w600;
FontWeight bold = FontWeight.w700;
FontWeight extraBold = FontWeight.w800; // Sering dipakai di Judul Figma Anda