import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
const String _BALANCE_DOC_ID = 'LuyuGYHl1k4IUl1A8hw8'; 
Future<void> _resetTotalBalance(BuildContext context) async {
  final firestore = FirebaseFirestore.instance;
  
  try {
    await firestore.collection('bakiye').doc(_BALANCE_DOC_ID).update({
      'toplam': 0.0,
    });
    final querySnapshot = await firestore.collection('islemler').get();
    final batch = firestore.batch();
    
    // Her bir belgeyi silme listesine ekle
    for (var doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toplam birikim ve tüm işlem kayıtları başarıyla sıfırlandı!')
      ));
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sıfırlama sırasında hata oluştu: $e')
      ));
    }
  }
}
void _showResetConfirmationDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Birikimi Sıfırla'),
        content: const Text(
          'Toplam birikimi ve tüm geçmiş işlem kayıtlarını sıfırlamak istediğinizden emin misiniz? Bu işlem geri alınamaz.',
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
              _resetTotalBalance(context);
            },
          ),
        ],
      );
    },
  );
}


class TransactionListScreen extends StatelessWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlem Geçmişi'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [ 
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.deepPurple),
            tooltip: 'Toplam Birikimi Sıfırla',
            onPressed: () => _showResetConfirmationDialog(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('islemler')
            .orderBy('tarih', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('İşlem Hatası: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Hiç işlem kaydı bulunamadı.'));
          }

          final transactions = snapshot.data!.docs;
          final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              final isExpense = transaction['tip'] == 'gider';
              final amount = (transaction['miktar'] as num?)?.toDouble() ?? 0.0;
              final category = transaction['kategori'] ?? 'Yok';
              final description = transaction['aciklama'] ?? '';
              
              // Tarih formatlama
              final Timestamp timestamp = transaction['tarih'] as Timestamp;
              final formattedDate = DateFormat('dd MMM, HH:mm').format(timestamp.toDate());

              return ListTile(
                leading: Icon(
                  isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isExpense ? Colors.red : Colors.green,
                ),
                title: Text(
                  currencyFormat.format(amount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isExpense ? Colors.red : Colors.green,
                  ),
                ),
                subtitle: Text('${isExpense ? 'Gider' : 'Gelir'} - $category\n$description'),
                trailing: Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              );
            },
          );
        },
      ),
    );
  }
}