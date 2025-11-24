// lib/screens/main_screen.dart dosyasının TAM VE NİHAİ KODU

import 'package:flutter/material.dart';
// Özel Ekran Importları
import 'dashboard_screen.dart';
import 'transaction_list_screen.dart'; 
import 'reports_screen.dart'; 
import 'ceyiz_category_screen.dart'; 

// Placeholder ekranı
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title, 
        style: TextStyle(
          fontSize: 24, 
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge!.color?.withOpacity(0.7)
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // Alt menüdeki ekranlar listesi
  static final List<Widget> _widgetOptions = <Widget>[
    const DashboardScreen(),         // 0. index: Ana Ekran (Bakiye/Kurlar)
    const TransactionListScreen(),    // 1. index: Bütçe (İşlem Listesi)
    const CeyizCategoryScreen(),      // 2. index: Çeyiz Kategori Menüsü
    const ReportsScreen(),            // 3. index: Genel Durum Takibi
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Arka planı koyu tema için sabitledik
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      body: _widgetOptions.elementAt(_selectedIndex),
      
      // BOTTOM NAVIGATION BAR (FLOATING iOS STİLİ)
      bottomNavigationBar: Padding(
        // Alttan boşluğu artırarak daha çok 'kayıyor' görünmesini sağladık
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 30), 
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30.0), 
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor, // Koyu temada kart rengini kullan
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4), // Daha belirgin gölge
                  spreadRadius: 2,
                  blurRadius: 15,
                  offset: const Offset(0, 5)
                ),
              ],
            ),
            child: BottomNavigationBar(
              elevation: 0, 
              type: BottomNavigationBarType.fixed,
              backgroundColor: Theme.of(context).cardColor, // Tema rengini kullan
              selectedItemColor: Colors.pinkAccent, // Seçili ikon rengini vurguladık
              unselectedItemColor: Colors.white54, // Seçili olmayan ikon rengi
              
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana Ekran'),
                BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Bütçe'),
                BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Liste'),
                BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Raporlar'),
              ],
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
            ),
          ),
        ),
      ),
    );
  }
}