import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'product_model.dart';
import 'product_dialog.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshProductList();
  }

  // Veritabanından tüm ürünleri çek
  Future<void> _refreshProductList() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllProducts();
    setState(() {
      _products = data;
      _isLoading = false;
    });
  }

  // Arama Fonksiyonu
  Future<void> _handleSearch() async {
    final barcode = _searchController.text.trim();
    if (barcode.isEmpty) {
      _refreshProductList(); // Boşsa hepsini göster
      return;
    }

    final product = await DatabaseHelper.instance.getProductByBarcode(barcode);

    if (product != null) {
      // Ürün bulunduysa sadece onu göster
      setState(() {
        _products = [product];
      });
    } else {
      // Ürün bulunamadıysa sor
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Ürün Bulunamadı"),
          content: Text("Bu barkodla kayıtlı ürün yok. Eklemek ister misiniz?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Hayır"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Dialogu kapat
                // Ekleme formunu aç ve barkodu gönder
                showDialog(
                  context: context,
                  builder: (_) => ProductDialog(
                    initialBarcode: barcode,
                    onSave: _refreshProductList,
                  ),
                );
              },
              child: Text("Evet, Ekle"),
            ),
          ],
        ),
      );
    }
  }

  // Silme Onayı
  void _confirmDelete(String barcode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Silme Onayı"),
        content: Text("Bu ürünü silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("İptal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DatabaseHelper.instance.deleteProduct(barcode);
              Navigator.pop(context);
              _refreshProductList();
            },
            child: Text("Sil"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Stok Takip Sistemi")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- ARAMA KISMI ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: "Barkod Ara",
                      border: OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _refreshProductList();
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _handleSearch,
                  style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16)),
                  child: Icon(Icons.search),
                ),
              ],
            ),
            SizedBox(height: 20),

            // --- LİSTE / GRID KISMI ---
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _products.isEmpty
                  ? Center(child: Text("Ürün yok."))
                  : GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Yan yana 2 ürün
                  childAspectRatio: 0.75, // Kartın boy/en oranı
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(product.productName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text("Kat: ${product.category}", style: TextStyle(color: Colors.grey)),
                          Spacer(),
                          Text("Birim: ${product.unitPrice} ₺"),
                          Text("Vergi: %${product.taxRate}"),
                          Divider(),
                          Text("SON FİYAT: ${product.price.toStringAsFixed(2)} ₺", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          Text("Stok: ${product.stockInfo ?? 0}"),
                          Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => ProductDialog(
                                      product: product,
                                      onSave: _refreshProductList,
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _confirmDelete(product.barcodeNo),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => ProductDialog(onSave: _refreshProductList),
          );
        },
      ),
    );
  }
}