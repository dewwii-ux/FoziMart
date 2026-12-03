
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

const Color registerOrange = Color(0xFFFF9800);
const Color registerDark = Color(0xFF303044);
const Color registerBackground = Color(0xFFFFF5E8);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  Future<void> handleRegister() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showMessage('Semua kolom wajib diisi!', Colors.red);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Masukkan email yang valid!', Colors.red);
      return;
    }

    if (password.length < 6) {
      showMessage('Password minimal 6 karakter!', Colors.red);
      return;
    }

    if (password != confirmPassword) {
      showMessage('Konfirmasi password tidak cocok!', Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.register(
        name: name,
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Registrasi berhasil!',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else {
        showMessage(
          result['message'] ?? 'Registrasi gagal!',
          Colors.red,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showMessage('Tidak dapat terhubung ke server.', Colors.red);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // PANEL KIRI - SAMA SEPERTI LOGIN

  Widget buildIllustration() {
    return Container(
      color: registerBackground,
      padding: const EdgeInsets.all(35),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.ac_unit,
                color: registerOrange,
                size: 38,
              ),
              SizedBox(width: 10),
              Text(
                'FoziMart',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: registerDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 45),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE5C2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.local_dining,
                  size: 120,
                  color: registerOrange,
                ),

                SizedBox(height: 20),

                Text(
                  'Frozen Food Favoritmu, '
                  'Semua Ada di Sini!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: registerDark,
                  ),
                ),

                SizedBox(height: 12),

                Text(
                  'Belanja berbagai produk frozen food '
                  'dengan mudah dan praktis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              '✓ Praktis • Mudah • Terpercaya',
              style: TextStyle(color: registerDark),
            ),
          ),
        ],
      ),
    );
  }

  // TEXT FIELD

  Widget buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: registerDark,
          ),
        ),

        const SizedBox(height: 9),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: registerOrange,
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: const Color(0xFFF6F6F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // PANEL KANAN - FORM REGISTER

  Widget buildRegisterForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 30,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.ac_unit,
                color: registerOrange,
                size: 55,
              ),

              const SizedBox(height: 18),

              const Text(
                'Buat Akun FoziMart',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: registerDark,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Daftar sekarang dan mulai belanja!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              buildTextField(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap',
                icon: Icons.person_outline,
                controller: nameController,
              ),

              const SizedBox(height: 20),

              buildTextField(
                label: 'Email',
                hint: 'Masukkan email kamu',
                icon: Icons.email_outlined,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),

              buildTextField(
                label: 'Password',
                hint: 'Masukkan password',
                icon: Icons.lock_outline,
                controller: passwordController,
                obscureText: !isPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      isPasswordVisible = !isPasswordVisible;
                    });
                  },
                  icon: Icon(
                    isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              buildTextField(
                label: 'Konfirmasi Password',
                hint: 'Masukkan ulang password',
                icon: Icons.lock_reset,
                controller: confirmPasswordController,
                obscureText: !isConfirmPasswordVisible,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      isConfirmPasswordVisible =
                          !isConfirmPasswordVisible;
                    });
                  },
                  icon: Icon(
                    isConfirmPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: isLoading ? null : handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: registerOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'DAFTAR',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 22),

              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 2,
                  children: [
                    const Text(
                      'Sudah punya akun?',
                      style: TextStyle(color: Colors.grey),
                    ),

                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Login Sekarang',
                        style: TextStyle(
                          color: registerOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // RESPONSIVE LAYOUT

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 800) {
              return Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: buildIllustration(),
                  ),

                  Expanded(
                    flex: 5,
                    child: buildRegisterForm(),
                  ),
                ],
              );
            }

            return Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    width: double.infinity,
                    color: registerBackground,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.ac_unit,
                          color: registerOrange,
                          size: 55,
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'FoziMart',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.bold,
                            color: registerDark,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Frozen Food Favoritmu!',
                          style: TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  flex: 5,
                  child: buildRegisterForm(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}