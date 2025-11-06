import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../config/app_config.dart';
import '../services/tmdb_api.dart';
import '../models/movie.dart';
import 'detail_screen.dart';
import '../widgets/skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedDayIndex = 1; // marcas simples para los chips de fecha
  String _query = '';
  List<Movie>? _apiMovies;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    if (AppConfig.tmdbApiKey.isEmpty) {
      // sin API key, usamos datos locales
      setState(() {
        _apiMovies = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = TmdbApi(apiKey: AppConfig.tmdbApiKey);
      final list = await api.fetchPopularMovies();
      setState(() {
        _apiMovies = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
        _apiMovies = null; // fallback a mock
      });
    }
  }

  List<Movie> get _displayMovies {
    final q = _query.trim().toLowerCase();
    final src = _apiMovies ?? movies;
    if (q.isEmpty) return src;
    return src.where((m) {
      if (m.title.toLowerCase().contains(q)) return true;
      if (m.director.toLowerCase().contains(q)) return true;
      if (m.genres.any((g) => g.toLowerCase().contains(q))) return true;
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 36,
                  offset: Offset(0, 20),
                ),
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 60,
                  offset: Offset(0, 28),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Barra de búsqueda
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: Icon(
                        Icons.search,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Explora',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF4A4A4A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Películas destacadas',
                    style: const TextStyle(
                      color: Color(0xFF2E58FF),
                      fontWeight: FontWeight.w900,
                      fontSize: 34,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DateChips(
                    selectedIndex: selectedDayIndex,
                    onSelected: (i) => setState(() => selectedDayIndex = i),
                  ),
                  const SizedBox(height: 20),
                  if (_displayMovies.isEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Sin resultados',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_loading) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 16),
                  ]
                  else if (_error != null) ...[
                    Text('Error de API: $_error',
                        style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 380,
                    child: _loading
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 4,
                            separatorBuilder: (_, __) => const SizedBox(width: 16),
                            itemBuilder: (context, index) {
                              return _PosterSkeletonCard();
                            },
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _displayMovies.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 16),
                            itemBuilder: (context, index) {
                              final movie = _displayMovies[index];
                              return _MoviePosterCard(movie: movie);
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text('Tráilers',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF2E58FF),
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 100,
                    child: _loading
                        ? ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: 6,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: const SkeletonBox(
                                  width: 160,
                                  height: 100,
                                  borderRadius: 14,
                                  duration: Duration(milliseconds: 1000),
                                  highlightAlpha: 0.45,
                                  highlightWidth: 0.18,
                                ),
                              );
                            },
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _displayMovies.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final m = _displayMovies[index];
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: (m.backdropAsset != null)
                                    ? Image.asset(
                                        m.backdropAsset!,
                                        width: 160,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.network(
                                        m.backdropUrl.isNotEmpty
                                            ? m.backdropUrl
                                            : 'https://via.placeholder.com/160x100?text=No+Image',
                                        width: 160,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Image.network(
                                          'https://via.placeholder.com/160x100?text=No+Image',
                                          width: 160,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoviePosterCard extends StatelessWidget {
  const _MoviePosterCard({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
      ),
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 8),
            )
          ],
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: 'poster-${movie.id}',
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  child: (movie.posterAsset != null)
                      ? Image.asset(
                          movie.posterAsset!,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          movie.posterUrl.isNotEmpty
                              ? movie.posterUrl
                              : 'https://via.placeholder.com/240x360?text=No+Image',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.network(
                            'https://via.placeholder.com/240x360?text=No+Image',
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${movie.year} • ${movie.genres.join(', ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosterSkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 8),
          )
        ],
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              child: SkeletonBox(
                width: 240,
                height: 360,
                borderRadius: 24,
                duration: Duration(milliseconds: 1000),
                highlightAlpha: 0.45,
                highlightWidth: 0.20,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(
                  width: 180,
                  height: 16,
                  duration: Duration(milliseconds: 1000),
                  highlightAlpha: 0.45,
                  highlightWidth: 0.22,
                ),
                SizedBox(height: 8),
                SkeletonBox(
                  width: 140,
                  height: 14,
                  duration: Duration(milliseconds: 1000),
                  highlightAlpha: 0.45,
                  highlightWidth: 0.22,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateChips extends StatelessWidget {
  const _DateChips({required this.selectedIndex, required this.onSelected});
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = const [
      'Th 15',
      'Fr 16',
      'Sa 17',
      'Su 18',
      'Mo 19',
    ];
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          final bg = selected ? const Color(0xFFFF3D5B) : const Color(0xFFF1F2F6);
          final fg = selected ? Colors.white : Colors.black87;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              width: 72,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x33FF3D5B),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        )
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(labels[index].split(' ')[0],
                      style: TextStyle(color: fg, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(labels[index].split(' ')[1],
                      style: TextStyle(
                          color: fg, fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}