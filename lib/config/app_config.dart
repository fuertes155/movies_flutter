class AppConfig {
  // Define por línea de comandos: --dart-define=TMDB_API_KEY=tu_key
  static const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY', defaultValue: '');
  static const tmdbBaseUrl = 'https://api.themoviedb.org/3';

  // Tamaños recomendados por sección
  static const tmdbPosterBase = 'https://image.tmdb.org/t/p/w500';
  static const tmdbBackdropBase = 'https://image.tmdb.org/t/p/w780';
  static const tmdbProfileBase = 'https://image.tmdb.org/t/p/w185';
}