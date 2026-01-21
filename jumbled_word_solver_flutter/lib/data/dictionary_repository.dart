import 'dart:convert';
import 'package:flutter/services.dart';

class DictionaryRepository {
  Future<List<String>> loadDictionary() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/words.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.cast<String>();
    } catch (e) {
      print('Error loading dictionary: $e');
      return [];
    }
  }
}
