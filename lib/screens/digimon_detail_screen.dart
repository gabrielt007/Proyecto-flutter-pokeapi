import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

class DigimonDetailScreen extends StatefulWidget {
  const DigimonDetailScreen({
    super.key,
    required this.digimonId,
    required this.initialName,
    this.initialImage,
  });

  final dynamic digimonId;
  final String initialName;
  final String? initialImage;

  @override
  State<DigimonDetailScreen> createState() => _DigimonDetailScreenState();
}

class _DigimonDetailScreenState extends State<DigimonDetailScreen> {
  Map<String, dynamic>? _detailData;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDigimonDetail();
  }

  Future<void> _fetchDigimonDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final Uri url = Uri.parse(
      'https://digi-api.com/api/v1/digimon/${widget.digimonId}',
    );

    try {
      final http.Response response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception(
          'No se pudo cargar el detalle (HTTP ${response.statusCode}).',
        );
      }

      final Map<String, dynamic> decoded =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        _detailData = decoded;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error al consultar el detalle: $e';
      });
      debugPrint('Detail error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<String> _extractNames(dynamic rawList) {
    if (rawList is! List) {
      return const <String>[];
    }

    final List<String> result = <String>[];
    for (final entry in rawList) {
      if (entry is Map<String, dynamic>) {
        final String? name = entry['level']?.toString() ??
            entry['attribute']?.toString() ??
            entry['type']?.toString() ??
            entry['field']?.toString() ??
            entry['name']?.toString();
        if (name != null && name.trim().isNotEmpty) {
          result.add(name.trim());
        }
      } else if (entry is String && entry.trim().isNotEmpty) {
        result.add(entry.trim());
      }
    }
    return result;
  }

  String? _resolveImageUrl() {
    final String? detailImage = _detailData?['image'] as String?;
    if (detailImage != null && detailImage.isNotEmpty) {
      return detailImage;
    }

    final dynamic rawImages = _detailData?['images'];
    if (rawImages is List) {
      for (final item in rawImages) {
        if (item is Map<String, dynamic>) {
          final String? href = item['href'] as String?;
          if (href != null && href.isNotEmpty) {
            return href;
          }
        }
      }
    }

    return widget.initialImage;
  }

  @override
  Widget build(BuildContext context) {
    final String titleName =
        (_detailData?['name']?.toString() ?? widget.initialName).trim();
    final String? imageUrl = _resolveImageUrl();

    return Scaffold(
      appBar: AppBar(
        title: Text(titleName.isNotEmpty ? titleName : 'Detalle Digimon'),
      ),
      body: _buildBody(titleName, imageUrl),
    );
  }

  Widget _buildBody(String titleName, String? imageUrl) {
    if (_isLoading) {
      return const Center(
        child: DigimonLoadingIndicator(
          message: 'Cargando información detallada...',
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchDigimonDetail,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final Map<String, dynamic> detail = _detailData ?? <String, dynamic>{};
    final List<String> levels = _extractNames(detail['levels']);
    final List<String> types = _extractNames(detail['types']);
    final List<String> attributes = _extractNames(detail['attributes']);
    final List<String> fields = _extractNames(detail['fields']);
    final List<String> skills = _extractNames(detail['skills']);
    final String description =
        (detail['descriptions'] is List && (detail['descriptions'] as List).isNotEmpty)
            ? (((detail['descriptions'] as List).first as Map<String, dynamic>)['description']
                    ?.toString() ??
                '')
            : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    Image.network(
                      imageUrl,
                      height: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported, size: 72),
                    )
                  else
                    const Icon(Icons.image_not_supported, size: 72),
                  const SizedBox(height: 12),
                  Text(
                    titleName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Digimon #${widget.digimonId}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _InfoSectionCard(title: 'Niveles', items: levels),
          _InfoSectionCard(title: 'Tipos', items: types),
          _InfoSectionCard(title: 'Atributos', items: attributes),
          _InfoSectionCard(title: 'Campos', items: fields),
          _InfoSectionCard(title: 'Habilidades / Técnicas', items: skills),
          if (description.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Descripción',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(description),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  const _InfoSectionCard({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const Text('No disponible')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items
                    .map(
                      (item) => Chip(
                        label: Text(item),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}