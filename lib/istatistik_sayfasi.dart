import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'database_helper.dart'; // Veritabanı yardımcımızı dahil ettik

class IstatistikSayfasi extends StatefulWidget {
  const IstatistikSayfasi({super.key});

  @override
  State<IstatistikSayfasi> createState() => _IstatistikSayfasiState();
}

class _IstatistikSayfasiState extends State<IstatistikSayfasi> {
  List<FlSpot> spots = [];
  bool yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _verileriYukle(); // Sayfa açılır açılmaz verileri çek
  }

  // Veritabanından verileri çekip grafik noktalarına (FlSpot) dönüştüren fonksiyon
  Future<void> _verileriYukle() async {
    final veriler = await DatabaseHelper.instance.haftalikVeriGetir();

    // Bugün haftanın kaçıncı günü? (Pzt=1, Sal=2, Çar=3...)
    int bugunIndex = DateTime.now().weekday - 1;
    List<FlSpot> tempSpots = [];

    // Eğer veritabanı boşsa kullanıcıya boş grafik göstermemek için (0,0) noktası ekleyelim
    if (veriler.isEmpty) {
      tempSpots.add(FlSpot(bugunIndex.toDouble(), 0)); // Veri yoksa bugünü 0 göster
    } else {
      // Veritabanındaki son veriyi al ve bugünün indeksine yerleştir
      // (Şimdilik tek gün kaydettiğimiz için bu mantık en sağlıklısı)
      double sonXP = double.parse(veriler.last['xp'].toString());
      tempSpots.add(FlSpot(bugunIndex.toDouble(), sonXP));

      // İLERİ SEVİYE: Eğer veritabanında geçmiş günler de varsa
      // onları da döngüyle uygun indekslere yerleştirebiliriz.
    }

    setState(() {
      spots = tempSpots;
      yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark RPG Teması
      appBar: AppBar(
        title: const Text("Gelişim Grafiği"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: yukleniyor
          ? const Center(child: CircularProgressIndicator()) // Veriler gelene kadar dönen çark
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Haftalık Performans (XP)",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent
              ),
            ),
            const SizedBox(height: 30),

            // GRAFİK ALANI
            Container(
              height: 300,
              padding: const EdgeInsets.only(right: 20, top: 20, bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0x0DFFFFFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: _buildTitles(),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true, // Çizgiyi kavisli yapar (RPG ruhuna uygun)
                      color: Colors.blueAccent,
                      barWidth: 4,
                      dotData: const FlDotData(show: true), // Veri noktalarını göster
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blueAccent.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Görevleri tamamladıkça grafik yükselecektir!",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Alt kısımdaki gün isimlerini (Pzt, Sal...) ayarlayan yardımcı fonksiyon
  FlTitlesData _buildTitles() {
    return FlTitlesData(
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
            if (value >= 0 && value < days.length) {
              return Text(
                  days[value.toInt()],
                  style: const TextStyle(color: Colors.grey, fontSize: 12)
              );
            }
            return const Text("");
          },
        ),
      ),
    );
  }
}