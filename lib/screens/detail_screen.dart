import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/movie.dart';
import '../config/app_config.dart';
import '../services/tmdb_api.dart';
import '../widgets/skeleton.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.movie});
  final Movie movie;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Movie _movie;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    if (AppConfig.tmdbApiKey.isEmpty) return; // sin clave, nos quedamos con lo recibido
    setState(() => _loading = true);
    try {
      final api = TmdbApi(apiKey: AppConfig.tmdbApiKey);
      final full = await api.fetchMovieFull(widget.movie.id);
      setState(() {
        _movie = full;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo con imagen del protagonista/backdrop
          Positioned.fill(
            child: Hero(
              tag: 'poster-${_movie.id}',
              child: (_movie.backdropAsset != null)
                  ? Image.asset(
                      _movie.backdropAsset!,
                      fit: BoxFit.cover,
                    )
                  : Image.network(
                      _movie.backdropUrl.isNotEmpty
                          ? _movie.backdropUrl
                          : 'https://via.placeholder.com/1200x600?text=No+Image',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.network(
                        'https://via.placeholder.com/1200x600?text=No+Image',
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
          ),
          // degradado para legibilidad
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.30),
                    Colors.black.withValues(alpha: 0.60),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                ),
                if (_loading) const LinearProgressIndicator(minHeight: 2),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('Error al cargar detalle: $_error',
                        style: const TextStyle(color: Colors.red)),
                  ),
                const Spacer(),
                // Tarjeta informativa con efecto blur de fondo
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: _InfoCard(movie: _movie, isLoading: _loading),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.movie, this.isLoading = false});
  final Movie movie;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33212121),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      movie.title.toUpperCase(),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDA59),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('IMDb',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  ...List.generate(5, (i) {
                    final filled = i < movie.rating.round();
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        filled ? Icons.star : Icons.star_border,
                        size: 18,
                        color: const Color(0xFFFFC107),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!isLoading) _InfoBox(title: 'Año', value: '${movie.year}')
                  else const _InfoSkeleton(),
                  if (!isLoading) _InfoBox(title: 'Género', value: movie.genres.first)
                  else const _InfoSkeleton(),
                  if (!isLoading)
                    _InfoBox(
                      title: 'Duración',
                      value: '${(movie.runtimeMinutes ~/ 60)}h ${(movie.runtimeMinutes % 60)}min',
                    )
                  else
                    const _InfoSkeleton(),
                  if (!isLoading) _InfoBox(title: 'Director', value: movie.director)
                  else const _InfoSkeleton(),
                ],
              ),
              const SizedBox(height: 12),
              Text('Plot Summary',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              if (!isLoading)
                Text(
                  movie.summary,
                  style: const TextStyle(color: Colors.black87),
                )
              else ...const [
                SkeletonBox(
                  width: 280,
                  height: 12,
                  duration: Duration(milliseconds: 1100),
                  highlightAlpha: 0.4,
                  highlightWidth: 0.16,
                ),
                SizedBox(height: 8),
                SkeletonBox(
                  width: 260,
                  height: 12,
                  duration: Duration(milliseconds: 1100),
                  highlightAlpha: 0.4,
                  highlightWidth: 0.16,
                ),
                SizedBox(height: 8),
                SkeletonBox(
                  width: 240,
                  height: 12,
                  duration: Duration(milliseconds: 1100),
                  highlightAlpha: 0.4,
                  highlightWidth: 0.16,
                ),
              ],
              const SizedBox(height: 12),
              if (!isLoading)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: movie.genres
                      .map((g) => Chip(
                            label: Text(g),
                            backgroundColor: const Color(0xFFF5F6FA),
                            side: const BorderSide(color: Color(0xFFE6E6EA)),
                          ))
                      .toList(),
                )
              else
                const Row(
                  children: [
                    SkeletonBox(
                      width: 70,
                      height: 28,
                      borderRadius: 14,
                      duration: Duration(milliseconds: 1100),
                      highlightAlpha: 0.4,
                      highlightWidth: 0.18,
                    ),
                    SizedBox(width: 8),
                    SkeletonBox(
                      width: 80,
                      height: 28,
                      borderRadius: 14,
                      duration: Duration(milliseconds: 1100),
                      highlightAlpha: 0.4,
                      highlightWidth: 0.18,
                    ),
                    SizedBox(width: 8),
                    SkeletonBox(
                      width: 60,
                      height: 28,
                      borderRadius: 14,
                      duration: Duration(milliseconds: 1100),
                      highlightAlpha: 0.4,
                      highlightWidth: 0.18,
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              Text('Cast',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: isLoading
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 6,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return const SkeletonCircle(
                            diameter: 52,
                            duration: Duration(milliseconds: 1100),
                            highlightAlpha: 0.4,
                            highlightWidth: 0.18,
                          );
                        },
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: movie.cast.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final c = movie.cast[index];
                          return Column(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: const Color(0xFFF0F1F5),
                                child: ClipOval(
                                  child: (c.avatarAsset != null)
                                      ? Image.asset(
                                          c.avatarAsset!,
                                          width: 52,
                                          height: 52,
                                          fit: BoxFit.cover,
                                        )
                                      : (c.avatarUrl != null && c.avatarUrl!.isNotEmpty)
                                          ? Image.network(
                                              c.avatarUrl!,
                                              width: 52,
                                              height: 52,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.person,
                                                size: 22,
                                                color: Colors.black45,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.person,
                                              size: 22,
                                              color: Colors.black45,
                                            ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 90,
                                child: Text(
                                  c.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 2),
          SizedBox(
            width: 86,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSkeleton extends StatelessWidget {
  const _InfoSkeleton();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E6EA)),
      ),
  child: const SizedBox(
    width: 86,
    child: SkeletonBox(
      width: 86,
      height: 16,
      duration: Duration(milliseconds: 1100),
      highlightAlpha: 0.4,
      highlightWidth: 0.18,
    ),
  ),
    );
  }
}