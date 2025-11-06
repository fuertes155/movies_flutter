import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/movie.dart';

class TmdbApi {
  final String apiKey;
  const TmdbApi({required this.apiKey});

  Uri _build(String path, [Map<String, String>? params]) {
    final p = {
      'api_key': apiKey,
      if (params != null) ...params,
    };
    return Uri.parse('${AppConfig.tmdbBaseUrl}$path').replace(queryParameters: p);
  }

  String _poster(String? path) {
    if (path == null || path.isEmpty) return '';
    return '${AppConfig.tmdbPosterBase}$path';
  }

  String _backdrop(String? path) {
    if (path == null || path.isEmpty) return '';
    return '${AppConfig.tmdbBackdropBase}$path';
  }

  String _profile(String? path) {
    if (path == null || path.isEmpty) return '';
    return '${AppConfig.tmdbProfileBase}$path';
  }

  Future<List<Movie>> fetchPopularMovies({String language = 'es-ES'}) async {
    final uri = _build('/movie/popular', {'language': language, 'page': '1'});
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('TMDB error ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (data['results'] as List).cast<Map<String, dynamic>>();
    return results.map(_mapMovie).toList();
  }

  Movie _mapMovie(Map<String, dynamic> json) {
    final id = json['id'].toString();
    final title = json['title'] ?? json['name'] ?? 'Unknown';
    final release = (json['release_date'] ?? '0000-01-01') as String;
    final year = int.tryParse(release.substring(0, 4)) ?? 0;
    final overview = (json['overview'] ?? '') as String;
    final poster = _poster(json['poster_path'] as String?);
    final backdrop = _backdrop(json['backdrop_path'] as String?);
    final voteAverage = (json['vote_average'] ?? 0).toDouble();
    final rating = (voteAverage / 2).clamp(0.0, 5.0);
    return Movie(
      id: id,
      title: title,
      year: year,
      runtimeMinutes: 0, // Se completa en detalle si se desea
      genres: const ['Popular'],
      director: '',
      rating: rating,
      posterUrl: poster.isNotEmpty ? poster : 'https://via.placeholder.com/300x450?text=No+Image',
      backdropUrl: backdrop.isNotEmpty ? backdrop : 'https://via.placeholder.com/800x450?text=No+Image',
      summary: overview,
      cast: const [],
    );
  }

  Future<Movie> fetchMovieFull(String id, {String language = 'es-ES'}) async {
    final detailsUri = _build('/movie/$id', {'language': language});
    final creditsUri = _build('/movie/$id/credits', {'language': language});

    final detailsRes = await http.get(detailsUri);
    if (detailsRes.statusCode != 200) {
      throw Exception('TMDB details error ${detailsRes.statusCode}: ${detailsRes.body}');
    }
    final creditsRes = await http.get(creditsUri);
    if (creditsRes.statusCode != 200) {
      throw Exception('TMDB credits error ${creditsRes.statusCode}: ${creditsRes.body}');
    }

    final d = jsonDecode(detailsRes.body) as Map<String, dynamic>;
    final c = jsonDecode(creditsRes.body) as Map<String, dynamic>;

    final title = d['title'] ?? d['name'] ?? 'Unknown';
    final release = (d['release_date'] ?? '0000-01-01') as String;
    final year = int.tryParse(release.substring(0, 4)) ?? 0;
    final overview = (d['overview'] ?? '') as String;
    final poster = _poster(d['poster_path'] as String?);
    final backdrop = _backdrop(d['backdrop_path'] as String?);
    final voteAverage = (d['vote_average'] ?? 0).toDouble();
    final rating = (voteAverage / 2).clamp(0.0, 5.0);
    final runtime = (d['runtime'] ?? 0) as int;
    final genres = (d['genres'] as List?)?.map((e) => e['name'] as String).toList() ?? <String>[];

    // Director
    String director = '';
    final crew = (c['crew'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final person in crew) {
      if ((person['job'] ?? '') == 'Director') {
        director = person['name'] ?? '';
        break;
      }
    }

    // Cast top 6
    final castList = ((c['cast'] as List?) ?? [])
        .cast<Map<String, dynamic>>()
        .take(6)
        .map((m) => CastMember(
              name: m['name'] ?? 'Unknown',
              avatarUrl: _profile(m['profile_path'] as String?),
            ))
        .toList();

    return Movie(
      id: id,
      title: title,
      year: year,
      runtimeMinutes: runtime,
      genres: genres.isNotEmpty ? genres : const ['Movie'],
      director: director,
      rating: rating,
      posterUrl: poster.isNotEmpty ? poster : 'https://via.placeholder.com/300x450?text=No+Image',
      backdropUrl: backdrop.isNotEmpty ? backdrop : 'https://via.placeholder.com/800x450?text=No+Image',
      summary: overview,
      cast: castList,
    );
  }
}