
import 'package:material_ui/material_ui.dart';

import '../services/tmdb_service.dart';
import 'tmdb_details_screen.dart';

class TmdbSearchScreen extends StatefulWidget {
  const TmdbSearchScreen({super.key});

  @override
  State<TmdbSearchScreen> createState() => _TmdbSearchScreenState();
}

class _TmdbSearchScreenState extends State<TmdbSearchScreen> {
  final TmdbService _service = TmdbService();
  final TextEditingController _searchController =
      TextEditingController();

  List<Map<String, dynamic>> _results = [];

  bool _isLoading = false;
  bool _isMovie = true;
  String? _error;
  String? _lastQuery;

  static const Color red = Color(0xFFE50914);
  static const Color background = Color(0xFF101014);

  Future<void> _search() async {
    final query = _searchController.text.trim();

    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _error = null;
      _results = [];
      _lastQuery = query;
    });

    try {
      final results = _isMovie
          ? await _service.searchMovies(query)
          : await _service.searchTVShows(query);

      if (!mounted) return;

      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to connect to TMDB. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _changeMediaType(bool isMovie) {
    if (_isMovie == isMovie) return;

    setState(() {
      _isMovie = isMovie;
      _results = [];
      _error = null;
      _lastQuery = null;
    });

    if (_searchController.text.trim().isNotEmpty) {
      _search();
    }
  }

  Future<void> _openDetails(Map<String, dynamic> item) async {
    final id = int.tryParse(item['id']?.toString() ?? '');

    if (id == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TmdbDetailsScreen(
          tmdbId: id,
          isMovie: _isMovie,
        ),
      ),
    );
  }

  String _getTitle(Map<String, dynamic> item) {
    return (_isMovie ? item['title'] : item['name'])?.toString() ??
        'Untitled';
  }

  String _getDate(Map<String, dynamic> item) {
    return (_isMovie
                ? item['release_date']
                : item['first_air_date'])
            ?.toString() ??
        '';
  }

  String _getYear(Map<String, dynamic> item) {
    final date = _getDate(item);

    if (date.length >= 4) {
      return date.substring(0, 4);
    }

    return 'Unknown year';
  }

  String _getPoster(Map<String, dynamic> item) {
    final path = item['poster_path']?.toString() ?? '';

    if (path.isEmpty || path == 'null') {
      return '';
    }

    return 'https://image.tmdb.org/t/p/w185$path';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'Discover',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Films'),
                      icon: Icon(Icons.movie),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Séries'),
                      icon: Icon(Icons.tv),
                    ),
                  ],
                  selected: {_isMovie},
                  onSelectionChanged: (selection) {
                    _changeMediaType(selection.first);
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: red,
                    selectedForegroundColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: _isMovie
                        ? 'Search for movies...'
                        : 'Search for TV series...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white54,
                    ),
                    suffixIcon: IconButton(
                      onPressed: _search,
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: red,
                      ),
                    ),
                    filled: true,
                    fillColor: const Color(0xFF202027),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: red,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: red),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                color: Colors.white38,
                size: 55,
              ),
              const SizedBox(height: 15),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _search,
                style: ElevatedButton.styleFrom(
                  backgroundColor: red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.movie_filter_outlined,
                size: 65,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(height: 15),
              Text(
                _lastQuery == null
                    ? 'Discover your next favorite ${_isMovie ? 'movie' : 'series'}'
                    : 'No results found',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Search powered by TMDB',
                style: TextStyle(color: Colors.white38),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 12),
          child: Text(
            '${_results.length} results found',
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _results.length,
            itemBuilder: (context, index) {
              final item = _results[index];

              final title = _getTitle(item);
              final poster = _getPoster(item);
              final overview =
                  item['overview']?.toString() ?? '';

              final rating =
                  (item['vote_average'] as num?)?.toDouble() ?? 0;

              return Card(
                color: const Color(0xFF202027),
                margin: const EdgeInsets.only(bottom: 13),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openDetails(item),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: poster.isNotEmpty
                              ? Image.network(
                                  poster,
                                  width: 85,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _posterPlaceholder(),
                                )
                              : _posterPlaceholder(),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: SizedBox(
                            height: 120,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                Text(
                                  _getYear(item),
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),

                                const SizedBox(height: 7),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),

                                const Spacer(),

                                Text(
                                  overview.isEmpty
                                      ? 'No overview available.'
                                      : overview,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 5),

                        const Padding(
                          padding: EdgeInsets.only(top: 45),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: red,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 85,
      height: 120,
      color: const Color(0xFF303038),
      child: const Icon(
        Icons.movie,
        color: Colors.white38,
        size: 35,
      ),
    );
  }
}
