import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/user.dart';
import 'login.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  // Controller untuk mengambil input dari form.
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Mengatur apakah password ditampilkan atau disembunyikan.
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  // Menentukan apakah proses register sedang berlangsung.
  bool isLoading = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  // Fungsi untuk melakukan proses register.
  Future<void> register() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Username tidak boleh kosong.
    if (username.isEmpty) {
      showMessage('Username harus diisi.');
      return;
    }

    // Username minimal 3 karakter.
    if (username.length < 3) {
      showMessage('Username minimal 3 karakter.');
      return;
    }

    // Password tidak boleh kosong.
    if (password.isEmpty) {
      showMessage('Password harus diisi.');
      return;
    }

    // Password minimal 6 karakter.
    if (password.length < 6) {
      showMessage('Password minimal 6 karakter.');
      return;
    }

    // Memastikan password dan konfirmasi password sama.
    if (password != confirmPassword) {
      showMessage('Konfirmasi password tidak sama.');
      return;
    }

    // Menampilkan loading.
    setState(() {
      isLoading = true;
    });

    try {
      // Mengecek apakah username sudah digunakan.
      final usernameAlreadyExists =
          await DatabaseHelper.instance.usernameExists(username);

      if (usernameAlreadyExists) {
        showMessage('Username sudah digunakan.');
        return;
      }

      // Membuat object User.
      final user = User(
        username: username,
        password: password,
      );

      // Menyimpan user ke database SQLite.
      await DatabaseHelper.instance.insertUser(user);

      if (!mounted) return;

      showMessage('Registrasi berhasil.');

      // Setelah berhasil register,
      // user diarahkan kembali ke halaman Login.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Login(),
        ),
      );
    } catch (e) {
      // Jika terjadi error saat proses register,
      // tampilkan pesan error.
      showMessage('Registrasi gagal: $e');

      // Menampilkan error di terminal/debug console.
      debugPrint('ERROR REGISTER: $e');
    } finally {
      // Loading selalu dihentikan setelah proses selesai.
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Menampilkan pesan di bagian bawah layar.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF9FB),
        elevation: 0,

        iconTheme: const IconThemeData(
          color: Color(0xFF6D4350),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),

              // =========================
              // ICON
              // =========================
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 85,
                    height: 85,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // =========================
              // JUDUL
              // =========================
              const Center(
                child: Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: Text(
                  'Buat akun untuk mulai merawat tanamanmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9C6D79),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // =========================
              // USERNAME
              // =========================
              buildLabel('Username'),

              buildTextField(
                controller: usernameController,
                hintText: 'Masukkan username',
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 20),

              // =========================
              // PASSWORD
              // =========================
              buildLabel('Password'),

              TextField(
                controller: passwordController,
                obscureText: !isPasswordVisible,

                decoration: InputDecoration(
                  hintText: 'Masukkan password',

                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFFE88AA5),
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordVisible = !isPasswordVisible;
                      });
                    },

                    icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFFE88AA5),
                    ),
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFFE88AA5),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // =========================
              // KONFIRMASI PASSWORD
              // =========================
              buildLabel('Konfirmasi Password'),

              TextField(
                controller: confirmPasswordController,
                obscureText: !isConfirmPasswordVisible,

                decoration: InputDecoration(
                  hintText: 'Masukkan ulang password',

                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFFE88AA5),
                  ),

                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isConfirmPasswordVisible =
                            !isConfirmPasswordVisible;
                      });
                    },

                    icon: Icon(
                      isConfirmPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFFE88AA5),
                    ),
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFFE88AA5),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // =========================
              // TOMBOL REGISTER
              // =========================
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton(
                  onPressed: isLoading ? null : register,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE88AA5),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFFE8B8C5),
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),

                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,

                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 18),

              // =========================
              // KE LOGIN
              // =========================
              Center(
                child: TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Login(),
                            ),
                          );
                        },

                  child: const Text(
                    'Sudah punya akun? Login',
                    style: TextStyle(
                      color: Color(0xFFE07191),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  // Membuat label untuk setiap input.
  Widget buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Text(
        text,

        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF6D4350),
        ),
      ),
    );
  }

  // Membuat TextField untuk input username.
  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,

      decoration: InputDecoration(
        hintText: hintText,

        prefixIcon: Icon(
          icon,
          color: const Color(0xFFE88AA5),
        ),

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE88AA5),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
