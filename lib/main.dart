import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:smart_stok/scan_page.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smart_stok/splash_screen.dart';

import 'product_service.dart';
import 'sales_chart_page.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.init();

  // 🔥 FIRESTORE OFFLINE MODE
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Inventory',
      theme: ThemeData(
        primaryColor: const Color(0xFF1A5F7A),
        colorScheme: ColorScheme.light(
          primary: const Color(0xFF1A5F7A),
          secondary: const Color(0xFF2B9BB7),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1A5F7A),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF1A5F7A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          color: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A5F7A), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A5F7A),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1A5F7A),
            side: const BorderSide(color: Color(0xFF1A5F7A)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({Key? key}) : super(key: key);

  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController barcodeController = TextEditingController();

  final ProductService service = ProductService();

  String? selectedId;
  bool isOnline = true;
  int _selectedTab = 0;

  late StreamSubscription<List<ConnectivityResult>> connectivitySubscription;
  Set<String> notifiedProducts = {};

  String _selectedFilter = "7 Hari";
  final List<String> _filterOptions = ["Hari Ini", "7 Hari", "30 Hari", "Bulan Ini"];
  Map<String, bool> useWindowMode = {};

  @override
  void initState() {
    super.initState();
    connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      setState(() {
        isOnline = !result.contains(ConnectivityResult.none);
      });
    });
  }

  @override
  void dispose() {
    connectivitySubscription.cancel();
    nameController.dispose();
    stockController.dispose();
    priceController.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  int hitungHariHabis(int stok, int rataPenjualan) {
    if (rataPenjualan == 0) return 999;
    return (stok / rataPenjualan).floor();
  }

  double hitungRataPerHariReal(List<QueryDocumentSnapshot> transaksi, {required bool useWindow}) {
    if (transaksi.isEmpty) return 0;

    if (useWindow) {
      DateTime now = DateTime.now();
      DateTime sevenDaysAgo = now.subtract(const Duration(days: 7));
      int total = 0;
      for (var tx in transaksi) {
        DateTime txDate = (tx['date'] as Timestamp).toDate();
        if (txDate.isAfter(sevenDaysAgo)) {
          total += (tx['quantity'] as int);
        }
      }
      return total / 7;
    } else {
      transaksi.sort((a, b) => (a['date'] as Timestamp).compareTo(b['date'] as Timestamp));
      DateTime firstDate = (transaksi.first['date'] as Timestamp).toDate();
      DateTime lastDate = (transaksi.last['date'] as Timestamp).toDate();
      int totalHari = lastDate.difference(firstDate).inDays + 1;
      int total = transaksi.fold(0, (sum, item) => sum + (item['quantity'] as int));
      return totalHari == 0 ? 0 : total / totalHari;
    }
  }

  int getTotalTerjual(List<QueryDocumentSnapshot> transaksi, {required bool useWindow}) {
    if (transaksi.isEmpty) return 0;
    if (useWindow) {
      DateTime now = DateTime.now();
      DateTime sevenDaysAgo = now.subtract(const Duration(days: 7));
      int total = 0;
      for (var tx in transaksi) {
        DateTime txDate = (tx['date'] as Timestamp).toDate();
        if (txDate.isAfter(sevenDaysAgo)) {
          total += (tx['quantity'] as int);
        }
      }
      return total;
    } else {
      return transaksi.fold(0, (sum, item) => sum + (item['quantity'] as int));
    }
  }

  int getPeriodDays(List<QueryDocumentSnapshot> transaksi, {required bool useWindow}) {
    if (transaksi.isEmpty) return 0;
    if (useWindow) {
      return 7;
    } else {
      transaksi.sort((a, b) => (a['date'] as Timestamp).compareTo(b['date'] as Timestamp));
      DateTime firstDate = (transaksi.first['date'] as Timestamp).toDate();
      DateTime lastDate = (transaksi.last['date'] as Timestamp).toDate();
      return lastDate.difference(firstDate).inDays + 1;
    }
  }

  void resetForm() {
    nameController.clear();
    stockController.clear();
    priceController.clear();
    barcodeController.clear();
    selectedId = null;
    setState(() {});
  }

  void _onScanPressed(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScanPage(
          onScan: (code) async {
            var result = await service.getProductByBarcode(code);
            if (result.docs.isNotEmpty) {
              var item = result.docs.first;
              await service.addTransaction(item.id, 1);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Terjual 1: ${item['name']}"), backgroundColor: Colors.green),
                );
              }
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Produk tidak ditemukan"), backgroundColor: Colors.red),
                );
              }
            }
          },
        ),
      ),
    );
  }

  String _formatDate(Timestamp timestamp) {
    DateTime date = timestamp.toDate();
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  Future<List<Map<String, dynamic>>> _getTopProducts() async {
    QuerySnapshot transactionsSnapshot = await FirebaseFirestore.instance.collection('transactions').get();
    Map<String, int> productSales = {};
    for (var doc in transactionsSnapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      String productId = data['productId'];
      int quantity = data['quantity'] as int;
      productSales[productId] = (productSales[productId] ?? 0) + quantity;
    }
    var sortedEntries = productSales.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    List<Map<String, dynamic>> topProducts = [];
    for (var i = 0; i < sortedEntries.length && i < 5; i++) {
      var entry = sortedEntries[i];
      var productDoc = await FirebaseFirestore.instance.collection('products').doc(entry.key).get();
      if (productDoc.exists) {
        var productData = productDoc.data() as Map<String, dynamic>;
        topProducts.add({
          'id': entry.key,
          'name': productData['name'],
          'total_sales': entry.value,
          'stock': productData['stock'],
        });
      }
    }
    return topProducts;
  }

  Future<Map<String, int>> _getDailySalesWithFilter() async {
    DateTime now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;
    int daysToShow = 7;

    switch (_selectedFilter) {
      case "Hari Ini":
        startDate = DateTime(now.year, now.month, now.day);
        endDate = startDate.add(const Duration(days: 1));
        daysToShow = 1;
        break;
      case "7 Hari":
        startDate = now.subtract(const Duration(days: 7));
        daysToShow = 7;
        break;
      case "30 Hari":
        startDate = now.subtract(const Duration(days: 30));
        daysToShow = 30;
        break;
      case "Bulan Ini":
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        daysToShow = endDate.day;
        break;
      default:
        startDate = now.subtract(const Duration(days: 7));
        daysToShow = 7;
    }

    QuerySnapshot transactionsSnapshot = await FirebaseFirestore.instance
        .collection('transactions')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .get();

    Map<String, int> dailySales = {};

    if (_selectedFilter == "Hari Ini") {
      dailySales["${startDate.day}/${startDate.month}"] = 0;
    } else if (_selectedFilter == "Bulan Ini") {
      for (int i = 1; i <= daysToShow; i++) {
        dailySales["$i/${now.month}"] = 0;
      }
    } else {
      for (int i = 0; i < daysToShow; i++) {
        DateTime date = endDate.subtract(Duration(days: daysToShow - 1 - i));
        dailySales["${date.day}/${date.month}"] = 0;
      }
    }

    for (var doc in transactionsSnapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      DateTime date = (data['date'] as Timestamp).toDate();
      String key = "${date.day}/${date.month}";
      if (dailySales.containsKey(key)) {
        dailySales[key] = dailySales[key]! + (data['quantity'] as int);
      }
    }
    return dailySales;
  }

  Widget _buildHomeTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: service.getProducts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var data = snapshot.data!.docs;
        int totalProduk = data.length;
        int totalStok = data.fold(0, (sum, item) => sum + (item['stock'] as int));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isOnline ? const Color(0xFF1A5F7A) : const Color(0xFFE74C3C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(isOnline ? Icons.wifi : Icons.wifi_off, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isOnline ? "Online" : "Offline", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(isOnline ? "Tersinkronisasi Cloud " : "Mode offline aktif", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text("Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A5F7A))),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatCard(Icons.inventory, "Total Produk", totalProduk.toString(), const Color(0xFF1A5F7A)),
                  const SizedBox(width: 12),
                  _buildStatCard(Icons.store, "Total Stok", totalStok.toString(), const Color(0xFF2B9BB7)),
                ],
              ),
              const SizedBox(height: 24),
              Text("Aksi Cepat", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A5F7A))),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildQuickButton(Icons.add, "Tambah Produk", () { resetForm(); setState(() => _selectedTab = 1); })),
                  const SizedBox(width: 12),
                  Expanded(child: _buildQuickButton(Icons.qr_code_scanner, "Scan Barcode", () => _onScanPressed(context), purple: true)),
                ],
              ),
              const SizedBox(height: 24),
              _buildTopProducts(),
              const SizedBox(height: 24),
              _buildSalesChart(),
              const SizedBox(height: 24),
              _buildTransactionHistory(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickButton(IconData icon, String label, VoidCallback onTap, {bool purple = false}) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: purple ? const Color(0xFF8B5CF6) : const Color(0xFF1A5F7A),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildTopProducts() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getTopProducts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
        var topProducts = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(Icons.emoji_events, color: Colors.amber, size: 20), const SizedBox(width: 8), Text("Produk Terlaris", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A5F7A)))]),
            const SizedBox(height: 12),
            ...topProducts.map((p) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)), child: Center(child: Text("${topProducts.indexOf(p) + 1}", style: const TextStyle(fontWeight: FontWeight.bold)))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(p['name'], style: const TextStyle(fontWeight: FontWeight.w500))),
                  Text("${p['total_sales']} pcs", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A5F7A))),
                ],
              ),
            )),
          ],
        );
      },
    );
  }

  Widget _buildSalesChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [Icon(Icons.bar_chart, color: const Color(0xFF1A5F7A)), const SizedBox(width: 8), Text("Grafik Penjualan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A5F7A)))]),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
              child: DropdownButton<String>(
                value: _selectedFilter,
                icon: Icon(Icons.filter_list, color: const Color(0xFF1A5F7A)),
                underline: const SizedBox(),
                items: _filterOptions.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                onChanged: (v) => setState(() => _selectedFilter = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<Map<String, int>>(
          future: _getDailySalesWithFilter(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())));
            var dailySales = snapshot.data!;
            if (dailySales.values.every((v) => v == 0)) return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: Text("Tidak ada data penjualan"))));
            List<String> days = dailySales.keys.toList();
            List<int> sales = dailySales.values.toList();
            int maxSales = sales.reduce((a, b) => a > b ? a : b);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 200,
                  child: BarChart(BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (maxSales + 2).toDouble(),
                    barGroups: List.generate(days.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: sales[i].toDouble(), color: const Color(0xFF1A5F7A), width: 20, borderRadius: BorderRadius.circular(4))])),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) => Text(days[v.toInt()], style: const TextStyle(fontSize: 10)), reservedSize: 30)),
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10)), reservedSize: 30)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                  )),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTransactionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Riwayat Transaksi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A5F7A))), TextButton(onPressed: () => setState(() {}), child: const Text("Refresh"))]),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('transactions').orderBy('date', descending: true).limit(10).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())));
            var transactions = snapshot.data!.docs;
            if (transactions.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: Text("Belum ada transaksi"))));
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length,
              itemBuilder: (context, i) {
                var t = transactions[i];
                var data = t.data() as Map<String, dynamic>;
                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance.collection('products').doc(data['productId']).get(),
                  builder: (context, ps) {
                    String name = 'Produk Dihapus';
                    if (ps.hasData && ps.data!.exists) {
                      var productData = ps.data!.data() as Map<String, dynamic>?;
                      if (productData != null && productData.containsKey('name')) {
                        name = productData['name'];
                      }
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                            backgroundColor: const Color(0xFF1A5F7A).withOpacity(0.1),
                            child: Icon(Icons.shopping_cart, size: 16, color: name == 'Produk Dihapus' ? Colors.grey : const Color(0xFF1A5F7A))
                        ),
                        title: Text(name, style: TextStyle(fontWeight: FontWeight.w500, color: name == 'Produk Dihapus' ? Colors.grey : null)),
                        subtitle: Text(_formatDate(data['date'] as Timestamp)),
                        trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFF1A5F7A).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                            child: Text("-${data['quantity']} pcs", style: const TextStyle(color: Color(0xFF1A5F7A), fontWeight: FontWeight.bold))
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildFormTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(selectedId == null ? "Tambah Produk" : "Edit Produk", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A5F7A))),
              const SizedBox(height: 8),
              Text(selectedId == null ? "Isi informasi produk baru" : "Ubah informasi produk", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Produk", prefixIcon: Icon(Icons.label_outline))),
              const SizedBox(height: 16),
              TextField(controller: stockController, decoration: const InputDecoration(labelText: "Stok", prefixIcon: Icon(Icons.inventory_2_outlined)), keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: "Harga", prefixIcon: Icon(Icons.attach_money)), keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              TextField(controller: barcodeController, decoration: InputDecoration(labelText: "Barcode", prefixIcon: const Icon(Icons.qr_code), suffixIcon: IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: () => _onScanPressed(context)))),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.isEmpty || stockController.text.isEmpty || priceController.text.isEmpty || barcodeController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Semua field harus diisi"), backgroundColor: Colors.red));
                          return;
                        }
                        if (selectedId == null) {
                          service.addProduct(nameController.text, int.tryParse(stockController.text) ?? 0, double.tryParse(priceController.text) ?? 0, barcodeController.text);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produk berhasil ditambahkan"), backgroundColor: Colors.green));
                        } else {
                          service.updateProduct(selectedId!, nameController.text, int.tryParse(stockController.text) ?? 0, double.tryParse(priceController.text) ?? 0, barcodeController.text);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produk berhasil diupdate"), backgroundColor: Colors.blue));
                        }
                        resetForm();
                        setState(() => _selectedTab = 2);
                      },
                      child: Text(selectedId == null ? "Tambah Produk" : "Update Produk"),
                    ),
                  ),
                  if (selectedId != null) ...[
                    const SizedBox(width: 12),
                    OutlinedButton(onPressed: resetForm, child: const Text("Batal")),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: service.getProducts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var data = snapshot.data!.docs;
        if (data.isEmpty) {
          return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inventory, size: 64, color: Colors.grey), SizedBox(height: 16), Text("Belum ada produk")]));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (context, index) {
            var item = data[index];
            var itemData = item.data() as Map<String, dynamic>;
            var stok = itemData['stock'] as int;
            var name = itemData['name'] as String;
            var price = itemData['price'];
            var barcode = itemData.containsKey('barcode') ? itemData['barcode'] : '-';
            if (!useWindowMode.containsKey(item.id)) useWindowMode[item.id] = false;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFF1A5F7A).withOpacity(0.1), child: Icon(Icons.inventory, color: const Color(0xFF1A5F7A))),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text("Stok: $stok"),
                trailing: IconButton(icon: const Icon(Icons.add_shopping_cart, color: Color(0xFF1A5F7A)), onPressed: () { service.addTransaction(item.id, 1); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Terjual 1: $name"), backgroundColor: Colors.green, duration: const Duration(seconds: 1))); }),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: service.getTransactions(item.id),
                      builder: (context, stx) {
                        if (!stx.hasData) return const SizedBox.shrink();
                        var transaksi = stx.data!.docs;
                        if (transaksi.isEmpty) return const Text("Belum ada penjualan");
                        bool useWindow = useWindowMode[item.id] ?? false;
                        double rata = hitungRataPerHariReal(transaksi, useWindow: useWindow);
                        int totalTerjual = getTotalTerjual(transaksi, useWindow: useWindow);
                        int periode = getPeriodDays(transaksi, useWindow: useWindow);
                        int hari = hitungHariHabis(stok, rata.toInt());
                        if (hari <= 3 && !notifiedProducts.contains(item.id)) { NotificationService.showNotification("Stok Kritis!", "$name akan habis dalam $hari hari"); notifiedProducts.add(item.id); }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              children: [
                                const Text("Mode:", style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(20)),
                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    _buildModeOption("Akumulasi", !useWindow, () => setState(() => useWindowMode[item.id] = false)),
                                    _buildModeOption("Akumulasi 7 Hari", useWindow, () => setState(() => useWindowMode[item.id] = true)),
                                  ]),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: hari <= 3 ? Colors.red.shade100 : hari <= 7 ? Colors.orange.shade100 : Colors.green.shade100, borderRadius: BorderRadius.circular(12)), child: Text(hari <= 3 ? "🔥 Stok Kritis" : hari <= 7 ? "⚠️ Hampir Habis" : "✅ Stok Aman", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: hari <= 3 ? Colors.red.shade800 : hari <= 7 ? Colors.orange.shade800 : Colors.green.shade800))),
                            const SizedBox(height: 8),
                            Wrap(spacing: 16, runSpacing: 8, children: [
                              Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.trending_up, size: 14, color: Colors.grey), const SizedBox(width: 4), Text("${rata.toStringAsFixed(1)}/hari", style: const TextStyle(fontSize: 13))]),
                              Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_shopping_cart, size: 14, color: Colors.grey), const SizedBox(width: 4), Text("$totalTerjual pcs", style: const TextStyle(fontSize: 13))]),
                              Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.calendar_today, size: 14, color: Colors.grey), const SizedBox(width: 4), Text("$periode hari", style: const TextStyle(fontSize: 13))]),
                            ]),
                            const SizedBox(height: 4),
                            Text("Prediksi habis: ${hari >= 999 ? 'Tidak terbatas' : '$hari hari lagi'}", style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                            const SizedBox(height: 16),
                            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.attach_money, color: Color(0xFF1A5F7A)), title: const Text("Harga"), trailing: Text("Rp $price", style: const TextStyle(fontWeight: FontWeight.bold))),
                            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.qr_code, color: Color(0xFF1A5F7A)), title: const Text("Barcode"), trailing: Text(barcode)),
                            const SizedBox(height: 8),
                            Wrap(spacing: 8, runSpacing: 8, children: [
                              SizedBox(width: (MediaQuery.of(context).size.width - 48) / 3 - 8, child: OutlinedButton.icon(onPressed: () { setState(() { nameController.text = name; stockController.text = stok.toString(); priceController.text = price.toString(); barcodeController.text = barcode != '-' ? barcode : ''; selectedId = item.id; _selectedTab = 1; }); }, icon: const Icon(Icons.edit, size: 16), label: const Text("Edit"))),
                              SizedBox(width: (MediaQuery.of(context).size.width - 48) / 3 - 8, child: OutlinedButton.icon(onPressed: () { showDialog(context: context, builder: (BuildContext dialogContext) => AlertDialog(title: const Text("Hapus Produk"), content: Text("Hapus $name?"), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Batal")), TextButton(onPressed: () async { await service.deleteProduct(item.id); if (mounted) { Navigator.pop(dialogContext); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produk berhasil dihapus"), backgroundColor: Colors.red)); } }, child: const Text("Hapus", style: TextStyle(color: Colors.red)))])); }, icon: const Icon(Icons.delete, size: 16), label: const Text("Hapus"), style: OutlinedButton.styleFrom(foregroundColor: Colors.red))),
                              SizedBox(width: (MediaQuery.of(context).size.width - 48) / 3 - 8, child: OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (BuildContext context) => SalesChartPage(productId: item.id, productName: name))), icon: const Icon(Icons.show_chart, size: 16), label: const Text("Grafik"))),
                            ]),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModeOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: isSelected ? const Color(0xFF1A5F7A) : Colors.transparent, borderRadius: BorderRadius.circular(20)), child: Text(label, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.grey))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text("Stok Plus"), actions: [IconButton(icon: const Icon(Icons.qr_code_scanner), onPressed: () => _onScanPressed(context))]),
      body: IndexedStack(index: _selectedTab, children: [_buildHomeTab(), _buildFormTab(), _buildProductsTab()]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))]),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (i) { if (i == 1 && selectedId != null) resetForm(); setState(() => _selectedTab = i); },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF1A5F7A),
          unselectedItemColor: Colors.grey,
          items: const [BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Home"), BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Form"), BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Produk")],
        ),
      ),
      floatingActionButton: _selectedTab == 2 ? FloatingActionButton(onPressed: () => _onScanPressed(context), child: const Icon(Icons.qr_code_scanner), backgroundColor: const Color(0xFF8B5CF6)) : null,
    );
  }
}