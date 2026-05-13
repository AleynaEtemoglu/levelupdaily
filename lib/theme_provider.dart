import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true; // Gizli değişken

  bool get isDarkMode => _isDarkMode; // Dışarıdan okumak için

  ThemeProvider() {
    _loadTheme(); // Uygulama açıldığında hafızadan oku
  }

  // Temayı değiştir ve herkese haber ver
  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners(); // İŞTE SİHİRLİ SATIR: Tüm sayfaları yeniler!

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
  }

  // Hafızadan yükleme fonksiyonu
  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    notifyListeners();
  }
}