// lib/screens/ceyiz_list_screen.dart içindeki kod (Hata Giderildi)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CeyizListScreen extends StatefulWidget {
  const CeyizListScreen({super.key});

  @override
  State<CeyizListScreen> createState() => _CeyizListScreenState();
}

class _CeyizListScreenState extends State<CeyizListScreen> {
  
  void _toggleItemStatus(DocumentSnapshot itemDoc, bool currentValue) {
    FirebaseFirestore.instance
        .collection('ceyiz')
        .doc(itemDoc.id)
        .set({'alindi': !currentValue}, SetOptions(merge: true)); 
  }

  void _deleteItem(BuildContext context, DocumentSnapshot itemDoc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Öğe Silme Onayı'),
        content: Text('${itemDoc['isim']} adlı öğeyi listeden kaldırmak istediğinizden emin misiniz?'),
        actions: <Widget>[
          TextButton(child: const Text('İPTAL', style: TextStyle(color: Colors.white70)), onPressed: () { Navigator.of(ctx).pop(); }),
          TextButton(child: const Text('SİL', style: TextStyle(color: Colors.red)), onPressed: () {
            FirebaseFirestore.instance.collection('ceyiz').doc(itemDoc.id).delete();
            Navigator.of(ctx).pop(); 
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tüm Çeyiz Listesi'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('ceyiz').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Çeyiz listenizde hiç öğe bulunamadı.'));
          }

          final ceyizItems = snapshot.data!.docs;

          return ListView.builder(
            itemCount: ceyizItems.length,
            itemBuilder: (context, index) {
              final item = ceyizItems[index];
              // Null safety ve containsKey hatası giderildi (item.data() güvenli hale getirildi)
              final Map<String, dynamic>? itemData = item.data() as Map<String, dynamic>?;
              
              final String? kategori = itemData != null && itemData.containsKey('kategori') 
                                        ? item['kategori'] : 'Kategori Yok';
              
              final isCompleted = item['alindi'] as bool? ?? false;
              final isim = item['isim'] as String? ?? 'Tanımsız Ürün';

              return Dismissible(
                key: ValueKey(item.id),
                background: Container(
                  color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) { _deleteItem(context, item); },
                child: ListTile(
                  leading: Checkbox(
                    value: isCompleted,
                    onChanged: (bool? value) { _toggleItemStatus(item, isCompleted); },
                    activeColor: Colors.pinkAccent,
                  ),
                  title: Text(isim, style: TextStyle(decoration: isCompleted ? TextDecoration.lineThrough : null, color: isCompleted ? Colors.white54 : Colors.white)),
                  subtitle: Text(kategori ?? 'Kategori Yok'),
                  onTap: () { _toggleItemStatus(item, isCompleted); },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yeni ürün eklemek için Firebase konsolunu kullanın.')),
          );
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
      ),
    );
  }
}