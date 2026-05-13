import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 1. Provider'ı ekledik
import 'home_page.dart';
import 'onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_provider.dart'; // 2. Oluşturduğumuz Provider dosyasını ekledik

void main() async{
  ///Flutter motorunun hazır olduğundan emin oluyoruz (async işlemler için şart)
  WidgetsFlutterBinding.ensureInitialized();

  /// Telefonda küçük bir veri alanı açıyoruz.
  final prefs= await SharedPreferences.getInstance();

  /// 'isFirstime' değerini oku. Eğer hiç yoksa(null), true kabul et.
  bool isFirstTime= prefs.getBool('isFirstTime') ?? true;

  runApp(
// 3. Uygulamayı Provider ile sarmalıyoruz
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: LevelUpDaily(isFirstTime: isFirstTime),
    ),
      );
}

class LevelUpDaily  extends StatelessWidget{
  final bool isFirstTime;
  const LevelUpDaily({super.key, required this.isFirstTime});

  @override
  Widget build(BuildContext context) {
    // 4. Tema durumunu dinliyoruz
    final themeProvider = Provider.of<ThemeProvider>(context);
   return MaterialApp(
     title: 'LevelUp Daily',
     debugShowCheckedModeBanner: false,
     // 5. Temayı merkezi yönetimden alıyoruz
     theme: themeProvider.isDarkMode
         ? ThemeData.dark().copyWith(
       scaffoldBackgroundColor: const Color(0xFF121212),
       primaryColor: Colors.blue,
     )
         : ThemeData.light().copyWith(
       scaffoldBackgroundColor: Colors.grey[100],
       primaryColor: Colors.blueAccent,
     ),
     home: isFirstTime ? const OnboardingPage() : const HomePage()  ,
   );
  }
}



