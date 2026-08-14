import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/plant.dart';
import 'add_plant.dart';
import 'edit_plant.dart';
import 'plant_detail.dart';
import 'login.dart';
import '../widgets/plant_photo.dart';

class Home extends StatefulWidget {
  final int userId;

  const Home({
    super.key,
    required this.userId,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Plant> plants = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPlants();
  }

  // =========================
  // LOAD PLANTS
  // =========================

  Future<void> loadPlants() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.instance.getPlants(
        widget.userId,
      );

      final plantList = data.map((item) {
        return Plant(
          id: item['id'] as int?,
          userId: item['user_id'] as int,
          name: item['name'] as String,
          type: item['type'] as String,
          age: item['age'] as int,
          height: (item['height'] as num).toDouble(),
          location: item['location'] as String,
          description: item['description'] as String?,
          imageUrl: item['image_url'] as String?,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        plants = plantList;
      });

      // Menampilkan URL gambar di Debug Console.
      for (final plant in plantList) {
        debugPrint(
          'PLANT: ${plant.name} | IMAGE URL: "${plant.imageUrl}"',
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal mengambil data tanaman.');

      debugPrint('ERROR LOAD PLANTS: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =========================
  // ADD PLANT
  // =========================

  Future<void> openAddPlant() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPlant(
          userId: widget.userId,
        ),
      ),
    );

    loadPlants();
  }

  // =========================
  // EDIT PLANT
  // =========================

  Future<void> openEditPlant(Plant plant) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPlant(
          plant: plant,
        ),
      ),
    );

    loadPlants();
  }

  Future<void> openPlantDetail(Plant plant) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlantDetail(
          plant: plant,
        ),
      ),
    );

    loadPlants();
  }

  // =========================
  // LOGOUT
  // =========================

  void logout() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,

          title: const Text(
            'Logout',
            style: TextStyle(
              color: Color(0xFF6D4350),
              fontWeight: FontWeight.bold,
            ),
          ),

          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
            style: TextStyle(
              color: Color(0xFF80616B),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Color(0xFF9C6D79),
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Login(),
                  ),
                  (route) => false,
                );
              },
              child: const Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFFE07191),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // DELETE PLANT
  // =========================

  Future<void> deletePlant(Plant plant) async {
    try {
      await DatabaseHelper.instance.deletePlant(
        plant.id!,
      );

      if (!mounted) return;

      showMessage('Tanaman berhasil dihapus.');

      loadPlants();
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal menghapus tanaman.');

      debugPrint('ERROR DELETE PLANT: $e');
    }
  }

  // =========================
  // CONFIRM DELETE
  // =========================

  void confirmDelete(Plant plant) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,

          title: const Text(
            'Hapus Tanaman?',
            style: TextStyle(
              color: Color(0xFF6D4350),
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Text(
            'Apakah kamu yakin ingin menghapus "${plant.name}"?',
            style: const TextStyle(
              color: Color(0xFF80616B),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Color(0xFF9C6D79),
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context);
                deletePlant(plant);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // MESSAGE
  // =========================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FB),

      // =========================
      // APP BAR
      // =========================

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF9FB),
        elevation: 0,

        title: const Text(
          'My Plants 🌱',
          style: TextStyle(
            color: Color(0xFF6D4350),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed: loadPlants,
            icon: const Icon(
              Icons.refresh,
              color: Color(0xFF6D4350),
            ),
          ),

          IconButton(
            onPressed: logout,
            icon: const Icon(
              Icons.logout,
              color: Color(0xFF6D4350),
            ),
          ),

          const SizedBox(width: 5),
        ],
      ),

      // =========================
      // BODY
      // =========================

      body: RefreshIndicator(
        onRefresh: loadPlants,
        color: const Color(0xFFE88AA5),

        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFE88AA5),
                ),
              )
            : plants.isEmpty
                ? buildEmptyState()
                : buildPlantList(),
      ),

      // =========================
      // FLOATING BUTTON
      // =========================

      floatingActionButton: FloatingActionButton(
        onPressed: openAddPlant,

        backgroundColor: const Color(0xFFE88AA5),

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }

  // =========================
  // EMPTY STATE
  // =========================

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),

      children: [
        const SizedBox(height: 120),

        Center(
          child: Container(
            width: 100,
            height: 100,

            decoration: BoxDecoration(
              color: const Color(0xFFFBE4EA),
              borderRadius: BorderRadius.circular(30),
            ),

            child: const Icon(
              Icons.local_florist_outlined,
              size: 55,
              color: Color(0xFFE88AA5),
            ),
          ),
        ),

        const SizedBox(height: 25),

        const Center(
          child: Text(
            'Belum Ada Tanaman',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6D4350),
            ),
          ),
        ),

        const SizedBox(height: 8),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 45),
          child: Text(
            'Yuk tambahkan tanaman pertamamu dan mulai mencatat perkembangannya.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF9C6D79),
            ),
          ),
        ),

        const SizedBox(height: 25),

        Center(
          child: ElevatedButton.icon(
            onPressed: openAddPlant,

            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),

            label: const Text(
              'Tambah Tanaman',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE88AA5),
              elevation: 0,

              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 13,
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

  // =========================
  // PLANT LIST
  // =========================

  Widget buildPlantList() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),

      padding: const EdgeInsets.all(20),

      children: [
        const Text(
          'Tanaman Saya',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6D4350),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '${plants.length} tanaman tersimpan',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF9C6D79),
          ),
        ),

        const SizedBox(height: 20),

        ...plants.map(
          (plant) => buildPlantCard(plant),
        ),
      ],
    );
  }

  // =========================
  // PLANT CARD
  // =========================

  Widget buildPlantCard(Plant plant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      padding: const EdgeInsets.all(15),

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

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // =========================
          // IMAGE
          // =========================

          buildPlantImage(plant),

          const SizedBox(width: 14),

          // =========================
          // INFORMATION
          // =========================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  plant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  plant.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFE07191),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 12,
                  runSpacing: 5,

                  children: [
                    buildSmallInfo(
                      Icons.height,
                      '${plant.height} cm',
                    ),

                    buildSmallInfo(
                      Icons.calendar_today_outlined,
                      '${plant.age} bulan',
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Color(0xFF9C6D79),
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        plant.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF80616B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // =========================
          // MENU
          // =========================

          PopupMenuButton<String>(
            padding: EdgeInsets.zero,

            icon: const Icon(
              Icons.more_vert,
              color: Color(0xFF9C6D79),
            ),

            onSelected: (value) {
              if (value == 'detail') {
                openPlantDetail(plant);
              }

              if (value == 'edit') {
                openEditPlant(plant);
              }

              if (value == 'delete') {
                confirmDelete(plant);
              }
            },

            itemBuilder: (context) {
              return [
                const PopupMenuItem(
                  value: 'detail',

                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Color(0xFFE88AA5),
                      ),

                      SizedBox(width: 10),

                      Text('Detail'),
                    ],
                  ),
                ),

                const PopupMenuItem(
                  value: 'edit',

                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        color: Color(0xFFE88AA5),
                      ),

                      SizedBox(width: 10),

                      Text('Edit'),
                    ],
                  ),
                ),

                const PopupMenuItem(
                  value: 'delete',

                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),

                      SizedBox(width: 10),

                      Text('Hapus'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }

  // =========================
  // SMALL INFORMATION
  // =========================

  Widget buildSmallInfo(
    IconData icon,
    String text,
  ) {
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

  // =========================
  // PLANT IMAGE
  // =========================

  Widget buildPlantImage(Plant plant) {
    return PlantPhoto(
      source: plant.imageUrl,
      width: 82,
      height: 82,
      radius: 15,
      iconSize: 42,
    );
  }

  // =========================
  // DEFAULT IMAGE
  // =========================

  Widget buildDefaultPlantImage() {
    return Container(
      width: 82,
      height: 82,

      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(15),
      ),

      child: const Icon(
        Icons.local_florist,
        size: 42,
        color: Color(0xFFE88AA5),
      ),
    );
  }

  // =========================
  // PLANT DETAIL
  // =========================

  void showPlantDetail(Plant plant) {
    showModalBottomSheet(
      context: context,

      backgroundColor: Colors.white,

      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,

                    decoration: BoxDecoration(
                      color: const Color(0xFFF0D5DD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: buildPlantImageLarge(plant),
                ),

                const SizedBox(height: 20),

                Text(
                  plant.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  plant.type,
                  style: const TextStyle(
                    color: Color(0xFFE07191),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 20),

                buildDetailRow(
                  Icons.height,
                  'Tinggi',
                  '${plant.height} cm',
                ),

                buildDetailRow(
                  Icons.calendar_today_outlined,
                  'Umur',
                  '${plant.age} bulan',
                ),

                buildDetailRow(
                  Icons.location_on_outlined,
                  'Lokasi',
                  plant.location,
                ),

                const SizedBox(height: 15),

                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4350),
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  plant.description?.isNotEmpty == true
                      ? plant.description!
                      : 'Tidak ada deskripsi.',
                  style: const TextStyle(
                    color: Color(0xFF80616B),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================
  // LARGE IMAGE
  // =========================

  Widget buildPlantImageLarge(Plant plant) {
    return PlantPhoto(
      source: plant.imageUrl,
      width: 180,
      height: 180,
      radius: 20,
      iconSize: 80,
    );
  }

  // =========================
  // DEFAULT LARGE IMAGE
  // =========================

  Widget buildDefaultLargeImage() {
    return Container(
      width: 180,
      height: 180,

      decoration: BoxDecoration(
        color: const Color(0xFFFBE4EA),
        borderRadius: BorderRadius.circular(20),
      ),

      child: const Icon(
        Icons.local_florist,
        size: 80,
        color: Color(0xFFE88AA5),
      ),
    );
  }

  // =========================
  // DETAIL ROW
  // =========================

  Widget buildDetailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFFE88AA5),
          ),

          const SizedBox(width: 12),

          SizedBox(
            width: 70,

            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF9C6D79),
              ),
            ),
          ),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF6D4350),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
