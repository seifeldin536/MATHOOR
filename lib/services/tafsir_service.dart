import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// التفسير الميسر من quranpedia.net، وبيتحفظ للقراءة من غير نت.
Future<String> fetchTafsir(int surah, int ayah) async {
  final prefs = await SharedPreferences.getInstance();
  final key = 'tafsir_${surah}_$ayah';
  final cached = prefs.getString(key);
  if (cached != null) return cached;

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(
      Uri.parse(
        'https://api.quranpedia.net/v2/ayahs/$surah:$ayah?tafsirs=2012',
      ),
    );
    final response = await request.close();
    if (response.statusCode != 200) throw const HttpException('tafsir');
    final json = jsonDecode(await response.transform(utf8.decoder).join());
    final text = json['data']['tafsirs'][0]['text'] as String;
    await prefs.setString(key, text);
    return text;
  } finally {
    client.close();
  }
}

void showTafsir(BuildContext context, Surah surah, int ayah) {
  final future = fetchTafsir(surah.number, ayah);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: FutureBuilder<String>(
          future: future,
          builder: (context, snapshot) => Column(
            children: [
              Text(
                'التفسير الميسر • ${surah.name} $ayah',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              if (snapshot.hasError)
                const Text('تعذر تحميل التفسير، اتأكد من الإنترنت')
              else if (!snapshot.hasData)
                const CircularProgressIndicator()
              else
                Text(
                  snapshot.data!,
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.9),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
