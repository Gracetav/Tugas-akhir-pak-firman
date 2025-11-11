import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      home: const CurrencyConverterPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final TextEditingController _amountController = TextEditingController(text: '1');
  Map<String, String> _symbols = {};
  bool _loadingSymbols = true;
  bool _converting = false;
  String? _from = 'USD';
  String? _to = 'IDR';
  String _result = '';


  @override
  void initState() {
    super.initState();
    _fetchSymbols();
  }

  Future<void> _fetchSymbols() async {
    setState(() => _loadingSymbols = true);
    try {
      final symbols = await ApiService.getSymbols();
      // If the API returned nothing, fall back to a small default set so the
      // UI can still render and the user can test conversions.
      // larger fallback list so UI shows many currencies if API fails
      final fallback = <String, String>{
        'USD': 'United States Dollar',
        'IDR': 'Indonesian Rupiah',
        'EUR': 'Euro',
        'JPY': 'Japanese Yen',
        'GBP': 'British Pound',
        'AUD': 'Australian Dollar',
        'CAD': 'Canadian Dollar',
        'CHF': 'Swiss Franc',
        'CNY': 'Chinese Yuan',
        'HKD': 'Hong Kong Dollar',
        'SGD': 'Singapore Dollar',
        'MYR': 'Malaysian Ringgit',
        'THB': 'Thai Baht',
        'KRW': 'South Korean Won',
        'VND': 'Vietnamese Dong',
        'PHP': 'Philippine Peso',
        'NZD': 'New Zealand Dollar',
        'SEK': 'Swedish Krona',
        'NOK': 'Norwegian Krone',
      };

      setState(() {
        _symbols = symbols.isNotEmpty ? symbols : fallback;
        if (_symbols.isNotEmpty) {
          _from = _symbols.containsKey('USD') ? 'USD' : _symbols.keys.first;
          // pick a different default for _to if possible
          if (_symbols.length > 1) {
            _to = _symbols.containsKey('IDR')
                ? 'IDR'
                : _symbols.keys.firstWhere((k) => k != _from, orElse: () => _symbols.keys.first);
          } else {
            _to = _from;
          }
        } else {
          // extremely unlikely because of fallback, but safe-guard
          _from = 'USD';
          _to = 'IDR';
        }
      });
    } catch (e) {
      // keep symbols empty on error
      debugPrint('Error fetching symbols: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memuat daftar mata uang')));
      }
    } finally {
      setState(() => _loadingSymbols = false);
    }
  }

  Future<void> _convert() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) return;
    final amount = double.tryParse(amountText.replaceAll(',', '.')) ?? 0;
    if (amount <= 0) return;
    if (_from == null || _to == null) return;

    setState(() {
      _converting = true;
      _result = '';
    });

    try {
      final converted = await ApiService.convert(_from!, _to!, amount);
      setState(() {
        _result = _formatNumber(converted);
      });
    } catch (e) {
      debugPrint('Convert error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal konversi. Periksa koneksi.')));
      }
    } finally {
      setState(() => _converting = false);
    }
  }

  String _formatNumber(double value) {
    // Use Indonesian locale formatting: thousand separator '.' and decimal ','
    final fmt = NumberFormat.currency(locale: 'id', symbol: '', decimalDigits: 4);
    return fmt.format(value).trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Converter'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.indigo.shade700, Colors.indigo.shade400]),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Text('A', style: GoogleFonts.poppins(fontSize: 28, color: Colors.white)),
                    ),
                    const SizedBox(height: 12),
                    Text('Nama: afrizal', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Kelas: XII-RPL-2', style: GoogleFonts.poppins(color: Colors.white70)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang'),
                onTap: () {},
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Made with ❤️', textAlign: TextAlign.center, style: GoogleFonts.poppins()),
              )
            ],
          ),
        ),
      ),
      body: _loadingSymbols
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Background image (user must add assets/images/bg.jpg)
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/bg.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: Colors.grey.shade200),
                      ),
                    ),
                    // semi-transparent overlay for readability
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.25),
                      ),
                    ),
                    SingleChildScrollView(  
                      padding: EdgeInsets.zero,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),
                            // Main card with responsive padding
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: constraints.maxWidth < 600 ? 8.0 : 12.0),
                              child: Card(
                                elevation: 6,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text('Konverter Mata Uang', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 12),
                                      // Responsive row for dropdowns
                                      constraints.maxWidth < 600
                                          ? Column(
                                              children: [
                                                DropdownButtonFormField<String>(
                                                  initialValue: _from,
                                                  decoration: const InputDecoration(labelText: 'Dari'),
                                                  items: _symbols.keys
                                                      .map((c) => DropdownMenuItem(value: c, child: Text('$c — ${_symbols[c] ?? ''}')))
                                                      .toList(),
                                                  onChanged: (v) => setState(() => _from = v),
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: IconButton(
                                                        tooltip: 'Tukar',
                                                        onPressed: () {
                                                          setState(() {
                                                            final tmp = _from;
                                                            _from = _to;
                                                            _to = tmp;
                                                          });
                                                        },
                                                        icon: const Icon(Icons.swap_horiz),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                DropdownButtonFormField<String>(
                                                  initialValue: _to,
                                                  decoration: const InputDecoration(labelText: 'Ke'),
                                                  items: _symbols.keys
                                                      .map((c) => DropdownMenuItem(value: c, child: Text('$c — ${_symbols[c] ?? ''}')))
                                                      .toList(),
                                                  onChanged: (v) => setState(() => _to = v),
                                                ),
                                              ],
                                            )
                                          : Row(
                                              children: [
                                                Expanded(
                                                  child: DropdownButtonFormField<String>(
                                                    initialValue: _from,
                                                    decoration: const InputDecoration(labelText: 'Dari'),
                                                    items: _symbols.keys
                                                        .map((c) => DropdownMenuItem(value: c, child: Text('$c — ${_symbols[c] ?? ''}')))
                                                        .toList(),
                                                    onChanged: (v) => setState(() => _from = v),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                IconButton(
                                                  tooltip: 'Tukar',
                                                  onPressed: () {
                                                    setState(() {
                                                      final tmp = _from;
                                                      _from = _to;
                                                      _to = tmp;
                                                    });
                                                  },
                                                  icon: const Icon(Icons.swap_horiz),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: DropdownButtonFormField<String>(
                                                    initialValue: _to,
                                                    decoration: const InputDecoration(labelText: 'Ke'),
                                                    items: _symbols.keys
                                                        .map((c) => DropdownMenuItem(value: c, child: Text('$c — ${_symbols[c] ?? ''}')))
                                                        .toList(),
                                                    onChanged: (v) => setState(() => _to = v),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        controller: _amountController,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(labelText: 'Jumlah', prefixIcon: Icon(Icons.numbers)),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton.icon(
                                        onPressed: _converting ? null : _convert,
                                        icon: _converting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.sync_alt),
                                        label: Text(_converting ? 'Mengonversi...' : 'Konversi', style: GoogleFonts.poppins()),
                                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                                      ),
                                      const SizedBox(height: 12),
                                      if (_result.isNotEmpty)
                                        Text('Hasil: $_result $_to', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: constraints.maxWidth < 600 ? 8.0 : 12.0),
                              child: Card(
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('Daftar Mata Uang (sebagian)', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _symbols.keys.take(100).map((c) => Chip(label: Text(c))).toList(),
                                    )
                                  ]),
                                ),
                              ),
                            ),
                            const SizedBox(height: 36),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class ApiService {
  // If you have a Twelve Data API key, set it here. If empty or left as
  // 'YOUR_API_KEY', the code will fall back to exchangerate.host.
  // Get a free API key at https://twelvedata.com/
  static const String twelveDataApiKey = 'dcb8c349bb5b400bbab40f8ab5a96a2d';
  // Get supported symbols
  static Future<Map<String, String>> getSymbols() async {
    final uri = Uri.parse('https://api.exchangerate.host/symbols');
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('Failed to load symbols');
    final data = json.decode(res.body) as Map<String, dynamic>;
    final symbols = <String, String>{};
    if (data['symbols'] is Map) {
      (data['symbols'] as Map<String, dynamic>).forEach((k, v) {
        symbols[k] = v['description'] ?? '';
      });
    }
    return symbols;
  }

  // Convert using the API convert endpoint
  static Future<double> convert(String from, String to, double amount) async {
    // Try Twelve Data using the correct forex /quote endpoint
    try {
      if (twelveDataApiKey.isNotEmpty && twelveDataApiKey != 'YOUR_API_KEY') {
        final symbol = '$from$to';  // No slash for forex pairs in quote endpoint
        final uri = Uri.parse('https://api.twelvedata.com/quote?symbol=$symbol&apikey=$twelveDataApiKey');
        debugPrint('Trying Twelve Data: $uri');
        final res = await http.get(uri).timeout(const Duration(seconds: 10));
        debugPrint('Twelve Data status: ${res.statusCode}');
        if (res.statusCode == 200) {
          final data = json.decode(res.body) as Map<String, dynamic>;
          debugPrint('Twelve Data response: $data');
          // Forex quote response: {"symbol":"EURUSD","price":"1.0950","status":"ok"}
          if (data.containsKey('price') && data['status'] == 'ok') {
            final price = double.tryParse(data['price'].toString());
            if (price != null && price > 0) {
              debugPrint('Twelve Data success: $price * $amount');
              return price * amount;
            }
          }
          if (data['status'] == 'error') {
            throw Exception(data['message'] ?? 'Twelve Data error');
          }
        }
      }
    } catch (e) {
      debugPrint('Twelve Data conversion failed, trying fallback: $e');
    }

    // Fallback 1: exchangerate-api.com (free, no key needed)
    try {
      final uri = Uri.parse('https://api.exchangerate-api.com/v4/latest/$from');
      debugPrint('Trying exchangerate-api: $uri');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        debugPrint('exchangerate-api response: $data');
        if (data['rates'] != null) {
          final rates = data['rates'] as Map<String, dynamic>;
          if (rates.containsKey(to)) {
            final rate = double.tryParse(rates[to].toString()) ?? 0.0;
            if (rate > 0) {
              debugPrint('exchangerate-api success: $rate * $amount');
              return rate * amount;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('exchangerate-api fallback failed: $e');
    }

    // Fallback 2: fixer.io (free tier, no key needed)
    try {
      final uri = Uri.parse('https://api.fixer.io/latest?base=$from&symbols=$to');
      debugPrint('Trying fixer.io: $uri');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        debugPrint('fixer.io response: $data');
        if (data['rates'] != null) {
          final rates = data['rates'] as Map<String, dynamic>;
          if (rates.containsKey(to)) {
            final rate = double.tryParse(rates[to].toString()) ?? 0.0;
            if (rate > 0) {
              debugPrint('fixer.io success: $rate * $amount');
              return rate * amount;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('fixer.io fallback failed: $e');
    }

    throw Exception('All currency conversion APIs failed. Please check your internet and try again.');
  }
}
