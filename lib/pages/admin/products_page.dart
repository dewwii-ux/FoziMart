
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/product_model.dart';
import '../../services/api_service.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<Product> products = [];
  List<Map<String, dynamic>> categories = [];

  bool loading = true;
  bool loadingError = false;

  final Color orange = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      loadingError = false;
    });

    try {
      final results = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
      ]);

      final p = results[0];
      final c = results[1];

      if (!mounted) return;

      setState(() {
        products = p['success'] == true && p['data'] is List
            ? (p['data'] as List)
                .map(
                  (e) => Product.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
            : [];

        categories = c['success'] == true && c['data'] is List
            ? (c['data'] as List)
                .map(
                  (e) => Map<String, dynamic>.from(e),
                )
                .toList()
            : [];

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        loadingError = true;
      });

      debugPrint('Load products error: $e');
    }
  }

  Future<void> showForm({Product? product}) async {
    final name = TextEditingController(
      text: product?.name ?? '',
    );

    final description = TextEditingController(
      text: product?.description ?? '',
    );

    final price = TextEditingController(
      text: product?.price.toString() ?? '',
    );

    final stock = TextEditingController(
      text: product?.stock.toString() ?? '',
    );

    int? categoryId = product?.categoryId ??
        (categories.isNotEmpty
            ? int.tryParse(categories.first['id'].toString())
            : null);

    XFile? image;
    Uint8List? imageBytes;

    bool saving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, refresh) {
            return AlertDialog(
              title: Text(
                product == null
                    ? 'Tambah Produk'
                    : 'Edit Produk',
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Preview gambar yang dipilih
                      if (imageBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            imageBytes!,
                            height: 110,
                            width: 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(
                              Icons.fastfood,
                              size: 60,
                            ),
                          ),
                        )

                      // Tampilkan gambar produk sebelumnya
                      else if (product?.imageUrl != null &&
                          product!.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            product.imageUrl!,
                            height: 110,
                            width: 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(
                              Icons.fastfood,
                              size: 60,
                            ),
                          ),
                        )
                      else
                        const Icon(
                          Icons.fastfood,
                          size: 60,
                        ),

                      const SizedBox(height: 8),

                      TextButton.icon(
                        onPressed: saving
                            ? null
                            : () async {
                                try {
                                  final picked =
                                      await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                    imageQuality: 80,
                                  );

                                  if (picked != null &&
                                      dialogContext.mounted) {
                                    final bytes =
                                        await picked.readAsBytes();

                                    if (!dialogContext.mounted) {
                                      return;
                                    }

                                    refresh(() {
                                      image = picked;
                                      imageBytes = bytes;
                                    });
                                  }
                                } catch (e) {
                                  if (!dialogContext.mounted) {
                                    return;
                                  }

                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Gagal memilih gambar: $e',
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.image),
                        label: const Text('Pilih Gambar'),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: name,
                        decoration: const InputDecoration(
                          labelText: 'Nama Produk',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: description,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<int>(
                        value: categoryId,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: categories.map((c) {
                          return DropdownMenuItem<int>(
                            value: int.tryParse(
                              c['id'].toString(),
                            ),
                            child: Text(
                              c['name'].toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: saving
                            ? null
                            : (v) {
                                refresh(() {
                                  categoryId = v;
                                });
                              },
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: price,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: stock,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),

                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final parsedPrice =
                              double.tryParse(price.text.trim());

                          final parsedStock =
                              int.tryParse(stock.text.trim());

                          if (name.text.trim().isEmpty ||
                              description.text.trim().isEmpty ||
                              categoryId == null ||
                              parsedPrice == null ||
                              parsedPrice <= 0 ||
                              parsedStock == null ||
                              parsedStock < 0) {
                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Periksa kembali data produk.',
                                ),
                              ),
                            );
                            return;
                          }

                          refresh(() {
                            saving = true;
                          });

                          final fields = {
                            'name': name.text.trim(),
                            'description': description.text.trim(),
                            'category_id': categoryId.toString(),
                            'price': parsedPrice.toString(),
                            'stock': parsedStock.toString(),
                          };

                          try {
                            final result = product == null
                                ? await ApiService.createProduct(
                                    fields: fields,
                                    image: image,
                                  )
                                : await ApiService.updateProduct(
                                    id: product.id,
                                    fields: fields,
                                    image: image,
                                  );

                            if (!mounted ||
                                !dialogContext.mounted) {
                              return;
                            }

                            if (result['success'] == true) {
                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result['message'] ??
                                        'Produk berhasil disimpan.',
                                  ),
                                ),
                              );

                              await loadData();
                            } else {
                              refresh(() {
                                saving = false;
                              });

                              ScaffoldMessenger.of(dialogContext)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result['message'] ??
                                        'Gagal menyimpan produk.',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (!mounted ||
                                !dialogContext.mounted) {
                              return;
                            }

                            refresh(() {
                              saving = false;
                            });

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Terjadi kesalahan: $e',
                                ),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                  ),
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      name.dispose();
      description.dispose();
      price.dispose();
      stock.dispose();
    }
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Yakin ingin menghapus ${product.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    try {
      final result =
          await ApiService.deleteProduct(product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Proses selesai.',
          ),
        ),
      );

      if (result['success'] == true) {
        await loadData();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus produk: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: AppBar(
        title: const Text(
          'Kelola Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF303044),
        actions: [
          IconButton(
            onPressed: loading ? null : loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        onPressed: categories.isEmpty || loading
            ? null
            : () => showForm(),
        child: const Icon(Icons.add),
      ),
      body: loading
          ? Center(
              child: CircularProgressIndicator(
                color: orange,
              ),
            )
          : loadingError
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Gagal mengambil data produk.',
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: loadData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : categories.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada kategori. Tambahkan kategori terlebih dahulu.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : products.isEmpty
                      ? const Center(
                          child: Text('Belum ada produk.'),
                        )
                      : RefreshIndicator(
                          onRefresh: loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final p = products[index];

                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(
                                  bottom: 12,
                                ),
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsets.all(12),
                                  leading: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    child: p.imageUrl != null &&
                                            p.imageUrl!.isNotEmpty
                                        ? Image.network(
                                            p.imageUrl!,
                                            width: 55,
                                            height: 55,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                              Icons.fastfood,
                                              size: 35,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.fastfood,
                                            size: 35,
                                          ),
                                  ),
                                  title: Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Rp ${p.price.toStringAsFixed(0)} • Stok: ${p.stock}',
                                  ),
                                  trailing:
                                      PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        showForm(product: p);
                                      } else if (value == 'delete') {
                                        deleteProduct(p);
                                      }
                                    },
                                    itemBuilder: (context) =>
                                        const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
    );
  }
}
