
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

const Color orderOrange = Color(0xFFFF9800);
const Color orderDark = Color(0xFF303044);
const Color orderBackground = Color(0xFFF4F5FA);

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String errorMessage = '';

  final List<String> statuses = [
    'pending',
    'processing',
    'shipped',
    'completed',
    'cancelled',
  ];

  final Map<int, bool> updatingOrders = {};

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });
    }

    try {
      final result = await ApiService.getAllOrders();

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'];

        setState(() {
          orders = data is List ? data : [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              result['message'] ?? 'Gagal mengambil pesanan.';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Tidak dapat terhubung ke server.';
        isLoading = false;
      });
    }
  }

  String formatRupiah(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '') ?? 0;
    return 'Rp ${amount.toStringAsFixed(0)}';
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  Color statusColor(String status) {
    switch (status) {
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

  String statusLabel(String status) {
    switch (status) {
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

  Future<void> changeStatus(int orderId, String status) async {
    setState(() {
      updatingOrders[orderId] = true;
    });

    try {
      final result = await ApiService.updateOrderStatus(
        orderId: orderId,
        status: status,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status pesanan #$orderId berhasil diperbarui.'),
            backgroundColor: Colors.green,
          ),
        );

        await loadOrders();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Gagal mengubah status.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat mengubah status pesanan.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingOrders.remove(orderId);
        });
      }
    }
  }

  Widget buildInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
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
                color: orderDark,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    final int orderId = int.tryParse(
          (order['id'] ?? '').toString(),
        ) ??
        0;

    final rawStatus = order['status']?.toString() ?? 'pending';
    final String status =
        statuses.contains(rawStatus) ? rawStatus : 'pending';

    final List items = order['items'] is List ? order['items'] : [];

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pesanan #$orderId',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: orderDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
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
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(),
          const SizedBox(height: 12),
          buildInfo('Nama pembeli', order['name']?.toString() ?? '-'),
          buildInfo('Email', order['email']?.toString() ?? '-'),
          buildInfo(
            'Penerima',
            order['recipient_name']?.toString() ?? '-',
          ),
          buildInfo('No. HP', order['phone']?.toString() ?? '-'),
          buildInfo('Alamat', order['address']?.toString() ?? '-'),
          buildInfo('Tanggal', formatDate(order['created_at'])),
          buildInfo(
            'Pembayaran',
            order['payment_method']?.toString() ?? 'COD',
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Detail Produk',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: orderDark,
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const Text(
              'Tidak ada detail produk.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...items.map((item) {
              final product = Map<String, dynamic>.from(item);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBCF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fastfood,
                        color: orderOrange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['product_name']?.toString() ?? '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: orderDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${product['quantity'] ?? 0} x '
                            '${formatRupiah(product['price'])}',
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
                        color: orderDark,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pesanan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: orderDark,
                ),
              ),
              Text(
                formatRupiah(order['total_price']),
                style: const TextStyle(
                  color: orderOrange,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Ubah Status Pesanan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: orderDark,
            ),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            initialValue: status,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: orderBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: statuses.map((value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(statusLabel(value)),
              );
            }).toList(),
            onChanged: updatingOrders[orderId] == true
                ? null
                : (value) {
                    if (value != null && value != status) {
                      changeStatus(orderId, value);
                    }
                  },
          ),
          if (updatingOrders[orderId] == true)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(
                color: orderOrange,
              ),
            ),
        ],
      ),
    );
  }

  Widget buildSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBCF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.receipt_long,
              color: orderOrange,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Pesanan',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 4),
              ],
            ),
          ),
          Text(
            '${orders.length}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: orderOrange,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: orderBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: orderDark,
        elevation: 0,
        title: const Text(
          'Kelola Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadOrders,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: RefreshIndicator(
        color: orderOrange,
        onRefresh: loadOrders,
        child: isLoading
            ? ListView(
                children: const [
                  SizedBox(height: 250),
                  Center(
                    child: CircularProgressIndicator(
                      color: orderOrange,
                    ),
                  ),
                ],
              )
            : errorMessage.isNotEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 150),
                      const Icon(
                        Icons.cloud_off_outlined,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 15),
                      Center(child: Text(errorMessage)),
                      const SizedBox(height: 15),
                      Center(
                        child: ElevatedButton(
                          onPressed: loadOrders,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orderOrange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ),
                    ],
                  )
                : orders.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 170),
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 65,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 15),
                          Center(
                            child: Text(
                              'Belum ada pesanan masuk.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.all(18),
                        children: [
                          buildSummary(),
                          ...orders.map((item) {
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
