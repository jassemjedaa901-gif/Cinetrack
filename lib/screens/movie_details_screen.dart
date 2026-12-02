
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../providers/watchlist_provider.dart';
import '../services/movie_service.dart';
import 'edit_movie_screen.dart';

class MovieDetailsScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
  });

  static const Color red = Color(0xFFE50914);

  Future<void> _performAction(
    BuildContext context,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Operation failed: $error')),
      );
    }
  }

  Future<void> editMovie(BuildContext context) async {
    if (movie.mongoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie ID not found')),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditMovieScreen(movie: movie),
      ),
    );

    if (result == true && context.mounted) {
      await context.read<WatchlistProvider>().refresh();

      if (!context.mounted) return;
      Navigator.pop(context, true);
    }
  }

  Future<void> deleteMovie(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF25252D),
        title: const Text(
          'Delete Movie?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete ${movie.title}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    if (movie.mongoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie ID not found')),
      );
      return;
    }

    try {
      await MovieService().deleteMovie(movie.mongoId!);

      if (!context.mounted) return;

      await context.read<WatchlistProvider>().refresh();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie deleted successfully')),
      );

      Navigator.pop(context, true);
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

    final inWatchlist = provider.isInWatchlist(movie.id);
    final watching = provider.isWatching(movie.id);
    final watched = provider.isWatched(movie.id);

    return Scaffold(
      backgroundColor: const Color(0xFF101014),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFF101014),
            expandedHeight: 420,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Movie',
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () => editMovie(context),
              ),
              IconButton(
                tooltip: 'Delete Movie',
                icon: const Icon(Icons.delete, color: red),
                onPressed: () => deleteMovie(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: movie.posterUrl,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) =>
                        const ColoredBox(
                      color: Color(0xFF25252D),
                      child: Icon(Icons.movie, size: 70),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0xFF101014),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: Colors.white54,
                        size: 16,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        movie.year,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(width: 20),
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        movie.rating.toString(),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Watchlist button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade800,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: watched
                          ? null
                          : () {
                              if (inWatchlist) {
                                _performAction(
                                  context,
                                  () => context
                                      .read<WatchlistProvider>()
                                      .removeFromWatchlist(movie.id),
                                  'Movie removed from your watchlist',
                                );
                              } else {
                                _performAction(
                                  context,
                                  () => context
                                      .read<WatchlistProvider>()
                                      .addToWatchlist(movie),
                                  'Movie added to your watchlist',
                                );
                              }
                            },
                      icon: Icon(
                        watched
                            ? Icons.check_circle
                            : inWatchlist
                                ? Icons.bookmark_remove
                                : Icons.bookmark_add_outlined,
                      ),
                      label: Text(
                        watched
                            ? 'Already Watched'
                            : inWatchlist
                                ? 'Remove from Watchlist'
                                : 'Add to Watchlist',
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Currently watching button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: watching
                            ? red
                            : Colors.white,
                        side: BorderSide(
                          color: watching ? red : Colors.white38,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: watched
                          ? null
                          : () {
                              if (watching) {
                                _performAction(
                                  context,
                                  () => context
                                      .read<WatchlistProvider>()
                                      .addToWatchlist(movie),
                                  'Movie moved back to À voir',
                                );
                              } else {
                                _performAction(
                                  context,
                                  () => context
                                      .read<WatchlistProvider>()
                                      .markAsWatching(movie),
                                  'Movie marked as En cours',
                                );
                              }
                            },
                      icon: Icon(
                        watching
                            ? Icons.pause_circle_outline
                            : Icons.play_circle_outline,
                      ),
                      label: Text(
                        watching
                            ? 'Currently Watching'
                            : 'Mark as Watching',
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Watched button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        if (watched) {
                          _performAction(
                            context,
                            () => context
                                .read<WatchlistProvider>()
                                .removeFromWatched(movie.id),
                            'Movie moved back to À voir',
                          );
                        } else {
                          _performAction(
                            context,
                            () => context
                                .read<WatchlistProvider>()
                                .markAsWatched(movie),
                            'Movie marked as watched',
                          );
                        }
                      },
                      icon: Icon(
                        watched
                            ? Icons.undo
                            : Icons.check_circle_outline,
                      ),
                      label: Text(
                        watched ? 'Undo Watched' : 'Mark as Watched',
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
