
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/movie_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final MovieService _movieService = MovieService();

  List<Movie> _movies = [];

  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  int _loadGeneration = 0;

  List<Movie> get watchlist =>
      _movies.where((movie) => movie.status == 'watchlist').toList();

  List<Movie> get watchingMovies =>
      _movies.where((movie) => movie.status == 'watching').toList();

  List<Movie> get watchedMovies =>
      _movies.where((movie) => movie.status == 'watched').toList();

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get totalMovies => _movies.length;

  // Called when the authentication state changes
  void setAuthenticated(bool authenticated) {
    if (_isAuthenticated == authenticated) return;

    _isAuthenticated = authenticated;

    if (authenticated) {
      unawaited(loadMovies());
    } else {
      clearMovies();
    }
  }

  // Clear movies when the user logs out
  void clearMovies() {
    _loadGeneration++;

    _movies = [];
    _isLoading = false;
    _error = null;

    notifyListeners();
  }

  // Load movies from MongoDB
  Future<void> loadMovies() async {
    if (!_isAuthenticated) return;

    final generation = ++_loadGeneration;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final movies = await _movieService.getMovies();

      if (generation == _loadGeneration && _isAuthenticated) {
        _movies = movies;
      }
    } catch (error) {
      if (generation == _loadGeneration && _isAuthenticated) {
        _error = error.toString();
      }
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Refresh collection
  Future<void> refresh() async {
    await loadMovies();
  }

  // Find a movie using its local ID
  Movie? _findMovie(int movieId) {
    try {
      return _movies.firstWhere((movie) => movie.id == movieId);
    } catch (_) {
      return null;
    }
  }

  // Check movie status
  bool isInWatchlist(int movieId) {
    return _movies.any(
      (movie) => movie.id == movieId && movie.status == 'watchlist',
    );
  }

  bool isWatching(int movieId) {
    return _movies.any(
      (movie) => movie.id == movieId && movie.status == 'watching',
    );
  }

  bool isWatched(int movieId) {
    return _movies.any(
      (movie) => movie.id == movieId && movie.status == 'watched',
    );
  }

  // Add a movie to the watchlist
  Future<void> addToWatchlist(Movie movie) async {
    try {
      Movie? storedMovie = _findMovie(movie.id);

      if (storedMovie == null && movie.tmdbId != null) {
        for (final item in _movies) {
          if (item.tmdbId == movie.tmdbId &&
              item.mediaType == movie.mediaType) {
            storedMovie = item;
            break;
          }
        }
      }

      if (storedMovie != null) {
        if (storedMovie.mongoId != null) {
          await _movieService.updateStatus(
            mongoId: storedMovie.mongoId!,
            status: 'watchlist',
          );
        }
      } else {
        await _movieService.createMovie(
          tmdbId: movie.tmdbId,
          mediaType: movie.mediaType,
          title: movie.title,
          year: int.tryParse(movie.year) ?? 0,
          posterPath: movie.posterPath,
          rating: movie.rating,
          overview: movie.overview,
          genre: movie.genre,
          status: 'watchlist',
        );
      }

      await loadMovies();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Remove a movie from the watchlist
  Future<void> removeFromWatchlist(int movieId) async {
    await _deleteMovie(movieId);
  }

  // Mark a movie as currently watching
  Future<void> markAsWatching(Movie movie) async {
    await _changeStatus(movie, 'watching');
  }

  // Mark a movie as watched
  Future<void> markAsWatched(Movie movie) async {
    await _changeStatus(movie, 'watched');
  }

  // Remove watched status and return to watchlist
  Future<void> removeFromWatched(int movieId) async {
    final movie = _findMovie(movieId);

    if (movie == null || movie.mongoId == null) return;

    try {
      await _movieService.updateStatus(
        mongoId: movie.mongoId!,
        status: 'watchlist',
      );

      await loadMovies();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Change movie status in MongoDB
  Future<void> _changeStatus(Movie movie, String status) async {
    try {
      Movie? storedMovie = _findMovie(movie.id);

      if (storedMovie == null && movie.tmdbId != null) {
        for (final item in _movies) {
          if (item.tmdbId == movie.tmdbId &&
              item.mediaType == movie.mediaType) {
            storedMovie = item;
            break;
          }
        }
      }

      if (storedMovie == null || storedMovie.mongoId == null) {
        throw Exception('Movie not found in your collection');
      }

      await _movieService.updateStatus(
        mongoId: storedMovie.mongoId!,
        status: status,
      );

      await loadMovies();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Delete a movie from MongoDB
  Future<void> _deleteMovie(int movieId) async {
    final movie = _findMovie(movieId);

    if (movie == null || movie.mongoId == null) {
      throw Exception('Movie not found in your collection');
    }

    try {
      await _movieService.deleteMovie(movie.mongoId!);
      await loadMovies();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }
}
