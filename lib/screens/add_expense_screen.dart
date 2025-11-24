// lib/screens/add_expense_screen.dart (SADELEŞTİRİLMİŞ VE KATEGORİLİ)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _amountController = TextEditingController();
  String? _selectedCategory; // Seçilen kategoriyi tutar

  final List<String> _expenseCategories = ['Ev Eşyası', 'Mobilya', 'Beyaz Eşya', 'Düğün', 'Balayı', 'Kıyafet', 'Diğer Gider'];

  final String balanceDocId = 'LuyuGYHl1k4IUl1A8hw8'; 

  Future<void> _updateBalance(BuildContext context) async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    const isExpense = true; 
    final category = _selectedCategory ?? 'Tanımsız Gider'; // Dropdown'dan değeri alır
    final person = 'Ozan'; 

    if (amount <= 0 || _selectedCategory == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen geçerli bir miktar girin ve kategori seçin.')),
        );
      }
      return;
    }

    final firestore = FirebaseFirestore.instance;
    final balanceRef = firestore.collection('bakiye').doc(balanceDocId);
    final transactionsRef = firestore.collection('islemler');

    try {
      await firestore.runTransaction((transaction) async {
        final docSnapshot = await transaction.get(balanceRef);
        double currentBalance = (docSnapshot.data()?['toplam'] as num?)?.toDouble() ?? 0.0;
        
        double newBalance = currentBalance - amount; // Sadece çıkarma

        // 1. TOPLAM BAKİYEYİ GÜNCELLE
        transaction.set(balanceRef, {'toplam': newBalance}, SetOptions(merge: true));

        // 2. DETAYLI İŞLEM KAYDINI OLUŞTUR
        transaction.set(transactionsRef.doc(), {
            'miktar': amount,
            'tarih': FieldValue.serverTimestamp(), 
            'tip': 'gider',
            'kategori': category,
            'aciklama': '', // KALDIRILDI
            'kisi': person,
        });
      });
      
      if (mounted) { 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gider kaydedildi: $category')),
        );
        Navigator.pop(context);
      }

    } catch (e) {
      if (mounted) { 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İşlem Hatası: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gider Kaydet'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // MİKTAR GİRİŞİ
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Miktar (₺)',
                  border: OutlineInputBorder(),
                  prefixText: '₺ ',
                ),
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 25),

              // KATEGORİ MENÜSÜ (Dropdown)
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Kategori Seçin',
                  border: OutlineInputBorder(),
                ),
                value: _selectedCategory,
                hint: const Text('Gider Kategorisi'),
                items: _expenseCategories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),
              const SizedBox(height: 30),
              
              // GİDER KAYDET BUTONU
              ElevatedButton.icon(
                icon: const Icon(Icons.remove_circle),
                label: const Text('Gider Kaydet', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () => _updateBalance(context), 
              ),
            ],
          ),
        ),
      ),
    );
  }
}