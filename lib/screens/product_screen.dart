import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final ApiService _api = ApiService();

  List<Product> _products = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
 void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _products = await _api.getProducts();
    } catch (e) {
      _errorMessage = 'Gagal memuat produk';
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _addProduct() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),

      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 25,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Center(
                  child: Container(
                    width: 60,
                    height: 6,

                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),

                SizedBox(height: 25),

                Text(
                  'Tambah Produk',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 25),

                TextField(
                  controller: nameController,

                  decoration: InputDecoration(
                    labelText: 'Nama Produk',
                    prefixIcon: Icon(Icons.shopping_cart),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,

                  decoration: InputDecoration(
                    labelText: 'Harga',
                    prefixIcon: Icon(Icons.payments),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                TextField(
                  controller: descController,
                  maxLines: 3,

                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    prefixIcon: Icon(Icons.description),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(

                    onPressed: () async {

                      final success = await _api.createProduct(
                        nameController.text,
                        int.tryParse(priceController.text) ?? 0,
                        descController.text,
                      );

                      Navigator.pop(context);

                      if (success) {

                        _loadProducts();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Produk berhasil ditambahkan'),
                          ),
                        );

                      } else {

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal menambahkan produk'),
                          ),
                        );
                      }
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2563EB),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: Text(
                      'Simpan Produk',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteProduct(int id) async {

    final success = await _api.deleteProduct(id);

    if (success) {

      _loadProducts();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk berhasil dihapus'),
        ),
      );
    }
  }

  Future<void> _submitTask() async {

    final githubController = TextEditingController();

    await showDialog(
      context: context,

      builder: (context) => AlertDialog(

        title: Text('Submit Tugas'),

        content: TextField(
          controller: githubController,

          decoration: InputDecoration(
            hintText: 'https://github.com/username/repository',
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Batal'),
          ),

          ElevatedButton(

            onPressed: () async {

              if (_products.isEmpty) {
                return;
              }

              final product = _products.first;

              final success = await _api.submitTask(
                product.name,
                product.price,
                product.description,
                githubController.text,
              );

              Navigator.pop(context);

              if (success) {

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Tugas berhasil disubmit'),
                  ),
                );

              } else {

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Submit gagal'),
                  ),
                );
              }
            },

            child: Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Color(0xFFF1F5F9),

      appBar: AppBar(

        title: Text(
          'Inventory App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor: Color(0xFF0F172A),
        foregroundColor: Colors.white,

        actions: [

          IconButton(
            onPressed: _submitTask,
            icon: Icon(Icons.send),
          ),

          IconButton(
            onPressed: () async {

              await _api.logout();

              Navigator.pushReplacementNamed(
                context,
                '/login',
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),

      body: _isLoading

          ? Center(
              child: CircularProgressIndicator(),
            )

          : _errorMessage != null

              ? Center(
                  child: Text(_errorMessage!),
                )

              : _products.isEmpty

                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [

                          Icon(
                            Icons.inventory_2_outlined,
                            size: 90,
                            color: Colors.grey,
                          ),

                          SizedBox(height: 20),

                          Text(
                            'Belum ada produk',
                            style: TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    )

                  : GridView.builder(

                      padding: EdgeInsets.all(16),

                      itemCount: _products.length,

                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),

                      itemBuilder: (context, index) {

                        final product = _products[index];

                        return Container(

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(25),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                              ),
                            ],
                          ),

                          child: Padding(
                            padding: EdgeInsets.all(16),

                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Container(
                                  height: 90,
                                  width: double.infinity,

                                  decoration: BoxDecoration(
                                    color: Color(0xFFDBEAFE),

                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),

                                  child: Icon(
                                    Icons.shopping_bag,
                                    size: 45,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),

                                SizedBox(height: 16),

                                Text(
                                  product.name,

                                  maxLines: 1,

                                  overflow: TextOverflow.ellipsis,

                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                SizedBox(height: 8),

                                Text(
                                  'Rp ${product.price}',

                                  style: TextStyle(
                                    color: Color(0xFF2563EB),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 8),

                                Expanded(
                                  child: Text(
                                    product.description,

                                    maxLines: 3,

                                    overflow: TextOverflow.ellipsis,

                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),

                                Align(
                                  alignment: Alignment.bottomRight,

                                  child: IconButton(
                                    onPressed: () =>
                                        _deleteProduct(product.id!),

                                    icon: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

      floatingActionButton: FloatingActionButton.extended(

        onPressed: _addProduct,

        backgroundColor: Color(0xFF2563EB),

        icon: Icon(Icons.add),

        label: Text('Tambah'),
      ),
    );
  }
}