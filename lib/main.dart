import 'package:flutter/material.dart';
//import 'home_page.dart';
import 'onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async{
  ///Flutter motorunun hazır olduğundan emin oluyoruz (async işlemler için şart)
  WidgetsFlutterBinding.ensureInitialized();

  /// Telefonda küçük bir veri alanı açıyoruz.
  final prefs= await SharedPreferences.getInstance();

  /// 'isFirstime' değerini oku. Eğer hiç yoksa(null), true kabul et.
  bool isFirstTime= prefs.getBool('isFirstTime') ?? true;

  runApp(LevelUpDaily( isFirstTime : isFirstTime));
}

class LevelUpDaily  extends StatelessWidget{
  final bool isFirstTime;
  const LevelUpDaily({super.key, required this.isFirstTime});

  @override
  Widget build(BuildContext context) {
   return MaterialApp(
     title: 'LevelUp Daily',
     debugShowCheckedModeBanner: false,
     //oyun teması için koyu bir tema tanımlıyoruz
     theme: ThemeData(
       brightness: Brightness.dark,
       primarySwatch: Colors.blue,
       scaffoldBackgroundColor: const Color(0xFF121212),//Derin/lacivert
     ),
     home:  const OnboardingPage()  ,
   );
  }
}

///isFirstTime ? : const HomePage()

