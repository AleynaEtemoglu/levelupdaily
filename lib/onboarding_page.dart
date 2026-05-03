
import 'package:flutter/material.dart';
import 'package:levelupdaily/setup_page.dart';
import 'package:shared_preferences/shared_preferences.dart';


class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  // Sayfalar arasında hareket etmek için kontrolcü
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Sayfaları tanımlıyoruz
  final List<Map<String, String>> _pages = [
    {
      "title": "Kendi Maceranı Yarat",
      "desc": "Günlük görevlerini ekle ve onları birer RPG görevine dönüştür.",
      "icon": "🎯"
    },
    {
      "title": "XP Kazan ve Seviye Atla",
      "desc": "Görevleri tamamladıkça puan kazan, kahramanını zirveye taşı.",
      "icon": "⚡"
    },
    {
      "title": "Kayıt Tut, Gelişimi Gör",
      "desc": "İstatistiklerinle ne kadar yol kat ettiğini her gün takip et.",
      "icon": "📈"
    },
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstTime', false);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const SetupPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. KAYDIRILABİLİR SAYFALAR
          PageView.builder(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() {
                _currentPage = page;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return _buildPageContent(index);
            },
          ),

          // 2. ALT KISIM (Noktalar ve Buton)
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // Sayfa indikatörü (Noktalar)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                        (index) => _buildDot(index),
                  ),
                ),
                const SizedBox(height: 30),
                // Buton
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage == _pages.length - 1) {
                        _finishOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.ease,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? "BAŞLAYALIM!" : "İLERLE",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sayfa içeriğini oluşturan yardımcı fonksiyon
  Widget _buildPageContent(int index) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_pages[index]["icon"]!, style: const TextStyle(fontSize: 100)),
          const SizedBox(height: 40),
          Text(
            _pages[index]["title"]!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
          const SizedBox(height: 20),
          Text(
            _pages[index]["desc"]!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Alt taraftaki küçük noktalar
  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      height: 10,
      width: _currentPage == index ? 25 : 10,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.blueAccent : Colors.grey,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}