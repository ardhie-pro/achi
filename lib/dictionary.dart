import 'dart:convert';
import 'package:http/http.dart' as http;

enum BobaMode { genZ, millennial }

const Map<BobaMode, Map<String, String>> bobaDictionaries = {
  BobaMode.genZ: {
    "wkwk": "haha",
    "wkwkwk": "hahaha",
    "mabar": "push rank bareng",
    "gercep": "sat set sat set",
    "p": "ping",
    "gabut": "kosong",
    "baper": "overthinking parah",
    "santuy": "chill aja",
    "kuy": "gas",
    "klow": "kalau",
    "klo": "kalau",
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
  },
};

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

  // If no changes were made and it's just one word not in dictionary, return the help message
  if (result == input && !input.contains(" ")) {
    return "Kata '$input' belum terdaftar di mode ${mode == BobaMode.genZ ? 'Gen Z' : 'Millennial'}.";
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
    return "📌 KESIMPULAN: Ada rapat $dateMatch ${timeMatch.isNotEmpty ? 'pada $timeMatch' : ''}. Jangan lupa bersiap! ✨";
  } else if (translated.toLowerCase().contains("makan") ||
      translated.toLowerCase().contains("kuy")) {
    return "🍴 KESIMPULAN: Ada ajakan nongkrong/makan $dateMatch. Gas terus! 🔥";
  } else if (translated.toLowerCase().contains("tugas") ||
      translated.toLowerCase().contains("kerja")) {
    return "📝 KESIMPULAN: Ada tugas/pekerjaan yang harus kelar $dateMatch. Semangat! 💪";
  }

  // Jika tidak ada keyword khusus, berikan ringkasan umum
  return "💡 RINGKASAN: Teks ini membahas tentang '${translated.length > 30 ? translated.substring(0, 30) + "..." : translated}'.";
}

Future<String> getAISummary(String input, BobaMode mode) async {
  if (input.trim().isEmpty) return "Teks kosong.";

  const String ollamaUrl = "https://ollama.com/api/generate";
  const String apiKey = "e1b93271885845c9802a4ce12d69ae5f.nh0S-9_h9PILPIrVGbsniCyH";

  try {
    // Terjemahkan slang dulu agar AI lebih paham konteksnya
    String translatedText = translateText(input, mode);

    final response = await http
        .post(
          Uri.parse(ollamaUrl),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $apiKey",
          },
          body: jsonEncode({
            "model": "gpt-oss:20b-cloud",
            "prompt":
                "Ringkas teks berikut dalam satu kalimat pendek dan informatif dalam Bahasa Indonesia: $translatedText",
            "stream": false,
          }),
        )
        .timeout(const Duration(minutes: 3)); // Naikkan jadi 3 menit biar lebih sabar

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return "🤖 AI: ${data['response']}";
    } else {
      return "Gagal konek ke Ollama Cloud (Status: ${response.statusCode}).";
    }
  } catch (e) {
    return "Error AI: Gagal menghubungi Ollama Cloud. (Detail: $e)";
  }
}
