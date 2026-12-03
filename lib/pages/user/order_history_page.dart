
import 'package:flutter/material.dart';

import '../../services/api_service.dart';

const Color primaryOrange = Color(0xFFFF9800);
const Color darkText = Color(0xFF303044);
const Color backgroundColor = Color(0xFFF4F5FA);

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage>
    with WidgetsBindingObserver {
  List<dynamic> orders = [];

  bool isLoading = true;
  bool isRefreshing = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadOrders();
  }

  // REFRESH SAAT HALAMAN KEMBALI AKTIF
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      loadOrders(showLoading: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // MENGAMBIL RIWAYAT PESANAN
  Future<void> loadOrders({bool showLoading = true}) async {
    if (isRefreshing || !mounted) return;

    isRefreshing = true;

    if (showLoading) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }

    try {
      final result = await ApiService.getMyOrders();

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'];

        setState(() {
          orders = data is List ? data : [];
          isLoading = false;
          errorMessage = '';
        });
      } else {
        setState(() {
          errorMessage = result['message']?.toString() ??
              'Gagal mengambil riwayat pesanan.';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server.';
        isLoading = false;
      });
    } finally {
      isRefreshing = false;
    }
  }

  // FORMAT RUPIAH
  String formatRupiah(dynamic value) {
    final price = double.tryParse(value?.toString() ?? '') ?? 0;
    final rounded = price.round().toString();

    final formatted = rounded.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp $formatted';
  }

  // FORMAT TANGGAL
  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      const months = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  // LABEL STATUS
  String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  // WARNA STATUS
  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // PROGRES PESANAN
  Widget buildStatusProgress(String status) {
    final normalized = status.toLowerCase();

    if (normalized == 'cancelled') {
      return Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.cancel_outlined,
              color: Colors.red,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Pesanan ini telah dibatalkan.',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    const steps = [
      'pending',
      'processing',
      'shipped',
      'completed',
    ];

    final currentIndex = steps.indexOf(normalized);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status Pesanan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: List.generate(steps.length, (index) {
            final active = currentIndex >= index;

            return Expanded(
              child: Row(
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? primaryOrange
                          : Colors.grey.shade300,
                    ),
                    child: Icon(
                      [
                        Icons.receipt_long,
                        Icons.inventory_2_outlined,
                        Icons.local_shipping_outlined,
                        Icons.check,
                      ][index],
                      size: 15,
                      color: active ? Colors.white : Colors.grey,
                    ),
                  ),
                  if (index != steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 3,
                        color: currentIndex > index
                            ? primaryOrange
                            : Colors.grey.shade300,
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Menunggu', style: TextStyle(fontSize: 10)),
            Text('Diproses', style: TextStyle(fontSize: 10)),
            Text('Dikirim', style: TextStyle(fontSize: 10)),
            Text('Selesai', style: TextStyle(fontSize: 10)),
          ],
        ),
      ],
    );
  }

  // DETAIL PRODUK PESANAN
  Widget buildOrderItems(dynamic items) {
    final productItems = items is List ? items : [];

    if (productItems.isEmpty) {
      return const Text(
        'Detail produk tidak tersedia.',
        style: TextStyle(color: Colors.grey),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detail Produk',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
        const SizedBox(height: 14),
        ...productItems.map((item) {
          if (item is! Map) return const SizedBox.shrink();

          final product = Map<String, dynamic>.from(item);

          final name = product['product_name']?.toString() ?? '-';
          final quantity = product['quantity']?.toString() ?? '0';

          return Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1DD),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: darkText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$quantity x ${formatRupiah(product['price'])}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatRupiah(product['subtotal']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // KARTU PESANAN
  Widget buildOrderCard(Map<String, dynamic> order) {
    final status = (order['status'] ?? 'pending').toString();
    final orderId = order['id'] ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DD),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: primaryOrange,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pesanan #$orderId',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(order['created_at']),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel(status),
                  style: TextStyle(
                    color: statusColor(status),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          buildInfoRow(
            Icons.person_outline,
            'Penerima',
            order['recipient_name']?.toString() ?? '-',
          ),
          const SizedBox(height: 13),
          buildInfoRow(
            Icons.location_on_outlined,
            'Alamat',
            order['address']?.toString() ?? '-',
          ),
          const SizedBox(height: 13),
          buildInfoRow(
            Icons.payments_outlined,
            'Pembayaran',
            order['payment_method']?.toString() ?? 'COD',
          ),
          const Divider(height: 28),
          buildStatusProgress(status),
          const Divider(height: 28),
          buildOrderItems(order['items']),
          const Divider(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  color: darkText,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                formatRupiah(order['total_price']),
                style: const TextStyle(
                  color: primaryOrange,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // INFORMASI PESANAN
  Widget buildInfoRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.grey,
          size: 19,
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 75,
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: darkText,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: isRefreshing ? null : () => loadOrders(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh pesanan',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => loadOrders(),
        color: primaryOrange,
        child: buildBody(),
      ),
    );
  }

  // ISI HALAMAN
  Widget buildBody() {
    if (isLoading) {
      return ListView(
        children: const [
          SizedBox(height: 250),
          Center(
            child: CircularProgressIndicator(
              color: primaryOrange,
            ),
          ),
        ],
      );
    }

    if (errorMessage.isNotEmpty && orders.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 150),
          const Icon(
            Icons.error_outline,
            size: 65,
            color: Colors.red,
          ),
          const SizedBox(height: 15),
          Center(
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => loadOrders(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (orders.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 140),
          Icon(
            Icons.receipt_long_outlined,
            size: 75,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Center(
            child: Text(
              'Belum Ada Pesanan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Pesanan kamu akan muncul di sini.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 750),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Pesanan Saya',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${orders.length} pesanan ditemukan',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            ...orders.map((item) {
              if (item is! Map) {
                return const SizedBox.shrink();
              }

              return buildOrderCard(
                Map<String, dynamic>.from(item),
              );
            }),
          ],
        ),
      ),
    );
  }
}
