import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../database/database_helper.dart';
import '../models/growth_record.dart';
import '../models/plant.dart';
import '../services/plant_image_service.dart';
import '../services/plant_tip_service.dart';
import '../widgets/plant_photo.dart';

class PlantDetail extends StatefulWidget {
  final Plant plant;

  const PlantDetail({
    super.key,
    required this.plant,
  });

  @override
  State<PlantDetail> createState() => _PlantDetailState();
}

class _PlantDetailState extends State<PlantDetail> {
  final heightController = TextEditingController();
  final leafCountController = TextEditingController();
  final noteController = TextEditingController();
  final imageUrlController = TextEditingController();
  final plantImageService = PlantImageService();
  final plantTipService = PlantTipService();

  late Plant plant;
  List<GrowthRecord> records = [];
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    plant = widget.plant;
    heightController.text = plant.height.toString();
    loadRecords();
  }

  @override
  void dispose() {
    heightController.dispose();
    leafCountController.dispose();
    noteController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> loadRecords() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.instance.getGrowthRecords(
        plant.id!,
      );

      if (!mounted) return;

      setState(() {
        records = data;
      });
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal mengambil riwayat pertumbuhan.');
      debugPrint('ERROR LOAD GROWTH RECORDS: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> saveRecord() async {
    final heightText = heightController.text.trim();
    final leafCountText = leafCountController.text.trim();
    final note = noteController.text.trim();
    final imageUrl = imageUrlController.text.trim();

    final height = double.tryParse(heightText);
    final leafCount = int.tryParse(leafCountText);

    if (height == null) {
      showMessage('Tinggi harus berupa angka.');
      return;
    }

    if (leafCount == null) {
      showMessage('Jumlah daun harus berupa angka bulat.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final record = GrowthRecord(
        plantId: plant.id!,
        date: DateTime.now(),
        height: height,
        leafCount: leafCount,
        note: note.isEmpty ? null : note,
        imageUrl: imageUrl.isEmpty ? null : imageUrl,
      );

      await DatabaseHelper.instance.insertGrowthRecord(record);
      await DatabaseHelper.instance.updatePlant(
        Plant(
          id: plant.id,
          userId: plant.userId,
          name: plant.name,
          type: plant.type,
          age: plant.age,
          height: height,
          location: plant.location,
          description: plant.description,
          imageUrl: plant.imageUrl,
        ),
      );

      if (!mounted) return;

      setState(() {
        plant = Plant(
          id: plant.id,
          userId: plant.userId,
          name: plant.name,
          type: plant.type,
          age: plant.age,
          height: height,
          location: plant.location,
          description: plant.description,
          imageUrl: plant.imageUrl,
        );
      });

      heightController.text = height.toString();
      leafCountController.clear();
      noteController.clear();
      imageUrlController.clear();

      showMessage('Catatan pertumbuhan berhasil disimpan.');
      await loadRecords();
    } catch (e) {
      if (!mounted) return;
      showMessage('Gagal menyimpan catatan pertumbuhan.');
      debugPrint('ERROR SAVE GROWTH RECORD: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> deleteRecord(GrowthRecord record) async {
    if (record.id == null) return;

    await DatabaseHelper.instance.deleteGrowthRecord(record.id!);

    if (!mounted) return;

    showMessage('Catatan pertumbuhan dihapus.');
    loadRecords();
  }

  Future<void> useInternetImageReference() async {
    final query = plant.name.trim().isNotEmpty ? plant.name : plant.type;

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

    showMessage('Foto pertumbuhan dari galeri sudah dipilih.');
  }

  Future<String> saveImageToAppFolder(XFile image) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory('${appDirectory.path}/growth_images');

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final extension = path.extension(image.path).isNotEmpty
        ? path.extension(image.path)
        : '.jpg';
    final fileName = 'growth_${DateTime.now().millisecondsSinceEpoch}$extension';
    final savedFile = File('${imageDirectory.path}/$fileName');

    await File(image.path).copy(savedFile.path);

    return savedFile.path;
  }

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
        title: const Text(
          'Detail Tanaman',
          style: TextStyle(
            color: Color(0xFF6D4350),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: loadRecords,
        color: const Color(0xFFE88AA5),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            buildPlantSummary(),
            const SizedBox(height: 24),
            buildCareTips(),
            const SizedBox(height: 24),
            buildGrowthForm(),
            const SizedBox(height: 24),
            buildGrowthHistory(),
          ],
        ),
      ),
    );
  }

  Widget buildPlantSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildPlantImage(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6D4350),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.type,
                      style: const TextStyle(
                        color: Color(0xFFE07191),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plant.location,
                      style: const TextStyle(
                        color: Color(0xFF80616B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          buildDetailRow(
            Icons.height,
            'Tinggi saat ini',
            '${plant.height} cm',
          ),
          buildDetailRow(
            Icons.calendar_today_outlined,
            'Umur',
            '${plant.age} bulan',
          ),
          const SizedBox(height: 10),
          Text(
            plant.description?.isNotEmpty == true
                ? plant.description!
                : 'Belum ada deskripsi tanaman.',
            style: const TextStyle(
              color: Color(0xFF80616B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPlantImage() {
    return PlantPhoto(
      source: plant.imageUrl,
      width: 90,
      height: 90,
      radius: 16,
      iconSize: 44,
    );
  }

  Widget buildDefaultImage() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.local_florist,
        color: Color(0xFFE88AA5),
        size: 44,
      ),
    );
  }

  Widget buildGrowthForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catat Pertumbuhan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6D4350),
            ),
          ),
          const SizedBox(height: 16),
          buildLabel('Tinggi (cm)'),
          buildTextField(
            controller: heightController,
            hintText: 'Contoh: 37.5',
            icon: Icons.height,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          const SizedBox(height: 16),
          buildLabel('Jumlah Daun'),
          buildTextField(
            controller: leafCountController,
            hintText: 'Contoh: 12',
            icon: Icons.eco_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          buildLabel('Catatan'),
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: buildInputDecoration(
              'Contoh: muncul tunas baru',
              Icons.notes_outlined,
            ),
          ),
          const SizedBox(height: 16),
          buildLabel('URL Foto Pertumbuhan'),
          buildTextField(
            controller: imageUrlController,
            hintText: 'https://contoh.com/foto.jpg',
            icon: Icons.image_outlined,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 12),
          buildImageButtons(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isSaving ? null : saveRecord,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE88AA5),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Simpan Catatan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCareTips() {
    final tips = plantTipService.getTips(
      name: plant.name,
      type: plant.type,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: Color(0xFFE9A83A),
                size: 25,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Tips & Trik Perawatan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...tips.map((tip) => buildTipItem(tip)).toList(),
        ],
      ),
    );
  }

  Widget buildTipItem(PlantCareTip tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4D8),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.lightbulb_outline,
              color: Color(0xFFE9A83A),
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: const TextStyle(
                    color: Color(0xFF6D4350),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tip.description,
                  style: const TextStyle(
                    color: Color(0xFF80616B),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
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

  Widget buildGrowthHistory() {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(
            color: Color(0xFFE88AA5),
          ),
        ),
      );
    }

    if (records.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'Belum ada catatan pertumbuhan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF9C6D79),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Riwayat Pertumbuhan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6D4350),
          ),
        ),
        const SizedBox(height: 14),
        ...records.map((record) => buildRecordCard(record)).toList(),
      ],
    );
  }

  Widget buildRecordCard(GrowthRecord record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildRecordImage(record),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDate(record.date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    buildMiniInfo(Icons.height, '${record.height} cm'),
                    buildMiniInfo(
                      Icons.eco_outlined,
                      '${record.leafCount} daun',
                    ),
                  ],
                ),
                if (record.note?.isNotEmpty == true) ...[
                  const SizedBox(height: 8),
                  Text(
                    record.note!,
                    style: const TextStyle(
                      color: Color(0xFF80616B),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => deleteRecord(record),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRecordImage(GrowthRecord record) {
    return PlantPhoto(
      source: record.imageUrl,
      width: 58,
      height: 58,
      radius: 12,
      iconSize: 28,
    );
  }

  Widget buildRecordDefaultImage() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.spa_outlined,
        color: Color(0xFFE88AA5),
      ),
    );
  }

  Widget buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: const Color(0xFFE88AA5),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: Color(0xFF6D4350),
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF80616B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMiniInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: const Color(0xFF9C6D79),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF80616B),
          ),
        ),
      ],
    );
  }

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

  Widget buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: buildInputDecoration(hintText, icon),
    );
  }

  InputDecoration buildInputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFFE88AA5),
      ),
      filled: true,
      fillColor: const Color(0xFFFFF9FB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }
}
