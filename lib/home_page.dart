import 'package:flutter/material.dart';
import 'package:levelupdaily/database_helper.dart';
import 'package:levelupdaily/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gorev_model.dart';
import 'istatistik_sayfasi.dart';


class HomePage extends StatefulWidget{
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState ();
}

class _HomePageState  extends State<HomePage>{
  /// Kahraman adını hafızadan alıp okuma
  String kahramanAdi = "Kahraman"; // varsayılan isim

  @override
  void initState(){
    super.initState();
    _kahramanAdiniGetir(); // Sayfa açılır açılmaz ismi oku
  }
  /// Hafızadan ismi çeken fonksiyon
  Future<void> _kahramanAdiniGetir() async{
    final prefs =await SharedPreferences.getInstance();
    setState(() {
      // Eğer heroName yoksa varsayılanı kullan
      kahramanAdi= prefs.getString('heroName') ?? "Kahraman";
    });
  }

  //1.TOPLAM SKOR DEĞİŞKENİ
  int toplamSkor=0; //skor hesabı için başlangıç değer

  //2. GÖREV LİSTESİ DEĞİŞKENİ
  //Burada 'Gorev' modelini kullanarak bir liste oluşturuyoruz
  List<Gorev> bugunkuGorevler=[];

  Color _zorlukRengiVer(int zorluk){
    if(zorluk <=2) return Colors.green;
    if(zorluk <=4) return Colors.orange;
    return Colors.red;
  }

  //DİNAMİK YAPININ KURULUMU
  void _gorevEklemePenceresi(BuildContext context){
    /// 1. Controller'ı burada oluşturuyoruz ki kullanıcının yazdıklarını okuyalım.
    TextEditingController _controller=TextEditingController(); // Yazıyı okumak için
    int secilenZorluk=1; // Varsayılan zorluk
    /// 2. Bu fonksiyon ekranın altından yukarı doğru o gri/siyah paneli açar.
    showModalBottomSheet(
      context: context, /// Hangi sayfanın üzerine açılacağını söyler.
      isScrollControlled: true, /// Klavye açıldığında ekranın kapanmamasını sağlar.
      builder: (context){
        /// 3. StatefulBuilder: ÇOK ÖNEMLİ! Pencere içindeki Slider'ı kaydırdığında
        /// sadece pencere içindeki sayıların değişmesi için kullanılır.
        return StatefulBuilder( // Pencere içindeki değişimleri (zorluk seçimi gibi) yakalamak için
          builder: (context, setModalState){
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom, /// Klavye pencereyi kapatmasın diye boşluk ekler.
                  left: 20, right: 20, top: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min , /// Pencere boyutu içeriği kadar olsun (tam ekran olmasın).
                children: [
                  /// 4. Kullanıcının yazı yazdığı yer.
                  TextField(
                    controller: _controller, /// Yazıyı kontrol etmek için yukarıdaki ajanımızı bağladık.
                    decoration: const InputDecoration(
                      labelText: "Görevin Nedir?",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Text("Zorluk Derecesi: $secilenZorluk"),
                  /// 5. Kaydırmalı çubuk slider
                  Slider(
                    value: secilenZorluk.toDouble(),
                    min: 1,max: 5, divisions: 4,
                    onChanged: (val){
                      /// 6. setModalState: Slider kayınca sadece bu penceredeki
                      ///  'secilenZorluk' sayısını günceller.
                      setModalState((){  // Sadece pencereyi günceller
                        secilenZorluk=val.toInt();
                      });
                    },
                  ),
                  /// 7. Onay Butonu
                  ElevatedButton(
                    onPressed: (){
                      if(_controller.text.isNotEmpty){
                        /// 8. setState: Ana sayfadaki listeyi günceller.
                        setState(() { //Tüm ana ekranı günceller
                          bugunkuGorevler.add(
                            Gorev(ad: _controller.text, zorluk: secilenZorluk),
                          );
                        });
                        Navigator.pop(context); /// İş bitt pencereyi kapat.
                      }
                    },
                    child: const Text("Listeye Ekle"),
                  ),
                  const SizedBox(height: 20,) ,
                ],
              ),
            );
          },
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("LevelUp Daily"),
        centerTitle: true,
        actions: [
          //tema switch'i
          Switch(value: Provider.of<ThemeProvider>(context).isDarkMode,
              onChanged: (val){// setState kullanmaya GEREK YOK, Provider otomatik halleder.
                Provider.of<ThemeProvider>(context, listen: false).toggleTheme();}),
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
          //2.Kısım: GÖREV LİSTESİ( buraya ListView gelecek)
          Expanded(
            child: bugunkuGorevler.isEmpty
                ? const Center(child: Text("Bugün çok sakin... Haydi bir görev ekle!"),)
                :ListView.builder(
              itemCount: bugunkuGorevler.length, // Listedeki eleman sayısı kadar dön
              itemBuilder: (context, index) {
                final gorev = bugunkuGorevler[index]; // O anki görevi al

                return Dismissible(
                  /// 1. Her elemanın benzersiz bir elemanı olmalı
                  key: Key(gorev.ad+ index.toString()),

                  /// 2. Silme yönü (Sadece sağdan sola kaydırınca silinsin)
                  direction: DismissDirection.endToStart,

                  /// 3. Arka plan rengi ve çöp kutusu ikonu
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white,),
                  ),

                  /// 4. Kaydırma işlemi bitince ne yapılsın?
                  onDismissed: (direction) {
                    setState(() {
                      /// Eğer görev yapılmışsa ve siliniyorsa, puanı geri dönüştürelim
                      if(gorev.yapildiMi){
                        toplamSkor -= (gorev.zorluk*20);
                        // Görev tamamlandığında çağır:
                      }

                      /// Listeden asıl silme işlemini yapıyoruz:
                      bugunkuGorevler.removeAt(index);
                    });
                    /// Kullanıcıya geri bildirim verelim
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${gorev.ad} silindi"),),
                    );
                  },
                  child: Card(
                    color: const Color(0xFF1E1E1E), // Koyu kart rengi
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: Checkbox(
                        activeColor: Colors.blueAccent,
                        value: gorev.yapildiMi,
                        onChanged: (bool? value) async {
                          setState(() {
                            gorev.yapildiMi = value!;
                            // SKOR HESABI BURADA DEVREYE GİRECEK:
                            if (gorev.yapildiMi) {
                              toplamSkor += (gorev.zorluk * 20); // x=20 demiştik
                            } else {
                              toplamSkor -= (gorev.zorluk * 20); // Tik kaldırılırsa puanı geri al
                            }
                          });
                          // VERİYİ VERİTABANINA ŞİMDİ GÖNDERİYORUZ
                          if (gorev.yapildiMi) {
                            await DatabaseHelper.instance.xpKaydet(gorev.zorluk * 20);
                          }
                        },
                      ),
                      title: Text(
                        gorev.ad,
                        style: TextStyle(
                          decoration: gorev.yapildiMi ? TextDecoration.lineThrough : null,
                          color: gorev.yapildiMi ? Colors.grey : Colors.white,
                        ),
                      ),
                      subtitle: Text("Zorluk: ${gorev.zorluk}",
                          style: TextStyle(color: _zorlukRengiVer(gorev.zorluk))),
                      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
      //3.Kısım: GÖREV EKLEME BUTONU
      floatingActionButton:Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // İSTATİSTİK BUTONU (Yeni Eklenen)
          FloatingActionButton(
            heroTag: "stats_btn", // İki buton olduğu için heroTag şart
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const IstatistikSayfasi()),
              );
            },
            backgroundColor: Colors.blueGrey,
            mini: true, // Biraz daha küçük olması şık durur
            child: const Icon(Icons.bar_chart),
          ),
          const SizedBox(height: 15),
          // MEVCUT GÖREV EKLEME BUTONU
          FloatingActionButton(
            heroTag: "add_btn",
            onPressed: () => _gorevEklemePenceresi(context),
            child: const Icon(Icons.add),
          ),
        ],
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
              Text(
                "HOŞ GELDİN, ${kahramanAdi.toUpperCase()}",
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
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
