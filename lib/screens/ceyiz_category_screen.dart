// lib/screens/ceyiz_category_screen.dart dosyasının KESİN VE NİHAİ KODU (Tek Sütun)

import 'package:flutter/material.dart';
import 'ceyiz_detail_screen.dart'; 

class CeyizCategoryScreen extends StatelessWidget {
  const CeyizCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Tüm kategorileriniz ve filtreleme anahtarları
    final List<Map<String, dynamic>> categories = [
      {'title': 'Mutfak Eşyaları', 'icon': Icons.restaurant, 'category_name': 'mutfak'},
      {'title': 'Beyaz Eşya', 'icon': Icons.kitchen, 'category_name': 'beyazesya'},
      {'title': 'Yatak Odası', 'icon': Icons.bed, 'category_name': 'yatakodasi'},
      {'title': 'Banyo Çeyizleri', 'icon': Icons.bathtub, 'category_name': 'banyo'},
      {'title': 'Salon & Mobilya', 'icon': Icons.chair, 'category_name': 'salon'},
      {'title': 'Ev Tekstili', 'icon': Icons.checkroom, 'category_name': 'evtekstili'},
      {'title': 'Elektronik', 'icon': Icons.blender, 'category_name': 'elektronik'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Çeyiz Kategorileri'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      // GRID YAPISI KALDIRILDI, ŞİMDİ BASİT LİSTE GÖRÜNÜMÜ
      body: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10.0), // Kartlar arasına boşluk
            child: GestureDetector(
              onTap: () {
                // Detay ekranına yönlendir
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CeyizDetailScreen(
                      categoryTitle: category['title'],
                      categoryName: category['category_name'],
                    ),
                  ),
                );
              },
              // FULL GENİŞLİK KART VE GRADYAN
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade600, Colors.pinkAccent.shade200],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row( // İçeriği sola hizalar
                  children: [
                    Icon(category['icon'], size: 30, color: Colors.white),
                    const SizedBox(width: 15),
                    Text(
                      category['title'],
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(), // Yazı ile ok arasına boşluk koyar
                    const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white70),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}