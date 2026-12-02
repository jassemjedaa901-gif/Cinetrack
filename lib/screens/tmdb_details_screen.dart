
import 'package:material_ui/material_ui.dart';

import '../services/tmdb_service.dart';
import '../services/movie_service.dart';

class TmdbDetailsScreen extends StatefulWidget {
  final int tmdbId;
  final bool isMovie;

  const TmdbDetailsScreen({
    super.key,
    required this.tmdbId,
    required this.isMovie,
  });

  @override
  State<TmdbDetailsScreen> createState() => _TmdbDetailsScreenState();
}

class _TmdbDetailsScreenState extends State<TmdbDetailsScreen> {
  final TmdbService _service = TmdbService();
  final MovieService _movieService = MovieService();

  late Future<Map<String, dynamic>> detailsFuture;

  bool _isSaving = false;
  bool _isAdded = false;

  static const Color red = Color(0xFFE50914);
  static const Color background = Color(0xFF101014);

  @override
  void initState() {
    super.initState();
    detailsFuture = _loadDetails();
  }

  Future<Map<String, dynamic>> _loadDetails() {
    if (widget.isMovie) {
      return _service.getMovieDetails(widget.tmdbId);
    }

    return _service.getTVShowDetails(widget.tmdbId);
  }

  String _imageUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) {
      return '';
    }

    return 'https://image.tmdb.org/t/p/$size$path';
  }

  String _getYear(Map<String, dynamic> data) {
    final date = widget.isMovie
        ? data['release_date']?.toString() ?? ''
        : data['first_air_date']?.toString() ?? '';

    if (date.length >= 4) {
      return date.substring(0, 4);
    }

    return 'Unknown';
  }

  // Add movie or TV show to MongoDB
  Future<void> _addToList(Map<String, dynamic> data) async {
    if (_isSaving || _isAdded) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final title = widget.isMovie
          ? data['title']?.toString() ?? 'Unknown'
          : data['name']?.toString() ?? 'Unknown';

      final date = widget.isMovie
          ? data['release_date']?.toString() ?? ''
          : data['first_air_date']?.toString() ?? '';

      final year = date.length >= 4
          ? int.tryParse(date.substring(0, 4)) ?? 0
          : 0;

      final posterPath = data['poster_path']?.toString() ?? '';

      final rating =
          (data['vote_average'] as num?)?.toDouble() ?? 0.0;

      final genres = (data['genres'] as List<dynamic>?)
              ?.map((genre) => genre['name'].toString())
              .join(', ') ??
          '';

      await _movieService.createMovie(
        tmdbId: widget.tmdbId,
        mediaType: widget.isMovie ? 'movie' : 'tv',
        title: title,
        year: year,
        posterPath: posterPath,
        rating: rating,
        overview: data['overview']?.toString() ?? '',
        genre: genres,
        status: 'watchlist',
      );

      if (!mounted) return;

      setState(() {
        _isAdded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Added to your watchlist successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().contains('already in your list')
          ? 'This movie or TV show is already in your list.'
          : 'Could not add to your list. Please try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: FutureBuilder<Map<String, dynamic>>(
        future: detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: red),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 55,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Unable to load details',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        detailsFuture = _loadDetails();
                      });
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;

          final title = widget.isMovie
              ? data['title']?.toString() ?? 'Unknown'
              : data['name']?.toString() ?? 'Unknown';

          final overview = data['overview']?.toString() ?? '';

          final poster = _imageUrl(
            data['poster_path']?.toString(),
          );

          final backdrop = _imageUrl(
            data['backdrop_path']?.toString(),
            size: 'w780',
          );

          final rating =
              (data['vote_average'] as num?)?.toDouble() ?? 0;

          final genres = (data['genres'] as List<dynamic>?)
                  ?.map((genre) => genre['name'].toString())
                  .toList() ??
              [];

          final runtime = widget.isMovie
              ? data['runtime']?.toString()
              : (data['episode_run_time'] as List?)?.isNotEmpty == true
                  ? data['episode_run_time'][0].toString()
                  : null;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    SizedBox(
                      height: 310,
                      width: double.infinity,
                      child: backdrop.isNotEmpty
                          ? Image.network(
                              backdrop,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(
                                color: const Color(0xFF202027),
                              ),
                            )
                          : Container(
                              color: const Color(0xFF202027),
                            ),
                    ),
                    Container(
                      height: 310,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black26,
                            Color(0xFF101014),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircleAvatar(
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 15,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: poster.isNotEmpty
                                ? Image.network(
                                    poster,
                                    width: 125,
                                    height: 185,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _posterPlaceholder(),
                                  )
                                : _posterPlaceholder(),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.isMovie ? 'MOVIE' : 'TV SERIES',
                                    style: const TextStyle(
                                      color: Color(0xFFFF5555),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _getYear(data),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        rating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Text(
                                        ' / 10',
                                        style: TextStyle(
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 35),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (genres.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: genres.map((genre) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF292930),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                genre,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 25),
                      ],
                      if (runtime != null && runtime.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              color: Colors.white54,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.isMovie
                                  ? '$runtime minutes'
                                  : '$runtime minutes per episode',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                      ],
                      const Text(
                        'Overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        overview.isEmpty
                            ? 'No overview available.'
                            : overview,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 25),

                      // Add to watchlist button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _isSaving || _isAdded
                              ? null
                              : () => _addToList(data),
                          style: FilledButton.styleFrom(
                            backgroundColor: red,
                            disabledBackgroundColor: _isAdded
                                ? Colors.green
                                : Colors.grey.shade800,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            _isAdded
                                ? Icons.check_circle
                                : Icons.add,
                          ),
                          label: Text(
                            _isSaving
                                ? 'Adding...'
                                : _isAdded
                                    ? 'Added to À voir'
                                    : 'Ajouter à ma liste',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      if ((data['tagline'] ?? '').toString().isNotEmpty) ...[
                        const Text(
                          'Tagline',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data['tagline'].toString(),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 25),
                      const Text(
                        'TMDB Information',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'TMDB ID: ${widget.tmdbId}',
                        style: const TextStyle(
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 125,
      height: 185,
      color: const Color(0xFF292930),
      child: const Icon(
        Icons.movie,
        color: Colors.white54,
        size: 40,
      ),
    );
  }
}
