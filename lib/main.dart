import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

void main() {
  runApp(const DigimonApp());
}

class DigimonApp extends StatelessWidget {
  const DigimonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digimon API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B00),
        ),
        useMaterial3: true,
      ),
      home: const DigimonList(),
    );
  }
}

class DigimonList extends StatefulWidget {
  const DigimonList({super.key});

  @override
  State<DigimonList> createState() => _DigimonListState();
}

class _DigimonListState extends State<DigimonList> {
  List<Map<String, dynamic>> _digimonList = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    fetchDigimon();
  }

  Future<void> fetchDigimon() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final url = Uri.parse(
      'https://digi-api.com/api/v1/digimon?page=0&pageSize=30',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Error al cargar los Digimon.');
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> content =
          data['content'] as List<dynamic>? ?? <dynamic>[];
      final List<Map<String, dynamic>> loadedDigimon = [];

      for (final rawItem in content) {
        if (rawItem is! Map<String, dynamic>) {
          continue;
        }

        final item = rawItem;
        final rawName = item['name'];
        final rawImage = item['image'];
        String? imageUrl = rawImage is String ? rawImage : null;
        final rawImages = item['images'];

        if ((imageUrl == null || imageUrl.isEmpty) && rawImages is List) {
          for (final rawImageData in rawImages) {
            if (rawImageData is Map<String, dynamic>) {
              final href = rawImageData['href'];
              if (href is String && href.isNotEmpty) {
                imageUrl = href;
                break;
              }
            }
          }
        }

        loadedDigimon.add(<String, dynamic>{
          'id': item['id'],
          'name': rawName is String ? rawName : 'Sin nombre',
          'image': imageUrl,
        });
      }

      if (!mounted) return;

      setState(() {
        _digimonList = loadedDigimon;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Error al cargar los Digimon: $e';
      });

      debugPrint('Error: $e');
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Digimon'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : fetchDigimon,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (_isLoading) {
      return const Center(
        child: DigimonLoadingIndicator(
          message: 'Sincronizando con Digi-API...',
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchDigimon,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _digimonList.length,
      itemBuilder: (context, index) {
        final Map<String, dynamic> digimon = _digimonList[index];
        final dynamic digimonId = digimon['id'] ?? (index + 1);
        final String? imageUrl = digimon['image'] as String?;

        return ListTile(
          leading: (imageUrl != null && imageUrl.isNotEmpty)
              ? Image.network(
                  imageUrl,
                  width: 60,
                  height: 60,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image_not_supported,
                    );
                  },
                )
              : const Icon(Icons.image_not_supported),
          title: Text(
            (digimon['name']?.toString() ?? '').toUpperCase(),
          ),
          subtitle: Text('Digimon #$digimonId'),
        );
      },
    );
  }
}
