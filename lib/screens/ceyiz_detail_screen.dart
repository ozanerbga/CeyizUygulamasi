// lib/screens/ceyiz_detail_screen.dart dosyasının KESİN VE NİHAİ KODU

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CeyizDetailScreen extends StatefulWidget {
  final String categoryTitle;
  final String categoryName; // Filtreleme için kullanılacak olan anahtar

  const CeyizDetailScreen({
    super.key,
    required this.categoryTitle,
    required this.categoryName,
  });

  @override
  State<CeyizDetailScreen> createState() => _CeyizDetailScreenState();
}

class _CeyizDetailScreenState extends State<CeyizDetailScreen> {
  final TextEditingController _itemController = TextEditingController();

  // Firestore'a yeni bir ürün ekler
  Future<void> _addItem(String itemName) async {
    if (itemName.trim().isEmpty) return;

    await FirebaseFirestore.instance.collection('ceyiz').add({
      'isim': itemName,
      'alindi': false, 
      'kategori': widget.categoryName, // Doğru kategoriye ekler
    });

    _itemController.clear();
  }

  // Ürünün "Alındı" durumunu değiştirir
  void _toggleItemStatus(DocumentSnapshot itemDoc, bool currentValue) {
    FirebaseFirestore.instance
        .collection('ceyiz')
        .doc(itemDoc.id)
        .set({'alindi': !currentValue}, SetOptions(merge: true));
  }

  // Ürünü listeden siler
  void _deleteItem(DocumentSnapshot itemDoc) {
    FirebaseFirestore.instance.collection('ceyiz').doc(itemDoc.id).delete();
  }

  // YENİ METOT: Modal Bottom Sheet ile giriş formunu gösterir
  void _showAddItemSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Yeni ${widget.categoryTitle} Ürünü', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                TextField(
                  controller: _itemController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Ürün Adı',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (value) {
                    _addItem(value);
                    Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    _addItem(_itemController.text);
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text('Listeye Ekle', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    minimumSize: const Size(double.infinity, 45),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryTitle), 
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('ceyiz')
            .where('kategori', isEqualTo: widget.categoryName) 
            .orderBy('alindi') // En baştaki sıralamayı geri getirdik
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('${widget.categoryTitle} kategorisinde ürün bulunamadı. Lütfen "+" ile ekleme yapın.', style: TextStyle(color: Colors.white70)));
          }

          final items = snapshot.data!.docs;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final doc = items[index];
              final name = doc['isim'];
              final alindi = doc['alindi'] as bool;

              return Dismissible(
                key: Key(doc.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  _deleteItem(doc);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name listeden silindi.')));
                },
                // Modern List Item
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  leading: Icon(
                    alindi ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: alindi ? Colors.green.shade500 : Colors.grey.shade600,
                  ),
                  title: Text(
                    name,
                    style: TextStyle(
                      decoration: alindi ? TextDecoration.lineThrough : TextDecoration.none,
                      color: alindi ? Colors.white54 : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    _toggleItemStatus(doc, alindi);
                  },
                ),
              );
            },
          );
        },
      ),
      // YENİ: FAB ile giriş penceresini aç
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemSheet(context),
        backgroundColor: Colors.pinkAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}