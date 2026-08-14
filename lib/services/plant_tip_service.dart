import '../constants/plant_categories.dart';

class PlantTipService {
  List<PlantCareTip> getTips({
    required String name,
    required String type,
  }) {
    final keyword = '${name.toLowerCase()} ${type.toLowerCase()}';

    if (_containsAny(keyword, ['monstera', 'janda bolong'])) {
      return const [
        PlantCareTip('Cahaya', 'Letakkan di area terang tidak langsung. Sinar matahari siang bisa membuat daun terbakar.'),
        PlantCareTip('Penyiraman', 'Siram saat 2-3 cm permukaan media mulai kering. Jangan biarkan pot tergenang.'),
        PlantCareTip('Media', 'Gunakan media porous seperti campuran tanah, sekam, cocopeat, dan perlite.'),
        PlantCareTip('Perawatan', 'Bersihkan daun besar secara rutin agar fotosintesis tetap optimal.'),
      ];
    }

    if (_containsAny(keyword, ['sansevieria', 'lidah mertua', 'snake plant'])) {
      return const [
        PlantCareTip('Cahaya', 'Tahan cahaya rendah, tetapi tumbuh lebih baik di cahaya terang tidak langsung.'),
        PlantCareTip('Penyiraman', 'Siram sedikit saja saat media benar-benar kering. Tanaman ini mudah busuk jika terlalu basah.'),
        PlantCareTip('Media', 'Pakai media cepat kering seperti campuran tanah, pasir malang, dan sekam bakar.'),
        PlantCareTip('Perawatan', 'Hindari menyiram langsung ke tengah rumpun daun.'),
      ];
    }

    if (_containsAny(keyword, ['kaktus', 'cactus', 'sukulen', 'succulent'])) {
      return const [
        PlantCareTip('Cahaya', 'Butuh cahaya terang. Biasakan bertahap sebelum terkena matahari langsung lama.'),
        PlantCareTip('Penyiraman', 'Siram jarang tetapi menyeluruh, lalu tunggu media kering total.'),
        PlantCareTip('Media', 'Gunakan media sangat porous dengan pasir, pumice, atau perlite.'),
        PlantCareTip('Perawatan', 'Pot wajib memiliki lubang drainase agar akar tidak membusuk.'),
      ];
    }

    if (_containsAny(keyword, ['anggrek', 'orchid'])) {
      return const [
        PlantCareTip('Cahaya', 'Berikan cahaya terang tersaring. Hindari matahari langsung yang terlalu panas.'),
        PlantCareTip('Penyiraman', 'Siram saat akar terlihat keperakan atau media mulai kering.'),
        PlantCareTip('Media', 'Gunakan media khusus seperti pakis, arang, atau bark yang memberi ruang udara.'),
        PlantCareTip('Perawatan', 'Jaga sirkulasi udara dan hindari air mengendap di mahkota tanaman.'),
      ];
    }

    if (_containsAny(keyword, ['sirih gading', 'pothos', 'epipremnum'])) {
      return const [
        PlantCareTip('Cahaya', 'Cocok di cahaya sedang sampai terang tidak langsung. Variegasi lebih bagus dengan cahaya cukup.'),
        PlantCareTip('Penyiraman', 'Siram saat permukaan media mulai kering. Daun layu bisa jadi tanda haus.'),
        PlantCareTip('Media', 'Media ringan dan tidak padat membantu akar tumbuh sehat.'),
        PlantCareTip('Perawatan', 'Pangkas sulur agar tanaman lebih rimbun dan stek bisa ditanam kembali.'),
      ];
    }

    if (_containsAny(keyword, ['aloe', 'lidah buaya'])) {
      return const [
        PlantCareTip('Cahaya', 'Suka cahaya terang. Adaptasikan perlahan jika ingin ditempatkan di matahari langsung.'),
        PlantCareTip('Penyiraman', 'Biarkan media kering sebelum disiram lagi. Akar lidah buaya sensitif terhadap genangan.'),
        PlantCareTip('Media', 'Gunakan media mirip sukulen yang cepat mengering.'),
        PlantCareTip('Perawatan', 'Pisahkan anakan jika pot sudah terlalu penuh.'),
      ];
    }

    if (_containsAny(keyword, ['calathea', 'maranta'])) {
      return const [
        PlantCareTip('Cahaya', 'Butuh cahaya sedang tidak langsung. Daun mudah rusak di matahari langsung.'),
        PlantCareTip('Penyiraman', 'Jaga media sedikit lembap, tetapi tidak becek.'),
        PlantCareTip('Kelembapan', 'Suka kelembapan tinggi. Jauhkan dari angin AC yang kering.'),
        PlantCareTip('Perawatan', 'Gunakan air yang tidak terlalu keras jika ujung daun mudah cokelat.'),
      ];
    }

    if (_containsAny(keyword, ['pakis', 'fern'])) {
      return const [
        PlantCareTip('Cahaya', 'Tempatkan di cahaya teduh terang, bukan matahari langsung.'),
        PlantCareTip('Penyiraman', 'Media sebaiknya konsisten lembap. Jangan sampai kering total terlalu lama.'),
        PlantCareTip('Kelembapan', 'Pakis menyukai kelembapan udara tinggi dan sirkulasi baik.'),
        PlantCareTip('Perawatan', 'Pangkas daun kering agar tunas baru punya ruang tumbuh.'),
      ];
    }

    if (_containsAny(keyword, ['mawar', 'rose'])) {
      return const [
        PlantCareTip('Cahaya', 'Butuh matahari langsung beberapa jam sehari agar rajin berbunga.'),
        PlantCareTip('Penyiraman', 'Siram ke media, bukan ke bunga atau daun, untuk mengurangi risiko jamur.'),
        PlantCareTip('Nutrisi', 'Berikan pupuk berbunga secara berkala sesuai dosis.'),
        PlantCareTip('Perawatan', 'Pangkas bunga layu untuk merangsang bunga baru.'),
      ];
    }

    if (_containsAny(keyword, ['cabai', 'chili', 'tomat', 'tomato'])) {
      return const [
        PlantCareTip('Cahaya', 'Butuh matahari langsung 6 jam atau lebih agar kuat dan produktif.'),
        PlantCareTip('Penyiraman', 'Siram teratur, terutama saat berbunga dan berbuah. Hindari media terlalu kering.'),
        PlantCareTip('Nutrisi', 'Tambahkan kompos atau pupuk buah sesuai kebutuhan tanaman.'),
        PlantCareTip('Perawatan', 'Cek bawah daun rutin untuk mendeteksi hama lebih awal.'),
      ];
    }

    if (type == PlantCategories.medicinal) {
      return const [
        PlantCareTip('Cahaya', 'Sebagian besar tanaman obat butuh cahaya terang agar kandungan aromatik dan pertumbuhan daun baik.'),
        PlantCareTip('Penyiraman', 'Jaga media lembap ringan, tetapi hindari genangan agar akar tidak mudah busuk.'),
        PlantCareTip('Panen', 'Panen daun seperlunya dari bagian yang sehat agar tanaman tetap bisa tumbuh ulang.'),
        PlantCareTip('Keamanan', 'Pastikan identitas tanaman benar sebelum digunakan untuk kebutuhan herbal.'),
      ];
    }

    if (type == PlantCategories.edible) {
      return const [
        PlantCareTip('Cahaya', 'Tanaman buah dan sayur umumnya butuh matahari langsung minimal beberapa jam setiap hari.'),
        PlantCareTip('Penyiraman', 'Siram teratur, terutama saat tanaman berbunga, berbuah, atau cuaca panas.'),
        PlantCareTip('Nutrisi', 'Tambahkan kompos atau pupuk sesuai fase pertumbuhan agar hasil panen lebih baik.'),
        PlantCareTip('Pemantauan', 'Periksa hama di bawah daun dan batang muda secara rutin.'),
      ];
    }

    if (type == PlantCategories.ornamental) {
      return const [
        PlantCareTip('Cahaya', 'Letakkan di tempat terang tidak langsung agar warna dan bentuk daun tetap bagus.'),
        PlantCareTip('Penyiraman', 'Cek media sebelum menyiram. Terlalu sering menyiram bisa membuat akar rusak.'),
        PlantCareTip('Tampilan', 'Bersihkan daun dan pangkas bagian kering agar tanaman tetap rapi.'),
        PlantCareTip('Rotasi', 'Putar pot berkala agar pertumbuhan tanaman lebih seimbang.'),
      ];
    }

    return const [
      PlantCareTip('Cahaya', 'Letakkan di tempat terang tidak langsung, lalu amati respons daun selama beberapa hari.'),
      PlantCareTip('Penyiraman', 'Cek media sebelum menyiram. Siram saat bagian atas media mulai kering.'),
      PlantCareTip('Drainase', 'Pastikan pot memiliki lubang dan air tidak menggenang di dasar pot.'),
      PlantCareTip('Pemantauan', 'Catat tinggi, jumlah daun, warna daun, dan perubahan kondisi secara rutin.'),
    ];
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }
}

class PlantCareTip {
  final String title;
  final String description;

  const PlantCareTip(this.title, this.description);
}
