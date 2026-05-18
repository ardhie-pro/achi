import 'dart:convert';
import 'package:http/http.dart' as http;

enum BobaMode { genZ, millennial }

const Map<BobaMode, Map<String, String>> bobaDictionaries = {
  BobaMode.genZ: {
    "wkwk": "haha",
    "wkwkwk": "hahaha",
    "mabar": "main bareng",
    "gercep": "cepetan",
    "p": "permisi",
    "gabut": "nggak ada kerjaan",
    "baper": "kesal",
    "santuy": "santai aja",
    "kuy": "ayo",
    "klow": "kalau",
    "klo": "kalau",
    "ootd": "baju hari ini",
    "fomo": "takut ketinggalan",
    "spill": "ceritain dong",
    "ghosting": "hilang tiba-tiba",
    "toxic": "bikin sakit hati",
    "vibes": "suasananya",
    "slay": "keren banget",
    "btw": "ngomong-ngomong",
    "fyi": "buat info aja",
    "tbh": "jujur aja",
    "red flag": "tanda bahaya",
    "green flag": "tanda bagus",
    "beige flag": "aneh tapi nggak masalah",
    "asbun": "asal ngomong",
    "njir": "astaga",
    "anjir": "ya ampun",
    "gaskeun": "ayo berangkat",
    "kepo": "pengen tau terus",
    "bokap": "bapak",
    "nyokap": "ibu",
    "receh": "murahan",
    "skuy": "yuk",
    "mager": "males gerak",
    "ambyar": "hancur",
    "lit": "keren",
    "sus": "curiga",
    "bestie": "sahabat",
    "zonk": "gagal",
    "otw": "lagi jalan",
    "asap": "secepetnya",
  },
  BobaMode.millennial: {
    "wkwk": "tertawa",
    "wkwkwk": "tertawa sopan",
    "mabar": "main bersama-sama",
    "gercep": "gerak cepat ya",
    "p": "permisi kak",
    "gabut": "sedang tidak ada pekerjaan",
    "baper": "terbawa perasaan",
    "santuy": "santai saja",
    "kuy": "ayo berangkat",
    "klow": "kalau",
    "klo": "kalau",
    "ootd": "pakaian yang dikenakan hari ini",
    "fomo": "takut ketinggalan informasi atau acara",
    "spill": "ceritakan",
    "ghosting": "menghilang tanpa memberikan kabar",
    "toxic": "hubungan atau perilaku yang tidak sehat",
    "vibes": "suasana atau aura",
    "slay": "tampil sangat menarik",
    "btw": "ngomong-ngomong",
    "fyi": "untuk informasi Anda",
    "tbh": "sejujurnya",
    "red flag": "tanda peringatan, ciri-ciri yang perlu diwaspadai",
    "green flag": "tanda positif, indikator perilaku yang baik",
    "beige flag": "kebiasaan unik yang tidak berbahaya namun sedikit aneh",
    "asbun": "berbicara tanpa dasar yang jelas atau sembarangan",
    "njir": "ungkapan rasa kaget atau terkejut",
    "anjir": "ungkapan terkejut atau heran",
    "gaskeun": "ayo segera berangkat",
    "kepo": "terlalu ingin tahu urusan orang lain",
    "bokap": "sebutan untuk ayah",
    "nyokap": "sebutan untuk ibu",
    "receh": "tidak bernilai atau murah",
    "skuy": "ayo segera pergi",
    "mager": "malas untuk bergerak",
    "ambyar": "hancur atau rusak total",
    "lit": "sangat keren atau menarik",
    "sus": "terlihat mencurigakan",
    "bestie": "sahabat karib",
    "zonk": "gagal atau tidak sesuai harapan",
    "otw": "sedang dalam perjalanan menuju lokasi",
    "asap": "sesegera mungkin",
  },
};

/// Mengecek apakah ada kata yang tidak ada di kamus
bool hasUnknownWords(String input, BobaMode mode) {
  if (input.trim().isEmpty) return false;

  final dictionary = bobaDictionaries[mode]!;
  String lowerInput = input.toLowerCase();

  // Pertama cek apakah seluruh input atau frasa multi-kata ada di kamus
  for (String key in dictionary.keys) {
    if (lowerInput.contains(key.toLowerCase())) {
      // Jika ada frasa yang match, replace dengan placeholder
      lowerInput = lowerInput.replaceAll(key.toLowerCase(), '__FOUND__');
    }
  }

  // Cek juga untuk wkwk variations
  lowerInput = lowerInput.replaceAll(RegExp(r'\bw[kw]+k\b', caseSensitive: false), '__FOUND__');

  // Hapus semua yang sudah ditemukan dan tanda baca
  lowerInput = lowerInput.replaceAll('__FOUND__', '');
  lowerInput = lowerInput.replaceAll(RegExp(r'[^\w\s]'), '');
  lowerInput = lowerInput.trim();

  // Jika masih ada kata tersisa setelah semua yang dikenal dihapus,
  // berarti ada kata yang tidak dikenal
  if (lowerInput.isNotEmpty) {
    // Cek apakah kata tersisa bukan kata umum (a, the, di, ke, dll)
    final commonWords = ['a', 'an', 'the', 'di', 'ke', 'dari', 'dan', 'atau', 'yang', 'untuk', 'dengan', 'pada', 'ini', 'itu', 'ada', 'yuk', 'nih', 'dong', 'deh', 'sih'];
    final remainingWords = lowerInput.split(RegExp(r'\s+'));

    for (String word in remainingWords) {
      if (word.isNotEmpty && !commonWords.contains(word)) {
        return true; // Ada kata tidak dikenal
      }
    }
  }

  return false;
}

String translateText(String input, BobaMode mode) {
  if (input.trim().isEmpty) return "";

  final dictionary = bobaDictionaries[mode]!;
  String result = input;

  // Handle wkwk variations with Regex (matches wkwk, wkwkwk, etc)
  final wkwkRegex = RegExp(r'\bw[kw]+k\b', caseSensitive: false);
  result = result.replaceAllMapped(wkwkRegex, (match) {
    String original = match.group(0)!;
    if (mode == BobaMode.genZ) {
      return "hahah" + "ah" * (original.length ~/ 4);
    } else {
      return "tertawa";
    }
  });

  // Sort keys by length descending to avoid partial matches (e.g., 'baper' before 'bap')
  List<String> keys = dictionary.keys.toList();
  keys.sort((a, b) => b.length.compareTo(a.length));

  // Translate other words using word boundaries
  for (String key in keys) {
    final wordRegex = RegExp('\\b$key\\b', caseSensitive: false);
    result = result.replaceAllMapped(wordRegex, (match) {
      return dictionary[key]!;
    });
  }

  return result;
}

String summarizeText(String input, BobaMode mode) {
  if (input.trim().isEmpty) return "Tidak ada teks untuk disimpulkan.";

  // Terjemahkan slang dulu agar lebih mudah dipahami 'AI'
  String translated = translateText(input, mode);

  // Mencari pola waktu/tanggal sederhana
  final timeRegex = RegExp(
    r'\b(jam|pukul|jam:)\s?(\d{1,2}[:.]\d{2}|\d{1,2})\b',
    caseSensitive: false,
  );
  final dateRegex = RegExp(
    r'\b(besok|nanti|hari ini|senin|selasa|rabu|kamis|jumat|sabtu|minggu)\b',
    caseSensitive: false,
  );

  String timeMatch = timeRegex.firstMatch(translated)?.group(0) ?? "";
  String dateMatch =
      dateRegex.firstMatch(translated)?.group(0) ?? "hari ini/nanti";

  // Skenario simulasi kesimpulan
  if (translated.toLowerCase().contains("rapat") ||
      translated.toLowerCase().contains("meeting")) {
    return "📌 KESIMPULAN: Ada jadwal rapat $dateMatch ${timeMatch.isNotEmpty ? 'pada $timeMatch' : ''}. Jangan lupa untuk bersiap! ✨";
  } else if (translated.toLowerCase().contains("makan") ||
      translated.toLowerCase().contains("ayo")) {
    return "🍴 KESIMPULAN: Ada ajakan untuk bertemu atau makan bersama $dateMatch. 🔥";
  } else if (translated.toLowerCase().contains("tugas") ||
      translated.toLowerCase().contains("kerja")) {
    return "📝 KESIMPULAN: Ada tugas atau pekerjaan yang harus diselesaikan $dateMatch. Semangat! 💪";
  }

  // Jika tidak ada keyword khusus, berikan ringkasan umum
  return "💡 RINGKASAN: Pesan ini membahas tentang '${translated.length > 30 ? translated.substring(0, 30) + "..." : translated}'.";
}

/// Helper function untuk memanggil Ollama AI API
Future<String> _callOllamaAI(String prompt) async {
  const String ollamaUrl = "https://ollama.com/api/generate";
  const String apiKey = "e1b93271885845c9802a4ce12d69ae5f.nh0S-9_h9PILPIrVGbsniCyH";

  try {
    final response = await http
        .post(
          Uri.parse(ollamaUrl),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $apiKey",
          },
          body: jsonEncode({
            "model": "gpt-oss:20b-cloud",
            "prompt": prompt,
            "stream": false,
          }),
        )
        .timeout(const Duration(minutes: 3));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['response'] ?? "Tidak ada respon dari AI.";
    } else {
      return "ERROR_STATUS_${response.statusCode}";
    }
  } catch (e) {
    return "ERROR_EXCEPTION: $e";
  }
}

/// Fungsi untuk translate menggunakan AI jika kata tidak ada di kamus
Future<String> translateWithAI(String input, BobaMode mode) async {
  if (input.trim().isEmpty) return "Teks kosong.";

  final String targetStyle = mode == BobaMode.genZ
      ? "bahasa Indonesia yang santai namun mudah dipahami oleh generasi Millennial dan orang tua"
      : "bahasa Indonesia formal dan sopan yang mudah dipahami semua kalangan";

  final String prompt = "Jelaskan arti dari kata/istilah/slang Gen Z '$input' dalam $targetStyle. Jelaskan dengan bahasa yang sederhana, jelas, dan tidak menggunakan slang/istilah Gen Z lainnya. Berikan penjelasan yang mudah dipahami tentang maksudnya apa. Langsung jawab penjelasannya saja tanpa diawali 'Arti dari...' atau 'Istilah ini berarti...'.";

  final String result = await _callOllamaAI(prompt);

  if (result.startsWith("ERROR_STATUS")) {
    return "❌ Gagal menerjemahkan (${result.replaceFirst('ERROR_STATUS_', 'Status: ')}).";
  } else if (result.startsWith("ERROR_EXCEPTION")) {
    return "❌ Error: Gagal menghubungi AI. (${result.replaceFirst('ERROR_EXCEPTION: ', '')})";
  }

  return "🤖 $result";
}

Future<String> getAISummary(String input, BobaMode mode) async {
  if (input.trim().isEmpty) return "Teks kosong.";

  // Terjemahkan slang dulu agar AI lebih paham konteksnya
  String translatedText = translateText(input, mode);

  final String prompt = "Ringkas teks berikut dalam satu kalimat pendek dan informatif. Gunakan bahasa Indonesia yang mudah dipahami semua kalangan, hindari penggunaan slang atau istilah gaul. Teks: $translatedText";

  final String result = await _callOllamaAI(prompt);

  if (result.startsWith("ERROR_STATUS")) {
    return "Gagal konek ke Ollama Cloud (${result.replaceFirst('ERROR_STATUS_', 'Status: ')}).";
  } else if (result.startsWith("ERROR_EXCEPTION")) {
    return "Error AI: Gagal menghubungi Ollama Cloud. (Detail: ${result.replaceFirst('ERROR_EXCEPTION: ', '')})";
  }

  return "🤖 AI: $result";
}
