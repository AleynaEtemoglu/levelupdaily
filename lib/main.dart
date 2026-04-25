import 'package:flutter/material.dart';

void main(){
  runApp(const LevelUpDaily());
}

class LevelUpDaily  extends StatelessWidget{
  const LevelUpDaily({super.key});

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
     home: const HomePage(),
   );
  }
}

class HomePage extends StatefulWidget{
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState ();
}

class _HomePageState  extends State<HomePage>{
  int toplamSkor=0; //skor hesabı için başlangıç değer
  @override
  Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text("LevelUp Daily"),
      centerTitle: true,
      actions: [
        //tema switch'i
        Switch(value: true,onChanged: (val){}),
      ],
    ),
    body: Column(
      children: [
        const SizedBox(height: 20,),
        //1.ksım: SKOR TABELASI (oyun paneli gibi)
        _buildScoreBoard(),
        const SizedBox(height: 20),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal:16.0),
            child:Align(
            alignment: Alignment.centerLeft,
              child: Text("Bugünkü Görevlerin",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
        )),
        //2.Kısım: GÖREV LİSTESİ(Şimdilik boş, buraya ListView gelecek)
        const Expanded(
            child:Center(
              child: Text("Henüz görev eklemedin, Kahraman!"),
            ),
        ),
      ],
    ),
    //3.Kısım: GÖREV EKLEME BUTONU
    floatingActionButton: FloatingActionButton(onPressed:(){
      //Buraya görev ekleme sayfasını bağlayacağım
    },
    child: const Icon(Icons.add),
    ),
  );
  }
  //Puan Tablosu Tasarımı
  Widget _buildScoreBoard(){
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors:[Color(0xFF1E3C72), Color(0xFF2A5298)],),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),//?
            blurRadius: 10,
            spreadRadius: 2,
          )
        ]
      ),
      child: Row(
        mainAxisAlignment:MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
             const Text("TOPLAM SKOR",
             style: TextStyle(color: Colors.white70, letterSpacing: 1.2),),
              Text("$toplamSkor XP",
                 style: const TextStyle(fontSize: 36,fontWeight: FontWeight.bold,color: Colors.white ),),
            ],
          ),
          const Icon(Icons.emoji_events,size:50,color: Colors.amber,)
        ],
      ),

    );
  }

}


