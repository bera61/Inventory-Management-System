import 'package:flutter/material.dart';
import 'product_model.dart';
import 'database_helper.dart';

class ProductDialog extends StatefulWidget {
  final Product? product; // Düzenleme için dolu gelir, ekleme için null
  final String? initialBarcode; // Arama yapıp bulamayınca barkodu buraya paslayacağız
  final Function onSave; // İşlem bitince listeyi yenilemek için

  const ProductDialog({Key? key, this.product, this.initialBarcode, required this.onSave}) : super(key: key);

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _barcodeController;
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _unitPriceController;
  late TextEditingController _taxRateController;
  late TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    // Verileri doldur (Varsa)
    _barcodeController = TextEditingController(text: widget.product?.barcodeNo ?? widget.initialBarcode ?? '');
    _nameController = TextEditingController(text: widget.product?.productName ?? '');
    _categoryController = TextEditingController(text: widget.product?.category ?? '');
    _unitPriceController = TextEditingController(text: widget.product?.unitPrice.toString() ?? '');
    _taxRateController = TextEditingController(text: widget.product?.taxRate.toString() ?? '');
    _stockController = TextEditingController(text: widget.product?.stockInfo?.toString() ?? '');
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      try {
        final double uPrice = double.parse(_unitPriceController.text);
        final int tax = int.parse(_taxRateController.text);
        final double finalPrice = uPrice + (uPrice * tax / 100); // Fiyat Hesaplama

        final product = Product(
          barcodeNo: _barcodeController.text,
          productName: _nameController.text,
          category: _categoryController.text,
          unitPrice: uPrice,
          taxRate: tax,
          price: finalPrice,
          stockInfo: _stockController.text.isEmpty ? null : int.parse(_stockController.text),
        );

        if (widget.product == null) {
          // Ekleme
          await DatabaseHelper.instance.createProduct(product);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ürün Eklendi")));
        } else {
          // Güncelleme
          await DatabaseHelper.instance.updateProduct(product);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ürün Güncellendi")));
        }

        widget.onSave(); // Listeyi yenile
        Navigator.of(context).pop(); // Pencereyi kapat
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: Barkod zaten var olabilir!")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _barcodeController,
                decoration: InputDecoration(labelText: 'Barkod No'),
                enabled: widget.product == null, // Düzenlerken barkod değişmez
                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
              ),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Ürün Adı'),
                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
              ),
              TextFormField(
                controller: _categoryController,
                decoration: InputDecoration(labelText: 'Kategori'),
                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
              ),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    controller: _unitPriceController,
                    decoration: InputDecoration(labelText: 'Birim Fiyat'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                  )),
                  SizedBox(width: 10),
                  Expanded(child: TextFormField(
                    controller: _taxRateController,
                    decoration: InputDecoration(labelText: 'Vergi %'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                  )),
                ],
              ),
              TextFormField(
                controller: _stockController,
                decoration: InputDecoration(labelText: 'Stok (Opsiyonel)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text("İptal")),
        ElevatedButton(onPressed: _save, child: Text("Kaydet")),
      ],
    );
  }
}