import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';

  // NOTE: Ganti dengan API key asli Anda
  // Dapatkan di: https://console.anthropic.com
  static const String _apiKey = 'sk-ant-api03-GANTI_DENGAN_API_KEY_ASLI';

  // Knowledge base lokal sebagai fallback
  static final Map<String, String> _knowledgeBase = {
    'skkm':
        'SKKM (Satuan Kredit Kegiatan Mahasiswa) adalah program di ITB STIKOM BALI yang mengakui partisipasi mahasiswa dalam berbagai kegiatan di luar akademik. SKKM bertujuan untuk mengembangkan karakter dan kompetensi mahasiswa melalui keterlibatan dalam organisasi, kepanitiaan, seminar, lomba, dan kegiatan lainnya.',
    'poin':
        'Minimum poin SKKM untuk lulus adalah 60 poin per semester. Poin dihitung berdasarkan tingkat kegiatan: Lokal (1-3 poin), Nasional (4-8 poin), Internasional (6-15 poin). Setiap kegiatan memerlukan sertifikat yang sah untuk verifikasi.',
    'verifikasi':
        'Proses verifikasi membutuhkan waktu 3-7 hari kerja. Admin akan memeriksa sertifikat asli, kelengkapan data, dan kesesuaian dengan kriteria SKKM. Status dapat dilihat di aplikasi. Jika ditolak, silakan perbaiki dan upload ulang.',
    'kegiatan':
        'Jenis kegiatan SKKM yang diakui: Organisasi (pengurus), Kepanitiaan, Seminar/Workshop, Lomba, Magang, Publikasi Ilmiah, Bakti Sosial, Pelatihan Profesional, Pertukaran Pelajar, dan Kegiatan Akademik Ekstrakurikuler.',
    'upload':
        'Untuk upload sertifikat: 1) Buka menu "Upload Sertifikat" 2) Pilih kegiatan yang ingin diverifikasi 3) Upload file sertifikat (PDF, JPG, PNG) 4) Isi nama file dengan jelas 5) Klik simpan. Pastikan sertifikat jelas dan asli.',
  };

  static String _generateResponse(String userMessage) {
    final message = userMessage.toLowerCase();

    if (message.contains('skkm') &&
        (message.contains('apa') || message.contains('itu'))) {
      return _knowledgeBase['skkm']!;
    }

    if (message.contains('poin') &&
        (message.contains('minimum') || message.contains('berapa'))) {
      return _knowledgeBase['poin']!;
    }

    if (message.contains('verifikasi') || message.contains('berapa lama')) {
      return _knowledgeBase['verifikasi']!;
    }

    if ((message.contains('kegiatan') && message.contains('apa')) ||
        message.contains('jenis kegiatan')) {
      return _knowledgeBase['kegiatan']!;
    }

    if (message.contains('upload') ||
        (message.contains('cara') && message.contains('sertifikat'))) {
      return _knowledgeBase['upload']!;
    }

    if (message.contains('lulus') || message.contains('target')) {
      return 'Untuk mencapai target poin SKKM, saya rekomendasikan:\n\n'
          '1. Aktif di minimal 2 organisasi\n'
          '2. Ikuti 2-3 kepanitiaan per semester\n'
          '3. Hadiri 3-4 seminar/workshop\n'
          '4. Ikuti 1-2 kompetisi jika memungkinkan\n\n'
          'Dengan kombinasi ini, Anda bisa mencapai 60+ poin dengan mudah!';
    }

    if (message.contains('masalah') ||
        message.contains('error') ||
        message.contains('tidak bisa')) {
      return 'Saya siap membantu! Mohon jelaskan masalah yang Anda hadapi secara lebih detail. '
          'Apakah terkait dengan:\n'
          '- Upload sertifikat?\n'
          '- Perhitungan poin?\n'
          '- Status verifikasi?\n'
          '- Pengisian data kegiatan?\n\n'
          'Saya akan berusaha membantu Anda!';
    }

    if (message.contains('syarat') ||
        message.contains('kriteria') ||
        message.contains('persyaratan')) {
      return 'Kriteria kegiatan SKKM yang diterima:\n\n'
          '1. Ada sertifikat asli atau scan berkualitas\n'
          '2. Durasi kegiatan minimal sesuai standar\n'
          '3. Nama peserta jelas tertera di sertifikat\n'
          '4. Kegiatan dari lembaga/organisasi terpercaya\n'
          '5. Tidak tumpang tindih dengan kegiatan lain\n'
          '6. Sesuai dengan kategori SKKM yang ditentukan\n\n'
          'Apa ada pertanyaan spesifik?';
    }

    return 'Terima kasih atas pertanyaannya! 😊\n\n'
        'Saya adalah asisten AI e-SKKM yang siap membantu Anda dengan:\n\n'
        '📚 Informasi SKKM dan perhitungan poin\n'
        '📤 Panduan upload sertifikat\n'
        '✅ Prosedur verifikasi\n'
        '💡 Tips mencapai target poin\n'
        '📋 Jenis kegiatan yang diakui\n\n'
        'Silakan tanyakan lebih spesifik agar saya bisa membantu lebih baik!';
  }

  static Future<String> chat({
    required String userMessage,
    required List<Map<String, String>> history,
    String? systemContext,
  }) async {
    // Jika API key masih placeholder, langsung pakai local response
    if (_apiKey.contains('GANTI_DENGAN') || _apiKey.contains('placeholder')) {
      return _generateResponse(userMessage);
    }

    try {
      final messages = [
        ...history.map((h) => {
              'role': h['role']!,
              'content': h['content']!,
            }),
        {'role': 'user', 'content': userMessage},
      ];

      final systemPrompt = systemContext ??
          '''Anda adalah Asisten AI e-SKKM ITB STIKOM BALI yang membantu mahasiswa dalam:
1. Memahami sistem SKKM (Satuan Kredit Kegiatan Mahasiswa)
2. Memberikan panduan pengisian kegiatan dan upload sertifikat
3. Menjawab pertanyaan tentang jenis kegiatan dan poin SKKM
4. Memberikan saran untuk mencapai target poin SKKM
5. Menjelaskan prosedur verifikasi kegiatan

Informasi penting:
- Minimum poin SKKM untuk lulus: 60 poin
- Kategori kegiatan: Organisasi, Kepanitiaan, Seminar, Lomba, Magang, Publikasi, dll
- Tingkat kegiatan: Lokal (1-3 poin), Nasional (4-8 poin), Internasional (6-15 poin)

Jawab dalam Bahasa Indonesia yang ramah, jelas, dan membantu.''';

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-haiku-4-5-20251001',
          'max_tokens': 1000,
          'system': systemPrompt,
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['content'][0]['text'] as String;
      } else {
        // Fallback ke local response jika API error
        return _generateResponse(userMessage);
      }
    } catch (e) {
      // Fallback ke local response jika ada exception
      return _generateResponse(userMessage);
    }
  }

  static Future<Map<String, dynamic>> analyzeKegiatan({
    required String namaKegiatan,
    required String kategori,
    required String tingkat,
    required String peran,
    required String deskripsi,
  }) async {
    try {
      int estimasiPoin = 2;

      if (tingkat.toLowerCase() == 'nasional') {
        estimasiPoin = 5;
      } else if (tingkat.toLowerCase() == 'internasional') {
        estimasiPoin = 10;
      } else {
        estimasiPoin = 2;
      }

      if (peran.toLowerCase().contains('ketua') ||
          peran.toLowerCase().contains('koordinator')) {
        estimasiPoin += 1;
      }

      int kelengkapan = 60;
      if (namaKegiatan.length > 10) kelengkapan += 10;
      if (deskripsi.length > 30) kelengkapan += 15;
      if (peran.isNotEmpty) kelengkapan += 10;
      if (kategori.isNotEmpty) kelengkapan += 5;
      kelengkapan = kelengkapan.clamp(0, 100);

      String saran = 'Data cukup lengkap.';
      if (deskripsi.length < 20) {
        saran =
            'Tambahkan deskripsi lebih detail tentang kontribusi Anda dalam kegiatan ini.';
      }

      List<String> dokumen = ['Sertifikat kehadiran'];
      if (kategori.toLowerCase().contains('organisasi')) {
        dokumen.add('SK pengangkatan');
      }
      if (tingkat.toLowerCase() == 'nasional' ||
          tingkat.toLowerCase() == 'internasional') {
        dokumen.add('Dokumentasi kegiatan (foto/video)');
      }

      return {
        'estimasi_poin': estimasiPoin,
        'kelengkapan_data': kelengkapan,
        'saran': saran,
        'dokumen_diperlukan': dokumen,
        'catatan':
            'Pastikan semua dokumen asli atau scan berkualitas tinggi. Proses verifikasi membutuhkan waktu 3-7 hari kerja.',
      };
    } catch (e) {
      return {
        'estimasi_poin': 3,
        'kelengkapan_data': 70,
        'saran': 'Lengkapi deskripsi kegiatan dengan lebih detail.',
        'dokumen_diperlukan': ['Sertifikat kehadiran', 'Foto kegiatan'],
        'catatan': 'Pastikan sertifikat asli atau scan berkualitas tinggi.',
      };
    }
  }
}