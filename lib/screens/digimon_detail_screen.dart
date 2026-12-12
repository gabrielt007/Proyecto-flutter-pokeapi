import 'package:material_ui/material_ui.dart';
import 'package:pokemonapi/models/digimon.dart';
import 'package:pokemonapi/services/digimon_service.dart';
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

class DigimonDetailScreen extends StatefulWidget {
  const DigimonDetailScreen({
    super.key,
    required this.digimonId,
    required this.initialName,
    this.initialImage,
    DigimonService? service,
  }) : _service = service;

  final int digimonId;
  final String initialName;
  final String? initialImage;
  final DigimonService? _service;

  @override
  State<DigimonDetailScreen> createState() => _DigimonDetailScreenState();
}

class _DigimonDetailScreenState extends State<DigimonDetailScreen> {
  late final DigimonService _service = widget._service ?? DigimonService();
  DigimonDetail? _detail;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final DigimonDetail detail = await _service.fetchDigimonDetail(
        id: widget.digimonId,
        fallbackName: widget.initialName,
        fallbackImage: widget.initialImage,
      );

      if (!mounted) return;
      setState(() {
        _detail = detail;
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

  @override
  Widget build(BuildContext context) {
    final String titleName = (_detail?.name ?? widget.initialName).trim();
    final String? imageUrl = _detail?.imageUrl ?? widget.initialImage;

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
                onPressed: _loadDetail,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final DigimonDetail? detail = _detail;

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
          _InfoSectionCard(
            title: 'Niveles',
            items: detail?.levels ?? const <String>[],
          ),
          _InfoSectionCard(
            title: 'Tipos',
            items: detail?.types ?? const <String>[],
          ),
          _InfoSectionCard(
            title: 'Atributos',
            items: detail?.attributes ?? const <String>[],
          ),
          _InfoSectionCard(
            title: 'Campos',
            items: detail?.fields ?? const <String>[],
          ),
          _InfoSectionCard(
            title: 'Habilidades / Técnicas',
            items: detail?.skills ?? const <String>[],
          ),
          if (detail != null && detail.description.isNotEmpty)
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
                    Text(detail.description),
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