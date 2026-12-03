
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

const Color categoryOrange = Color(0xFFFF9800);
const Color categoryDark = Color(0xFF303044);
const Color categoryBackground = Color(0xFFF4F5FA);

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  List<dynamic> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    if (!mounted) return;

    setState(() {
      loading = true;
    });

    try {
      final result = await ApiService.getCategories();

      if (!mounted) return;

      final rawData = result['data'];
      final List<Map<String, dynamic>> safeCategories = [];

      if (rawData is List) {
        for (final item in rawData) {
          if (item is Map) {
            safeCategories.add(Map<String, dynamic>.from(item));
          }
        }
      }

      setState(() {
        categories = safeCategories;
        loading = false;
      });

      if (result['success'] != true) {
        showMessage(
          result['message']?.toString() ?? 'Gagal mengambil kategori.',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      showMessage('Tidak dapat terhubung ke server.', Colors.red);
    }
  }

  void showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Future<void> showForm({Map<String, dynamic>? category}) async {
    final nameController = TextEditingController(
      text: category?['name']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: category?['description']?.toString() ?? '',
    );

    bool saving = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) {
          return AlertDialog(
            title: Text(
              category == null ? 'Tambah Kategori' : 'Edit Kategori',
              style: const TextStyle(
                color: categoryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    maxLength: 100,
                    decoration: InputDecoration(
                      labelText: 'Nama Kategori',
                      prefixIcon: const Icon(
                        Icons.category_outlined,
                        color: categoryOrange,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi (Opsional)',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: categoryOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: saving
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        final description =
                            descriptionController.text.trim();

                        if (name.isEmpty) {
                          showMessage(
                            'Nama kategori wajib diisi.',
                            Colors.red,
                          );
                          return;
                        }

                        if (name.length > 100) {
                          showMessage(
                            'Nama kategori maksimal 100 karakter.',
                            Colors.red,
                          );
                          return;
                        }

                        refresh(() => saving = true);

                        try {
                          final categoryId = int.tryParse(
                            category?['id']?.toString() ?? '',
                          );

                          if (category != null && categoryId == null) {
                            refresh(() => saving = false);
                            showMessage(
                              'ID kategori tidak valid.',
                              Colors.red,
                            );
                            return;
                          }

                          final result = category == null
                              ? await ApiService.createCategory(
                                  name: name,
                                  description: description,
                                )
                              : await ApiService.updateCategory(
                                  id: categoryId!,
                                  name: name,
                                  description: description,
                                );

                          if (!mounted || !dialogContext.mounted) return;

                          if (result['success'] == true) {
                            Navigator.pop(dialogContext);

                            showMessage(
                              result['message']?.toString() ??
                                  'Kategori berhasil disimpan.',
                              Colors.green,
                            );

                            loadCategories();
                          } else {
                            refresh(() => saving = false);

                            showMessage(
                              result['message']?.toString() ??
                                  'Gagal menyimpan kategori.',
                              Colors.red,
                            );
                          }
                        } catch (e) {
                          if (!mounted || !dialogContext.mounted) return;

                          refresh(() => saving = false);
                          showMessage(
                            'Terjadi kesalahan saat menyimpan kategori.',
                            Colors.red,
                          );
                        }
                      },
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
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

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> deleteCategory(
    Map<String, dynamic> category,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Kategori',
          style: TextStyle(
            color: categoryDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Yakin ingin menghapus kategori '
          '${category['name']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    final categoryId = int.tryParse(
      category['id']?.toString() ?? '',
    );

    if (categoryId == null) {
      showMessage('ID kategori tidak valid.', Colors.red);
      return;
    }

    try {
      final result = await ApiService.deleteCategory(categoryId);

      if (!mounted) return;

      if (result['success'] == true) {
        showMessage(
          result['message']?.toString() ?? 'Kategori berhasil dihapus.',
          Colors.green,
        );
        loadCategories();
      } else {
        showMessage(
          result['message']?.toString() ?? 'Gagal menghapus kategori.',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal menghapus kategori.', Colors.red);
    }
  }

  Widget buildCategoryCard(Map<String, dynamic> category) {
    final name = category['name']?.toString() ?? '-';
    final description = category['description']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 9,
        ),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBCF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.category_outlined,
            color: categoryOrange,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: categoryDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            description.isNotEmpty
                ? description
                : 'Tidak ada deskripsi',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Pilihan kategori',
          onSelected: (value) {
            if (value == 'edit') {
              showForm(category: category);
            } else if (value == 'delete') {
              deleteCategory(category);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 19),
                  SizedBox(width: 10),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Text('Hapus'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: categoryBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: categoryDark,
        elevation: 0,
        title: const Text(
          'Kelola Kategori',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loading ? null : loadCategories,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(
                color: categoryOrange,
              ),
            )
          : RefreshIndicator(
              color: categoryOrange,
              onRefresh: loadCategories,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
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
                            Icons.category,
                            color: categoryOrange,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'Total Kategori',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          '${categories.length}',
                          style: const TextStyle(
                            color: categoryOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => showForm(),
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Tambah Kategori',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: categoryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 55),
                      child: Column(
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 65,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 14),
                          Text(
                            'Belum ada kategori.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    const Text(
                      'Daftar Kategori',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: categoryDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...categories.map((item) {
                      return buildCategoryCard(
                        Map<String, dynamic>.from(item),
                      );
                    }),
                  ],
                ],
              ),
            ),
    );
  }
}
