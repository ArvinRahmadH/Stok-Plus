import 'package:cloud_firestore/cloud_firestore.dart';

class ProductService {
  final CollectionReference products =
  FirebaseFirestore.instance.collection('products');

  Future<void> addProduct(String name, int stock, double price, String barcode) {
    return products.add({
      'name': name,
      'stock': stock,
      'price': price,
      'barcode': barcode,
      'created_at': Timestamp.now(),
    });
  }

  Future<void> updateProduct(String id, String name, int stock, double price, String barcode) {
    return products.doc(id).update({
      'name': name,
      'stock': stock,
      'price': price,
      'barcode': barcode,
    });
  }

  Future<void> addTransaction(String productId, int qty) async {
    await FirebaseFirestore.instance.collection('transactions').add({
      'productId': productId,
      'quantity': qty,
      'date': Timestamp.now(),
    });

    // 🔥 Kurangi stok otomatis
    var productRef = products.doc(productId);

    FirebaseFirestore.instance.runTransaction((transaction) async {
      var snapshot = await transaction.get(productRef);

      int currentStock = snapshot['stock'];
      transaction.update(productRef, {
        'stock': currentStock - qty,
      });
    });
  }

  Future<QuerySnapshot> getProductByBarcode(String code) {
    return FirebaseFirestore.instance
        .collection('products')
        .where('barcode', isEqualTo: code)
        .get();
  }

  Stream<QuerySnapshot> getTransactions(String productId) {
    return FirebaseFirestore.instance
        .collection('transactions')
        .where('productId', isEqualTo: productId)
        .snapshots();
  }

  Stream<QuerySnapshot> getProducts() {
    return products.snapshots();
  }

  Future<void> deleteProduct(String id) {
    return products.doc(id).delete();
  }
}