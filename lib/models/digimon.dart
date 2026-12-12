class Digimon {
  const Digimon({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String? imageUrl;

  String get formattedName {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
  }

  factory Digimon.fromJson(Map<String, dynamic> json, {int fallbackId = 0}) {
    final dynamic rawId = json['id'];
    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? fallbackId;

    final String rawName = json['name']?.toString() ?? 'Sin nombre';
    String? resolvedImage = json['image'] as String?;

    final dynamic rawImages = json['images'];
    if ((resolvedImage == null || resolvedImage.isEmpty) && rawImages is List) {
      for (final item in rawImages) {
        if (item is Map<String, dynamic>) {
          final String? href = item['href'] as String?;
          if (href != null && href.isNotEmpty) {
            resolvedImage = href;
            break;
          }
        }
      }
    }

    return Digimon(
      id: parsedId,
      name: rawName,
      imageUrl: resolvedImage,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'image': imageUrl,
    };
  }
}

class DigimonDetail {
  const DigimonDetail({
    required this.id,
    required this.name,
    this.imageUrl,
    this.levels = const <String>[],
    this.types = const <String>[],
    this.attributes = const <String>[],
    this.fields = const <String>[],
    this.skills = const <String>[],
    this.description = '',
  });

  final int id;
  final String name;
  final String? imageUrl;
  final List<String> levels;
  final List<String> types;
  final List<String> attributes;
  final List<String> fields;
  final List<String> skills;
  final String description;

  factory DigimonDetail.fromJson(
    Map<String, dynamic> json, {
    required int fallbackId,
    required String fallbackName,
    String? fallbackImage,
  }) {
    final dynamic rawId = json['id'];
    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? fallbackId;

    final String parsedName =
        (json['name']?.toString().trim().isNotEmpty ?? false)
            ? json['name'].toString().trim()
            : fallbackName;

    String? resolvedImage = json['image'] as String?;
    final dynamic rawImages = json['images'];
    if ((resolvedImage == null || resolvedImage.isEmpty) && rawImages is List) {
      for (final item in rawImages) {
        if (item is Map<String, dynamic>) {
          final String? href = item['href'] as String?;
          if (href != null && href.isNotEmpty) {
            resolvedImage = href;
            break;
          }
        }
      }
    }
    resolvedImage ??= fallbackImage;

    String parsedDescription = '';
    final dynamic rawDescriptions = json['descriptions'];
    if (rawDescriptions is List && rawDescriptions.isNotEmpty) {
      final dynamic firstDesc = rawDescriptions.first;
      if (firstDesc is Map<String, dynamic>) {
        parsedDescription = firstDesc['description']?.toString().trim() ?? '';
      }
    }

    return DigimonDetail(
      id: parsedId,
      name: parsedName,
      imageUrl: resolvedImage,
      levels: _extractStringList(json['levels'], <String>['level', 'name']),
      types: _extractStringList(json['types'], <String>['type', 'name']),
      attributes: _extractStringList(
        json['attributes'],
        <String>['attribute', 'name'],
      ),
      fields: _extractStringList(json['fields'], <String>['field', 'name']),
      skills: _extractStringList(json['skills'], <String>['skill', 'name']),
      description: parsedDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'image': imageUrl,
      'levels': levels,
      'types': types,
      'attributes': attributes,
      'fields': fields,
      'skills': skills,
      'description': description,
    };
  }

  static List<String> _extractStringList(
    dynamic rawList,
    List<String> candidateKeys,
  ) {
    if (rawList is! List) {
      return const <String>[];
    }

    final List<String> values = <String>[];
    for (final entry in rawList) {
      if (entry is Map<String, dynamic>) {
        for (final String key in candidateKeys) {
          final String? candidate = entry[key]?.toString().trim();
          if (candidate != null && candidate.isNotEmpty) {
            values.add(candidate);
            break;
          }
        }
      } else if (entry is String && entry.trim().isNotEmpty) {
        values.add(entry.trim());
      }
    }
    return values;
  }
}

class DigimonPageResult {
  const DigimonPageResult({
    required this.items,
    this.totalPages,
    this.totalElements,
  });

  final List<Digimon> items;
  final int? totalPages;
  final int? totalElements;
}