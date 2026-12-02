
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/watchlist_provider.dart';
import '../models/movie.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const Color red = Color(0xFFE50914);
  static const Color background = Color(0xFF101014);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WatchlistProvider>().loadMovies();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _removeMovie(
    BuildContext context,
    WatchlistProvider provider,
    Movie movie,
  ) async {
    try {
      if (movie.status == 'watched') {
        await provider.removeFromWatched(movie.id);
      } else {
        await provider.removeFromWatchlist(movie.id);
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Movie removed successfully'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WatchlistProvider>();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'My Collection',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: provider.isLoading
                ? null
                : () => provider.refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: red,
          labelColor: red,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabs: [
            Tab(text: 'À voir (${provider.watchlist.length})'),
            Tab(text: 'En cours (${provider.watchingMovies.length})'),
            Tab(text: 'Vus (${provider.watchedMovies.length})'),
          ],
        ),
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(WatchlistProvider provider) {
    if (provider.isLoading && provider.totalMovies == 0) {
      return const Center(
        child: CircularProgressIndicator(color: red),
      );
    }

    if (provider.error != null && provider.totalMovies == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off,
                color: Colors.white54,
                size: 55,
              ),
              const SizedBox(height: 15),
              const Text(
                'Unable to load your collection',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => provider.refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildMovieList(
          provider.watchlist,
          'Your watchlist is empty',
          'Add movies you want to watch!',
          provider,
        ),
        _buildMovieList(
          provider.watchingMovies,
          'No movies in progress',
          'Movies you are currently watching will appear here!',
          provider,
        ),
        _buildMovieList(
          provider.watchedMovies,
          'No watched movies yet',
          'Movies you finish will appear here!',
          provider,
        ),
      ],
    );
  }

  Widget _buildMovieList(
    List<Movie> movies,
    String emptyTitle,
    String emptySubtitle,
    WatchlistProvider provider,
  ) {
    if (movies.isEmpty) {
      return RefreshIndicator(
        color: red,
        onRefresh: provider.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.movie_outlined,
                      size: 65,
                      color: Colors.white24,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      emptyTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Text(
                        emptySubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: red,
      onRefresh: provider.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C24),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: movie.posterUrl,
                    width: 105,
                    height: 145,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        const SizedBox(
                      width: 105,
                      height: 145,
                      child: Icon(
                        Icons.movie,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.year,
                          style: const TextStyle(color: Colors.white54),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 17,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              movie.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.status == 'watchlist'
                              ? 'À voir'
                              : movie.status == 'watching'
                                  ? 'En cours'
                                  : 'Vu',
                          style: const TextStyle(
                            color: red,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => _removeMovie(
                    context,
                    provider,
                    movie,
                  ),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
