
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Widget buildCeyizProgress() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('ceyiz').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink(); 
        }
        
        final allItems = snapshot.data!.docs;
        final totalCount = allItems.length;
        // Tamamlanmış (alindi: true) olanları say
        final completedCount = allItems.where((doc) => doc['alindi'] == true).length;
        
        // İlerleme yüzdesi hesaplanır
        final progressPercent = totalCount > 0 ? completedCount / totalCount : 0.0;
        final progressPercentage = (progressPercent * 100).toStringAsFixed(0);

        return Padding(
          padding: const EdgeInsets.only(bottom: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Çeyiz Tamamlanma Durumu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              
              LinearProgressIndicator(
                value: progressPercent, // Çubuğun doluluk oranı
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: Colors.grey.shade800,
                color: Colors.pinkAccent, 
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$progressPercentage% Tamamlandı ($completedCount / $totalCount)', style: const TextStyle(color: Colors.white70)),
                  Text(totalCount == 0 ? '' : (progressPercent == 1.0 ? '🎉 Bitti!' : 'Devam Ediyor'), style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
  // -------------------------------------------------------------------------


  // --- 2. DÖVİZ KURLARI WIDGET'I ---
  Future<Map<String, String>> _fetchRates() async {
    // Statik test verileri
    await Future.delayed(const Duration(seconds: 1)); 
    return {
      'USD': '32,50 ₺', 
      'EUR': '35,20 ₺', 
      'GOLD': '2.450 ₺',
    };
  }

  Widget _buildRateCard(String title, String rate, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 5),
          Text(rate, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget buildCurrencyRates() {
    return FutureBuilder<Map<String, String>>(
      future: _fetchRates(), 
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Kur verisi çekilemedi.', style: TextStyle(color: Colors.red)));
        }

        final rates = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Anlık Döviz Kurları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              children: [
                Expanded(child: _buildRateCard('Dolar (USD)', rates['USD']!, Colors.blueGrey)),
                const SizedBox(width: 8), 
                Expanded(child: _buildRateCard('Euro (EUR)', rates['EUR']!, Colors.indigo)),
                const SizedBox(width: 8), 
                Expanded(child: _buildRateCard('Altın (GR)', rates['GOLD']!, Colors.amber.shade800)),
              ],
            ),
          ],
        );
      },
    );
  }
  // -------------------------------------------------------------------------


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Genel Durum Takibi'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. ÇEYİZ İLERLEME ÇUBUĞU BURADA!
            buildCeyizProgress(),
            
            // 2. CANLI KUR BİLGİLERİ
            const SizedBox(height: 20),
            buildCurrencyRates(),

            const SizedBox(height: 40),
            Center(
              child: Text(
                'Tüm detaylı gelir/gider geçmişi "Bütçe" sekmesindedir.', 
                style: TextStyle(color: Colors.white60, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}