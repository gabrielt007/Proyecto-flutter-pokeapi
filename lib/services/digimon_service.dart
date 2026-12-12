import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pokemonapi/models/digimon.dart';

class DigimonService {
  DigimonService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://digi-api.com/api/v1/digimon';
  final http.Client _client;

  Future<DigimonPageResult> fetchDigimonPage({
    required int page,
    required int pageSize,
  }) async {
    final Uri url = Uri.parse('$_baseUrl?page=$page&pageSize=$pageSize');
    final http.Response response = await _client.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'Error al cargar los Digimon (HTTP ${response.statusCode}).',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    int? totalPages;
    int? totalElements;
    final Map<String, dynamic>? pageable =
        data['pageable'] as Map<String, dynamic>?;
    if (pageable != null) {
      if (pageable['totalPages'] is int) {
        totalPages = pageable['totalPages'] as int;
      }
      if (pageable['totalElements'] is int) {
        totalElements = pageable['totalElements'] as int;
      }
    }

    final List<dynamic> content =
        data['content'] as List<dynamic>? ?? <dynamic>[];
    final List<Digimon> items = <Digimon>[];

    for (int i = 0; i < content.length; i++) {
      final dynamic rawItem = content[i];
      if (rawItem is Map<String, dynamic>) {
        items.add(Digimon.fromJson(rawItem, fallbackId: i + 1));
      }
    }

    return DigimonPageResult(
      items: items,
      totalPages: totalPages,
      totalElements: totalElements,
    );
  }

  Future<DigimonDetail> fetchDigimonDetail({
    required int id,
    required String fallbackName,
    String? fallbackImage,
  }) async {
    final Uri url = Uri.parse('$_baseUrl/$id');
    final http.Response response = await _client.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        'No se pudo cargar el detalle (HTTP ${response.statusCode}).',
      );
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;

    return DigimonDetail.fromJson(
      decoded,
      fallbackId: id,
      fallbackName: fallbackName,
      fallbackImage: fallbackImage,
    );
  }
}