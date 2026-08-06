import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/splash_screen.dart'; // <-- Diubah menjadi import splash_screen

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale data agar format tanggal 'id_ID' tidak error
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buku Kas App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Jadikan SplashScreen sebagai halaman awal yang dibuka
      home: const SplashScreen(),
    );
  }
}