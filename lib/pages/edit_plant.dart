import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../constants/plant_categories.dart';
import '../database/database_helper.dart';
import '../models/plant.dart';
import '../services/plant_image_service.dart';

class EditPlant extends StatefulWidget {
  // Data tanaman yang ingin diedit.
  final Plant plant;

  const EditPlant({
    super.key,
    required this.plant,
  });

  @override
  State<EditPlant> createState() => _EditPlantState();
}

class _EditPlantState extends State<EditPlant> {
  // Controller untuk setiap input.
  final nameController = TextEditingController();
  final typeController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageUrlController = TextEditingController();
  final plantImageService = PlantImageService();
  String? selectedCategory;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // Mengisi form dengan data tanaman yang sudah ada.
    nameController.text = widget.plant.name;
    if (PlantCategories.values.contains(widget.plant.type)) {
      selectedCategory = widget.plant.type;
      typeController.text = widget.plant.type;
    }
    ageController.text = widget.plant.age.toString();
    heightController.text = widget.plant.height.toString();
    locationController.text = widget.plant.location;
    descriptionController.text = widget.plant.description ?? '';
    imageUrlController.text = widget.plant.imageUrl ?? '';
  }

  @override
  void dispose() {
    // Membersihkan controller ketika halaman ditutup.
    nameController.dispose();
    typeController.dispose();
    ageController.dispose();
    heightController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();

    super.dispose();
  }

  // Menyimpan perubahan tanaman.
  Future<void> updatePlant() async {
    final name = nameController.text.trim();
    final type = selectedCategory ?? '';
    final ageText = ageController.text.trim();
    final heightText = heightController.text.trim();
    final location = locationController.text.trim();
    final description = descriptionController.text.trim();
    final imageUrl = imageUrlController.text.trim();

    // Memeriksa input wajib.
    if (name.isEmpty ||
        type.isEmpty ||
        ageText.isEmpty ||
        heightText.isEmpty) {
      showMessage('Nama, kategori, umur, dan tinggi harus diisi.');
      return;
    }

    // Mengubah umur dalam bulan menjadi integer.
    final age = int.tryParse(ageText);

    if (age == null) {
      showMessage('Umur harus berupa angka bulat.');
      return;
    }

    // Mengubah tinggi menjadi double.
    final height = double.tryParse(heightText);

    if (height == null) {
      showMessage('Tinggi harus berupa angka.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Membuat object Plant dengan data yang sudah diperbarui.
    final updatedPlant = Plant(
      id: widget.plant.id,
      userId: widget.plant.userId,
      name: name,
      type: type,
      age: age,
      height: height,
      location: location,
      description: description,
      imageUrl: imageUrl,
    );

    // Mengupdate data di SQLite.
    await DatabaseHelper.instance.updatePlant(updatedPlant);

    setState(() {
      isLoading = false;
    });

    if (!mounted) return;

    showMessage('Tanaman berhasil diperbarui.');

    // Kembali ke halaman sebelumnya.
    Navigator.pop(context);
  }

  // Menampilkan pesan.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> useInternetImageReference() async {
    final query = nameController.text.trim().isNotEmpty
        ? nameController.text.trim()
        : typeController.text.trim();

    if (query.isEmpty) {
      showMessage('Isi nama tanaman terlebih dahulu.');
      return;
    }

    showMessage('Mencari referensi gambar $query...');

    final imageUrl = await plantImageService.findImageUrl(query);

    if (!mounted) return;

    if (imageUrl == null) {
      showMessage('Gambar referensi untuk "$query" tidak ditemukan.');
      return;
    }

    setState(() {
      imageUrlController.text = imageUrl;
    });

    showMessage('Referensi gambar "$query" sudah diisi.');
  }

  Future<void> pickImageFromGallery() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) {
      return;
    }

    final savedImagePath = await saveImageToAppFolder(image);

    setState(() {
      imageUrlController.text = savedImagePath;
    });

    showMessage('Gambar dari galeri sudah dipilih.');
  }

  Future<String> saveImageToAppFolder(XFile image) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory('${appDirectory.path}/plant_images');

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final extension = path.extension(image.path).isNotEmpty
        ? path.extension(image.path)
        : '.jpg';
    final fileName = 'plant_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = File('${imageDirectory.path}/$fileName');

    await File(image.path).copy(savedFile.path);

    return savedFile.path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF9FB),
        elevation: 0,

        title: const Text(
          'Edit Tanaman',
          style: TextStyle(
            color: Color(0xFF6D4350),
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(
          color: Color(0xFF6D4350),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Plant Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6D4350),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Perbarui informasi tanamanmu.',
              style: TextStyle(
                color: Color(0xFF9C6D79),
              ),
            ),

            const SizedBox(height: 28),

            buildLabel('Nama Tanaman'),

            buildTextField(
              controller: nameController,
              hintText: 'Nama tanaman',
              icon: Icons.local_florist_outlined,
            ),

            const SizedBox(height: 20),

            buildLabel('Kategori Tanaman'),

            buildCategoryDropdown(),

            const SizedBox(height: 20),

            buildLabel('Umur Tanaman (bulan)'),

            buildTextField(
              controller: ageController,
              hintText: 'Umur dalam bulan',
              icon: Icons.calendar_today_outlined,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            buildLabel('Tinggi Tanaman (cm)'),

            buildTextField(
              controller: heightController,
              hintText: 'Contoh: 35.5',
              icon: Icons.height,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            const SizedBox(height: 20),

            buildLabel('Lokasi'),

            buildTextField(
              controller: locationController,
              hintText: 'Lokasi tanaman',
              icon: Icons.location_on_outlined,
            ),

            const SizedBox(height: 20),

            buildLabel('Deskripsi'),

            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Deskripsi tanaman',
                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            buildLabel('URL Gambar'),

            buildTextField(
              controller: imageUrlController,
              hintText: 'https://contoh.com/gambar.jpg',
              icon: Icons.image_outlined,
              keyboardType: TextInputType.url,
            ),

            const SizedBox(height: 12),

            buildImageButtons(),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton(
                onPressed: isLoading ? null : updatePlant,

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE88AA5),
                  foregroundColor: Colors.white,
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
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedCategory,
      items: PlantCategories.values.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCategory = value;
          typeController.text = value ?? '';
        });
      },
      decoration: InputDecoration(
        hintText: 'Pilih kategori tanaman',
        prefixIcon: const Icon(
          Icons.category_outlined,
          color: Color(0xFFE88AA5),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildImageButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: useInternetImageReference,
            icon: const Icon(
              Icons.travel_explore,
              size: 18,
            ),
            label: const Text('Referensi Internet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFE07191),
              side: const BorderSide(
                color: Color(0xFFE8B8C5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: pickImageFromGallery,
            icon: const Icon(
              Icons.photo_library_outlined,
              size: 18,
            ),
            label: const Text('Upload Galeri'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFE07191),
              side: const BorderSide(
                color: Color(0xFFE8B8C5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Membuat label input.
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

  // Membuat TextField yang dapat digunakan berulang.
  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,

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
      ),
    );
  }
}
