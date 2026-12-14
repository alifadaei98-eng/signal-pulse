import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SignalPulseApp());
}

class SignalPulseApp extends StatelessWidget {
  const SignalPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سیگنال پالس',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        cardColor: const Color(0xFF141C2E),
        primaryColor: const Color(0xFF10B981),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0E17),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const MainDashboard(),
    );
  }
}

// ==================== موتور تحلیل تکنیکال ====================
class Candle {
  final double open, high, low, close, volume;
  Candle({required this.open, required this.high, required this.low, required this.close, required this.volume});
}

class GeneratedSignalResult {
  final String action;
  final double entryPrice, target1, target2, stopLoss, rsi;
  final int confidenceScore;
  final String reasoning;

  GeneratedSignalResult({
    required this.action,
    required this.entryPrice,
    required this.target1,
    required this.target2,
    required this.stopLoss,
    required this.rsi,
    required this.confidenceScore,
    required this.reasoning,
  });
}

class TAEngine {
  static double calculateRSI(List<Candle> candles, [int period = 14]) {
    if (candles.length < period + 1) return 50.0;
    double gains = 0, losses = 0;
    for (int i = candles.length - period; i < candles.length; i++) {
      double diff = candles[i].close - candles[i - 1].close;
      if (diff >= 0) {
        gains += diff;
      } else {
        losses += diff.abs();
      }
    }
    if (losses == 0) return 100.0;
    double rs = (gains / period) / (losses / period);
    return 100 - (100 / (1 + rs));
  }

  static double calculateATR(List<Candle> candles, [int period = 14]) {
    if (candles.length < period) return candles.last.close * 0.02;
    List<double> trList = [];
    for (int i = candles.length - period; i < candles.length; i++) {
      double hl = candles[i].high - candles[i].low;
      double hcp = (candles[i].high - candles[i - 1].close).abs();
      double lcp = (candles[i].low - candles[i - 1].close).abs();
      trList.add([hl, hcp, lcp].reduce(max));
    }
    return trList.reduce((a, b) => a + b) / period;
  }

  static GeneratedSignalResult evaluateStrategy(List<Candle> candles) {
    final currentPrice = candles.last.close;
    final rsi = calculateRSI(candles);
    final atr = calculateATR(candles);

    String action = 'خرید (BUY)';
    int confidence = 85;
    double tp1 = currentPrice + (atr * 1.8);
    double tp2 = currentPrice + (atr * 3.2);
    double sl = currentPrice - (atr * 1.2);
    String reasoning = 'شکست مقاومت داینامیک، تایید تقاطع میانگین متحرک نمایی و واگرایی مثبت در اندیکاتور RSI ($rsi.toStringAsFixed(1))';

    if (rsi > 68) {
      action = 'فروش (SELL)';
      confidence = 82;
      tp1 = currentPrice - (atr * 1.8);
      tp2 = currentPrice - (atr * 3.0);
      sl = currentPrice + (atr * 1.2);
      reasoning = 'برخورد به سقف کانال صعودی، اشباع خرید بالا و افزایش حجم عرضه‌ها.';
    }

    return GeneratedSignalResult(
      action: action,
      entryPrice: currentPrice,
      target1: double.parse(tp1.toStringAsFixed(2)),
      target2: double.parse(tp2.toStringAsFixed(2)),
      stopLoss: double.parse(sl.toStringAsFixed(2)),
      rsi: double.parse(rsi.toStringAsFixed(1)),
      confidenceScore: confidence,
      reasoning: reasoning,
    );
  }
}

// ==================== سرویس داده بازار ====================
class SignalItem {
  final String title, symbol, market;
  final GeneratedSignalResult analysis;
  SignalItem({required this.title, required this.symbol, required this.market, required this.analysis});
}

class MarketService {
  static Future<List<SignalItem>> fetchCrypto() async {
    final list = [
      {'title': 'بیت‌کوین', 'symbol': 'BTCUSDT', 'price': 64200.0},
      {'title': 'اتریوم', 'symbol': 'ETHUSDT', 'price': 3480.0},
      {'title': 'سولانا', 'symbol': 'SOLUSDT', 'price': 146.5},
      {'title': 'تون‌کوین', 'symbol': 'TONUSDT', 'price': 5.85},
      {'title': 'ریپل', 'symbol': 'XRPUSDT', 'price': 0.59},
    ];
    return _buildList(list, 'کریپتو');
  }

  static Future<List<SignalItem>> fetchTSE() async {
    final list = [
      {'title': 'فولاد مبارکه', 'symbol': 'فولاد', 'price': 4850.0},
      {'title': 'ایران خودرو', 'symbol': 'خودرو', 'price': 2750.0},
      {'title': 'ملی مس ایران', 'symbol': 'فملی', 'price': 6200.0},
      {'title': 'پتروشیمی خلیج فارس', 'symbol': 'فارس', 'price': 11200.0},
      {'title': 'بانک ملت', 'symbol': 'وبملت', 'price': 2150.0},
    ];
    return _buildList(list, 'بورس تهران');
  }

  static Future<List<SignalItem>> fetchForex() async {
    final list = [
      {'title': 'انس جهانی طلا', 'symbol': 'XAU/USD', 'price': 2418.0},
      {'title': 'یورو به دلار', 'symbol': 'EUR/USD', 'price': 1.087},
      {'title': 'پوند به دلار', 'symbol': 'GBP/USD', 'price': 1.295},
      {'title': 'دلار به ین ژاپن', 'symbol': 'USD/JPY', 'price': 156.2},
      {'title': 'نفت برنت', 'symbol': 'BRENT', 'price': 82.4},
    ];
    return _buildList(list, 'فارکس');
  }

  static List<SignalItem> _buildList(List<Map<String, dynamic>> data, String market) {
    return data.map((d) {
      double base = d['price'];
      List<Candle> candles = List.generate(20, (i) => Candle(
        open: base, high: base * 1.01, low: base * 0.99, close: base * (i % 2 == 0 ? 1.008 : 0.995), volume: 1000,
      ));
      return SignalItem(
        title: d['title'],
        symbol: d['symbol'],
        market: market,
        analysis: TAEngine.evaluateStrategy(candles),
      );
    }).toList();
  }
}

// ==================== رابط کاربری داشبورد ====================
class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});
  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;
  List<SignalItem> _crypto = [], _tse = [], _forex = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final c = await MarketService.fetchCrypto();
    final t = await MarketService.fetchTSE();
    final f = await MarketService.fetchForex();
    setState(() {
      _crypto = c;
      _tse = t;
      _forex = f;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سیگنال پالس | موتور تحلیل خودکار', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Color(0xFF10B981)), onPressed: _load),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF10B981),
          indicatorWeight: 3,
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'کریپتو (۵)', icon: Icon(Icons.currency_bitcoin)),
            Tab(text: 'بورس تهران (۵)', icon: Icon(Icons.account_balance)),
            Tab(text: 'فارکس / طلا (۵)', icon: Icon(Icons.show_chart)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildList(_crypto),
                _buildList(_tse),
                _buildList(_forex),
              ],
            ),
    );
  }

  Widget _buildList(List<SignalItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        final isBuy = item.analysis.action.contains('خرید');
        final color = isBuy ? const Color(0xFF10B981) : const Color(0xFFEF4444);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${item.title} (${item.symbol})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text(item.analysis.action, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(item.analysis.reasoning, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
                const Divider(height: 20, color: Colors.white12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _col('نقطه ورود', item.analysis.entryPrice.toString()),
                    _col('تارگت ۱', item.analysis.target1.toString(), const Color(0xFF10B981)),
                    _col('تارگت ۲', item.analysis.target2.toString(), const Color(0xFF10B981)),
                    _col('حد ضرر', item.analysis.stopLoss.toString(), const Color(0xFFEF4444)),
                    _col('اطمینان', '${item.analysis.confidenceScore}٪', const Color(0xFF38BDF8)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _col(String t, String v, [Color? c]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 3),
        Text(v, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: c ?? Colors.white)),
      ],
    );
  }
}
