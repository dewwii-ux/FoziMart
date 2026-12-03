
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service.dart';
import 'order_history_page.dart';

const Color primaryOrange = Color(0xFFFF9800);
const Color darkText = Color(0xFF303044);
const Color backgroundColor = Color(0xFFF4F5FA);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? user;

  bool isLoading = true;
  bool isUploading = false;

  String errorMessage = '';

  // Menyimpan preview foto sementara untuk Flutter Web
  Uint8List? previewBytes;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // MENGAMBIL DATA PROFIL
  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      await ApiService.loadToken();

      final result = await ApiService.getProfile();

      if (!mounted) return;

      if (result['success'] == true) {
        final profileData = result['data'];

        dynamic userData;

        if (profileData is Map) {
          userData = profileData['user'] ?? profileData;
        } else {
          userData = result['user'];
        }

        if (userData is Map) {
          setState(() {
            user = Map<String, dynamic>.from(userData);
            isLoading = false;
            previewBytes = null;
          });
        } else {
          setState(() {
            errorMessage = 'Data profil tidak ditemukan.';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = result['message']?.toString() ??
              'Gagal mengambil data profil.';
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Tidak dapat mengambil profil. Periksa koneksi server.';
        isLoading = false;
      });

      debugPrint('Load profile error: $e');
    }
  }

  // MEMILIH FOTO PROFIL
  Future<void> pickProfilePhoto() async {
    if (isUploading) return;

    try {
      final ImagePicker picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image == null || !mounted) return;

      // Membaca gambar sebagai bytes agar kompatibel dengan Chrome
      final Uint8List bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        showMessage(
          'File gambar kosong.',
          isError: true,
        );
        return;
      }

      if (!mounted) return;

      // Menampilkan preview gambar sebelum upload
      setState(() {
        previewBytes = bytes;
      });

      await uploadProfilePhoto(image);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Gagal memilih foto: $e',
        isError: true,
      );

      debugPrint('Pick profile photo error: $e');
    }
  }

  // UPLOAD FOTO PROFIL
  Future<void> uploadProfilePhoto(XFile image) async {
    if (!mounted) return;

    setState(() {
      isUploading = true;
    });

    try {
      // Mengirim XFile ke ApiService
      final result = await ApiService.updateProfilePhoto(image);

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          isUploading = false;
        });

        showMessage('Foto profil berhasil diperbarui!');

        // Mengambil ulang foto dari server
        await loadProfile();
      } else {
        setState(() {
          isUploading = false;
        });

        showMessage(
          result['message']?.toString() ??
              'Gagal mengunggah foto.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      showMessage(
        'Gagal mengunggah foto: $e',
        isError: true,
      );

      debugPrint('Upload profile photo error: $e');
    }
  }

  // RIWAYAT PESANAN
  void openOrderHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OrderHistoryPage(),
      ),
    );
  }

  // PESAN
  void showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // LOGOUT
  Future<void> handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Konfirmasi Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: darkText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await ApiService.logout();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = user?['name']?.toString() ?? '-';
    final email = user?['email']?.toString() ?? '-';
    final photo = user?['photo']?.toString() ?? '';

    final role = user?['role']?.toString().toLowerCase() ?? 'user';
    final isAdmin = role == 'admin';

    // Preview lokal menggunakan MemoryImage, bukan FileImage
    ImageProvider? profileImage;

    if (previewBytes != null) {
      profileImage = MemoryImage(previewBytes!);
    } else if (photo.isNotEmpty) {
      profileImage = NetworkImage(photo);
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Profile Saya',
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: darkText,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryOrange,
              ),
            )
          : errorMessage.isNotEmpty
              ? buildErrorState()
              : RefreshIndicator(
                  onRefresh: loadProfile,
                  color: primaryOrange,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 650,
                      ),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          // KARTU PROFIL
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: primaryOrange,
                                          width: 3,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 55,
                                        backgroundColor:
                                            const Color(0xFFFFF1DD),
                                        backgroundImage: profileImage,
                                        child: profileImage == null
                                            ? const Icon(
                                                Icons.person,
                                                size: 65,
                                                color: primaryOrange,
                                              )
                                            : null,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: isUploading
                                          ? null
                                          : pickProfilePhoto,
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: primaryOrange,
                                          shape: BoxShape.circle,
                                        ),
                                        child: isUploading
                                            ? const Padding(
                                                padding: EdgeInsets.all(9),
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.camera_alt,
                                                color: Colors.white,
                                                size: 19,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 13),

                                TextButton.icon(
                                  onPressed: isUploading
                                      ? null
                                      : pickProfilePhoto,
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isUploading
                                        ? 'Mengunggah foto...'
                                        : 'Ganti Foto Profil',
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: primaryOrange,
                                  ),
                                ),

                                if (previewBytes != null &&
                                    isUploading)
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 8),
                                    child: Text(
                                      'Sedang mengunggah foto...',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 8),

                                Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                    color: darkText,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  email,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isAdmin
                                        ? const Color(0xFFFFE8C5)
                                        : const Color(0xFFE4F3E8),
                                    borderRadius:
                                        BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isAdmin
                                            ? Icons.admin_panel_settings
                                            : Icons.person_outline,
                                        size: 18,
                                        color: isAdmin
                                            ? Colors.orange.shade900
                                            : Colors.green.shade800,
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        role.toUpperCase(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: isAdmin
                                              ? Colors.orange.shade900
                                              : Colors.green.shade800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 28),

                          buildSectionTitle('Informasi Akun'),

                          const SizedBox(height: 13),

                          buildProfileItem(
                            Icons.person_outline,
                            'Nama Lengkap',
                            name,
                          ),

                          buildProfileItem(
                            Icons.email_outlined,
                            'Email',
                            email,
                          ),

                          buildProfileItem(
                            Icons.admin_panel_settings_outlined,
                            'Role Akun',
                            role.toUpperCase(),
                          ),

                          const SizedBox(height: 25),

                          buildSectionTitle('Aktivitas Saya'),

                          const SizedBox(height: 13),

                          buildMenuItem(
                            icon: Icons.receipt_long_outlined,
                            title: 'Riwayat Pesanan',
                            subtitle:
                                'Lihat daftar dan status pesanan kamu',
                            onTap: openOrderHistory,
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: handleLogout,
                              icon: const Icon(Icons.logout),
                              label: const Text(
                                'Logout',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade600,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  // TAMPILAN ERROR
  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_circle_outlined,
              size: 75,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: darkText),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // JUDUL BAGIAN
  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: darkText,
      ),
    );
  }

  // INFORMASI AKUN
  Widget buildProfileItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1DD),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: primaryOrange,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MENU
  Widget buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: primaryOrange,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: darkText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
