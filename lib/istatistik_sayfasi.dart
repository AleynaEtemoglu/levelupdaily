import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:levelupdaily/theme_provider.dart';
import 'package:provider/provider.dart';
import 'database_helper.dart';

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
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    final veriler = await DatabaseHelper.instance.haftalikVeriGetir();
    int bugunIndex = DateTime.now().weekday - 1;
    List<FlSpot> tempSpots = [];

    if (veriler.isEmpty) {
      tempSpots.add(FlSpot(bugunIndex.toDouble(), 0));
    } else {
      double sonXP = double.parse(veriler.last['xp'].toString());
      tempSpots.add(FlSpot(bugunIndex.toDouble(), sonXP));
    }

    setState(() {
      spots = tempSpots;
      yukleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Merkezi temayı dinleyen ajanımız
    final themeProvider = Provider.of<ThemeProvider>(context);

    // Temaya göre renk ayarları
    Color arkaPlanRengi = themeProvider.isDarkMode ? const Color(0xFF121212) : Colors.grey[100]!;
    Color yaziRengi = themeProvider.isDarkMode ? Colors.white : Colors.black87;
    // Grafiğin arkasındaki kutunun rengini de dinamik yapıyoruz
    Color kartRengi = themeProvider.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: arkaPlanRengi,
      appBar: AppBar(
        title: Text("İstatistikler", style: TextStyle(color: yaziRengi)),
        backgroundColor: themeProvider.isDarkMode ? Colors.transparent : Colors.blueAccent,
        elevation: 0,
        iconTheme: IconThemeData(color: yaziRengi),
      ),
      body: yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Haftalık Performans (XP)",
              style: TextStyle(color: yaziRengi, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // GRAFİK ALANI
            Container(
              height: 300,
              padding: const EdgeInsets.only(right: 20, top: 20, bottom: 10),
              decoration: BoxDecoration(
                color: kartRengi, // Dinamik kart rengi
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  if (!themeProvider.isDarkMode) // Beyaz modda şık bir gölge
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, spreadRadius: 2)
                ],
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  // Başlık fonksiyonuna temayı gönderiyoruz
                  titlesData: _buildTitles(themeProvider),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 4,
                      dotData: const FlDotData(show: true),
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

  // Alt kısımdaki gün isimlerini temaya göre renklendiren fonksiyon
  FlTitlesData _buildTitles(ThemeProvider themeProvider) {
    return FlTitlesData(
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) {
            const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
            if (value >= 0 && value < days.length) {
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                    days[value.toInt()],
                    style: TextStyle(
                      // Gün isimleri artık temaya göre renk değiştiriyor
                      color: themeProvider.isDarkMode ? Colors.grey : Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    )
                ),
              );
            }
            return const Text("");
          },
        ),
      ),
    );
  }
}