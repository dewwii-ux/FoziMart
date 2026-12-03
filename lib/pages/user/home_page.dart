
import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/api_service.dart';
import '../admin/products_page.dart';
import '../admin/categories_page.dart';
import '../admin/admin_orders_page.dart';
import 'checkout_page.dart';

part '../../widgets/home_components.dart';

const Color primaryOrange = Color(0xFFFF9800);
const Color darkText = Color(0xFF303044);
const Color backgroundColor = Color(0xFFF4F5FA);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  final Map<int, int> cart = {};

  bool isLoading = true;
  String errorMessage = '';

  String searchQuery = '';
  int selectedCategory = 0;
  int selectedMenu = 0;

  String userRole = 'user';

  Timer? productRefreshTimer;

  bool get isAdmin => userRole == 'admin';

  @override
  void initState() {
    super.initState();

    loadProducts();
    loadUserRole();

    // UPDATE PRODUK OTOMATIS SETIAP 10 DETIK
    productRefreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        refreshProductsSilently();
      },
    );
  }

  @override
  void dispose() {
    productRefreshTimer?.cancel();
    super.dispose();
  }

  // UPDATE STATE HOME
  void updateSelectedMenu(int index) {
    if (!mounted) return;

    setState(() {
      selectedMenu = index;
    });
  }

  void updateSearchQuery(String value) {
    if (!mounted) return;

    setState(() {
      searchQuery = value;
    });
  }

  void updateSelectedCategory(int index) {
    if (!mounted) return;

    setState(() {
      selectedCategory = index;
    });
  }

  // USER ROLE
  Future<void> loadUserRole() async {
    try {
      final result = await ApiService.getProfile();

      if (!mounted) return;
      if (result['success'] != true) return;

      final data = result['data'];
      String role = 'user';

      if (data is Map) {
        final user = data['user'];

        role = (
          data['role'] ??
          (user is Map ? user['role'] : null) ??
          data['user_role'] ??
          'user'
        ).toString().toLowerCase();
      }

      setState(() {
        userRole = role;
      });
    } catch (e) {
      debugPrint('Gagal membaca role: $e');
    }
  }

  // NAVIGASI ADMIN
  void openAdminProducts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsPage(),
      ),
    ).then((_) {
      loadProducts();
    });
  }

  void openAdminCategories() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CategoriesPage(),
      ),
    ).then((_) {
      loadProducts();
    });
  }

  void openAdminOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminOrdersPage(),
      ),
    );
  }

  void openProfile() {
    Navigator.pushNamed(context, '/profile').then((_) {
      loadUserRole();
    });
  }

  // LOAD PRODUK DARI SERVER
  Future<void> loadProducts() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final result = await ApiService.getProducts();

      if (!mounted) return;

      if (result['success'] == true) {
        final rawData = result['data'];
        final List<Product> loadedProducts = [];

        if (rawData is List) {
          for (final item in rawData) {
            if (item is Map) {
              loadedProducts.add(
                Product.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              );
            }
          }
        }

        setState(() {
          products = loadedProducts;
          isLoading = false;
          errorMessage = '';

          // Hapus produk yang sudah tidak tersedia dari keranjang.
          cart.removeWhere(
            (productId, quantity) {
              return !products.any(
                (product) => product.id == productId,
              );
            },
          );
        });
      } else {
        setState(() {
          errorMessage =
              result['message']?.toString() ??
              'Gagal mengambil produk.';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server.';
        isLoading = false;
      });

      debugPrint('Gagal mengambil produk: $e');
    }
  }

  // REFRESH PRODUK OTOMATIS TANPA LOADING
  Future<void> refreshProductsSilently() async {
    if (!mounted) return;

    try {
      final result = await ApiService.getProducts();

      if (!mounted || result['success'] != true) return;

      final rawData = result['data'];

      if (rawData is! List) return;

      final List<Product> updatedProducts = [];

      for (final item in rawData) {
        if (item is Map) {
          updatedProducts.add(
            Product.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        products = updatedProducts;

        // Sinkronisasi keranjang dengan produk terbaru.
        cart.removeWhere(
          (productId, quantity) {
            return !products.any(
              (product) => product.id == productId,
            );
          },
        );

        // Pastikan kategori terpilih tetap valid.
        if (selectedCategory >= categories.length) {
          selectedCategory = 0;
        }
      });
    } catch (e) {
      debugPrint('Gagal memperbarui produk otomatis: $e');
    }
  }

  // FILTER PRODUK
  List<String> get categories {
    final names = products
        .map((product) => product.categoryName ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    return ['Semua', ...names];
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);

      final matchesCategory = selectedCategory == 0 ||
          (selectedCategory < categories.length &&
              product.categoryName == categories[selectedCategory]);

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // KERANJANG
  int get totalCartItems {
    return cart.values.fold(0, (total, quantity) {
      return total + quantity;
    });
  }

  double get totalCartPrice {
    double total = 0;

    for (final entry in cart.entries) {
      final index = products.indexWhere(
        (product) => product.id == entry.key,
      );

      if (index != -1) {
        total += products[index].price * entry.value;
      }
    }

    return total;
  }

  String formatRupiah(double price) {
    return 'Rp ${price.toStringAsFixed(0)}';
  }

  void addToCart(Product product) {
    // Admin tidak melakukan transaksi pembelian.
    if (isAdmin) return;

    if (product.stock <= 0) {
      showMessage('Stok produk sedang habis.');
      return;
    }

    final quantity = cart[product.id] ?? 0;

    if (quantity >= product.stock) {
      showMessage('Jumlah melebihi stok tersedia.');
      return;
    }

    setState(() {
      cart[product.id] = quantity + 1;
    });
  }

  void removeFromCart(Product product) {
    final quantity = cart[product.id] ?? 0;

    if (quantity <= 1) {
      setState(() {
        cart.remove(product.id);
      });
    } else {
      setState(() {
        cart[product.id] = quantity - 1;
      });
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // CHECKOUT
  void openCart() {
    if (isAdmin) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void updateCart(VoidCallback action) {
              if (!mounted) return;

              setState(action);
              setSheetState(() {});
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65,
                  child: Column(
                    children: [
                      Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Keranjang Belanja',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: darkText,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Expanded(
                        child: cart.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 55,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'Keranjang masih kosong.',
                                    ),
                                  ],
                                ),
                              )
                            : ListView(
                                children: cart.entries.map((entry) {
                                  final index = products.indexWhere(
                                    (item) => item.id == entry.key,
                                  );

                                  if (index == -1) {
                                    return const SizedBox.shrink();
                                  }

                                  final product = products[index];

                                  return Card(
                                    elevation: 0,
                                    color: backgroundColor,
                                    margin: const EdgeInsets.only(
                                      bottom: 10,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFFFFEBCF,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.fastfood,
                                              color: primaryOrange,
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  product.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  formatRupiah(
                                                    product.price,
                                                  ),
                                                  style: const TextStyle(
                                                    color: primaryOrange,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          IconButton(
                                            onPressed: () {
                                              updateCart(() {
                                                removeFromCart(product);
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                          ),

                                          Text(
                                            '${entry.value}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          IconButton(
                                            onPressed: () {
                                              updateCart(() {
                                                addToCart(product);
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                              color: primaryOrange,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),

                      const Divider(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Belanja',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            formatRupiah(totalCartPrice),
                            style: const TextStyle(
                              color: primaryOrange,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: cart.isEmpty
                              ? null
                              : () {
                                  final checkoutItems =
                                      <Product, int>{};

                                  for (final entry in cart.entries) {
                                    final index = products.indexWhere(
                                      (item) => item.id == entry.key,
                                    );

                                    if (index != -1) {
                                      checkoutItems[products[index]] =
                                          entry.value;
                                    }
                                  }

                                  Navigator.pop(sheetContext);

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CheckoutPage(
                                        cartItems: checkoutItems,
                                        onOrderSuccess: () {
                                          if (!mounted) return;

                                          setState(() {
                                            cart.clear();
                                          });

                                          loadProducts();
                                        },
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Lanjut Checkout',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1000) {
          return buildDesktop();
        }

        return buildMobile();
      },
    );
  }
}
