// lib/screens/dashboard_screen.dart dosyasının TAM VE NİHAİ KODU

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:ceyiz_uygulamasi/screens/add_expense_screen.dart'; 
import 'package:ceyiz_uygulamasi/screens/add_income_screen.dart';

// StatefulWidget olarak değiştirildi
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static const String BALANCE_DOC_ID = 'LuyuGYHl1k4IUl1A8hw8';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  // --- 1. DÖVİZ KURLARI WIDGET'I ---
  Future<Map<String, String>> _fetchRates() async {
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

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
          children: [
            Expanded(child: _buildRateCard('Dolar (USD)', rates['USD']!, Colors.blueGrey)),
            const SizedBox(width: 8), 
            Expanded(child: _buildRateCard('Euro (EUR)', rates['EUR']!, Colors.indigo)),
            const SizedBox(width: 8), 
            Expanded(child: _buildRateCard('Altın (GR)', rates['GOLD']!, Colors.amber.shade800)),
          ],
        );
      },
    );
  }
  // ----------------------------------------------------


  // --- 2. BAKİYE KARTI (FULL GENİŞLİK) ---
  Widget buildTotalBalanceCard(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('bakiye').doc(DashboardScreen.BALANCE_DOC_ID).snapshots(), 
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SizedBox(height: 200, child: Center(child: CircularProgressIndicator())));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Bakiye verisi bulunamadı!', style: TextStyle(color: Colors.red)));
        }

        double toplamBakiye = 0.0;
        
        var data = snapshot.data!.data() as Map<String, dynamic>;
        num? bakiyeNum = data['toplam']; 
        toplamBakiye = bakiyeNum?.toDouble() ?? 0.0;

        final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

        // --- GRADYAN VE GÖRSEL STİL BURADA ---
        return Container(
          width: double.infinity, 
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade900, Colors.purple.shade700],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16), 
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Toplam Tutar', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 8),
              Text(currencyFormat.format(toplamBakiye), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
            ],
          ),
        );
      },
    );
  }
  
  // --- 4. YENİ: SON İŞLEMLER LİSTESİ WIDGET'I ---
  Widget buildLatestTransactions() {
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('islemler')
          .orderBy('tarih', descending: true) // En yeniyi üste al
          .limit(4) // Sadece son 4 kaydı çek
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Henüz işlem yok.'));
        }

        final transactions = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true, // Listeyi içeriğe sığdır
          physics: const NeverScrollableScrollPhysics(), // Dıştaki scroll'u kullan
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            final isExpense = transaction['tip'] == 'gider';
            final amount = (transaction['miktar'] as num?)?.toDouble() ?? 0.0;
            final category = transaction['kategori'] ?? 'Tanımsız';
            
            // Tarih formatlama
            final Timestamp timestamp = transaction['tarih'] as Timestamp;
            final formattedDate = DateFormat('dd MMM').format(timestamp.toDate());

            return ListTile(
              leading: Icon(
                isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                color: isExpense ? Colors.red : Colors.green,
              ),
              title: Text(category, style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              trailing: Text(
                currencyFormat.format(amount),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isExpense ? Colors.red : Colors.green,
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- SIFIRLAMA MANTIĞI: Toplam birikimi 0'a sıfırlar ---
  Future<void> _resetTotalBalance() async {
    try {
      await FirebaseFirestore.instance.collection('bakiye').doc(DashboardScreen.BALANCE_DOC_ID).update({
        'toplam': 0.0,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toplam birikim başarıyla sıfırlandı!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata oluştu: Birikim sıfırlanamadı. ($e)')),
        );
      }
    }
  }

  void _showResetConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Birikimi Sıfırla'),
          content: const Text(
            'Toplam birikimi sıfırlamak istediğinizden emin misiniz? Bu işlem geri alınamaz ve birikiminiz 0 ₺ olarak ayarlanacaktır.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('İptal', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop(); 
              },
            ),
            TextButton(
              child: const Text('Sıfırla', style: TextStyle(color: Colors.green)),
              onPressed: () {
                Navigator.of(context).pop(); 
                _resetTotalBalance();
              },
            ),
          ],
        );
      },
    );
  }

  // --- HIZLI İŞLEMLER BUTONLARI ---
  Widget buildFinancialActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center, 
      children: [
        QuickActionButton(
          icon: Icons.add_circle, 
          label: 'Para Ekle', 
          color: Colors.green,
          onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const AddIncomeScreen()));
          },
        ),
        const SizedBox(width: 40), 
        QuickActionButton(
          icon: Icons.remove_circle, 
          label: 'Gider Ekle', 
          color: Colors.red,
          onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const AddExpenseScreen()));
          },
        ),
      ],
    );
  }
  // ----------------------------------------------------


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Özge & Ozan Evlilik Kasası', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.deepPurple),
            tooltip: 'Birikimi Sıfırla',
            onPressed: _showResetConfirmationDialog, 
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TOPLAM BİRİKİM KARTI 
            buildTotalBalanceCard(context),
            const SizedBox(height: 24),
            
            // 2. DÖVİZ KURLARI BURAYA GELDİ
            buildCurrencyRates(),
            const SizedBox(height: 24),

            // 3. FİNANSAL İŞLEMLER
            buildFinancialActions(context),
            const SizedBox(height: 24),

            const Text(
              'Son İşlemler',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // YENİ: SON İŞLEMLERİN LİSTESİ BURADA
            buildLatestTransactions(),
          ],
        ),
      ),
    );
  }
}

class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap; 

  const QuickActionButton({super.key, required this.icon, required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector( 
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        width: 120, 
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(
              label, 
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}