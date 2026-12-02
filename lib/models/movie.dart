
class Movie {
  final int id;
  final String? mongoId;
  final int? tmdbId;
  final String mediaType;
  final String title;
  final String year;
  final String posterPath;
  final double rating;
  final String overview;
  final String genre;
  final String status;
  final double? personalRating;
  final String review;

  const Movie({
    required this.id,
    this.mongoId,
    this.tmdbId,
    this.mediaType = 'movie',
    required this.title,
    required this.year,
    required this.posterPath,
    required this.rating,
    required this.overview,
    this.genre = '',
    this.status = 'watchlist',
    this.personalRating,
    this.review = '',
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final mongoId = json['_id']?.toString();

    return Movie(
      id: int.tryParse(
            mongoId != null && mongoId.length >= 8
                ? mongoId.substring(0, 8)
                : '',
            radix: 16,
          ) ??
          0,
      mongoId: mongoId,
      tmdbId: (json['tmdbId'] as num?)?.toInt(),
      mediaType: json['mediaType']?.toString() ?? 'movie',
      title: json['title']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      posterPath: json['posterPath']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      overview: json['overview']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '',
      status: json['status']?.toString() ?? 'watchlist',
      personalRating: (json['personalRating'] as num?)?.toDouble(),
      review: json['review']?.toString() ?? '',
    );
  }

  String get posterUrl =>
      'https://image.tmdb.org/t/p/w500$posterPath';
}
