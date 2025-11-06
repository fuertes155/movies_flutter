class Movie {
  final String id;
  final String title;
  final int year;
  final int runtimeMinutes;
  final List<String> genres;
  final String director;
  final double rating; // 0-5
  final String posterUrl;
  final String backdropUrl;
  final String? posterAsset; // opción para usar asset local
  final String? backdropAsset; // opción para usar asset local
  final String summary;
  final List<CastMember> cast;

  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.runtimeMinutes,
    required this.genres,
    required this.director,
    required this.rating,
    required this.posterUrl,
    required this.backdropUrl,
    this.posterAsset,
    this.backdropAsset,
    required this.summary,
    required this.cast,
  });
}

class CastMember {
  final String name;
  final String? avatarUrl;
  final String? avatarAsset; // opción para usar asset local
  const CastMember({required this.name, this.avatarUrl, this.avatarAsset});
}