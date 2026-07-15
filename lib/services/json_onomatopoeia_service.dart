import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';

class JsonOnomatopoeiaService {
  static const String _dataPath = 'assets/data/onomatopoeia.json';
  Map<String, dynamic>? _cachedData;

  Future<Map<String, dynamic>> _getData() async {
    if (_cachedData != null) return _cachedData!;

    try {
      final String jsonString = await rootBundle.loadString(_dataPath);
      _cachedData = json.decode(jsonString);
      return _cachedData!;
    } catch (e) {
      print('Error loading JSON data: $e');
      return {};
    }
  }

  Future<List<Onomatopoeia>> loadOnomatopoeiaData() async {
    try {
      final data = await _getData();
      final List<dynamic> onomatopoeiaList = data['onomatopoeia'] ?? [];

      return onomatopoeiaList
          .map((json) => Onomatopoeia.fromJson(json))
          .toList();
    } catch (e) {
      print('Error parsing onomatopoeia data: $e');
      throw Exception('Failed to load onomatopoeia data');
    }
  }

  Future<Map<String, dynamic>> loadMetadata() async {
    final data = await _getData();
    return data['metadata'] ?? {};
  }
}
