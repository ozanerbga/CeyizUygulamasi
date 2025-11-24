// lib/screens/auth_screen.dart dosyasına yapıştırılacak kod

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true; // Giriş mi, Kayıt mı ekranı

  // FirebaseAuth servisi
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _submitAuthForm() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty || password.length < 6) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen geçerli bir e-posta ve en az 6 karakterli şifre girin.')),
        );
      }
      return;
    }

    try {
      if (_isLogin) {
        // Giriş Yap
        await _auth.signInWithEmailAndPassword(email: email, password: password);
      } else {
        // Kayıt Ol
        await _auth.createUserWithEmailAndPassword(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Bir hata oluştu. Lütfen tekrar deneyin.';
      if (e.message != null) {
        message = e.message!;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      // Diğer hataları yakala
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Giriş Yap' : 'Kayıt Ol'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Özge & [Adınız] Evlilik Kasası',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'E-posta'),
                ),
                TextField(
                  controller: _passwordController,
                  obscureText: true, // Şifreyi gizle
                  decoration: const InputDecoration(labelText: 'Şifre'),
                ),
                const SizedBox(height: 20),
                
                // Giriş/Kayıt Butonu
                ElevatedButton(
                  onPressed: _submitAuthForm,
                  child: Text(_isLogin ? 'Giriş Yap' : 'Kayıt Ol'),
                ),

                // Mod Değiştirme Butonu
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                    });
                  },
                  child: Text(_isLogin ? 'Yeni Hesap Oluştur' : 'Zaten hesabım var'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}