
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class TmdbService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api/tmdb';
    }

    return 'http://10.0.2.2:5000/api/tmdb';
  }

  // Search movies
  Future<List<Map<String, dynamic>>> searchMovies(String query) async {
    final uri = Uri.parse('$baseUrl/movies').replace(
      queryParameters: {'query': query},
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];

      return results
          .map((movie) => Map<String, dynamic>.from(movie))
          .toList();
    }

    throw Exception('Failed to search movies: ${response.statusCode}');
  }

  // Search TV shows
  Future<List<Map<String, dynamic>>> searchTVShows(String query) async {
    final uri = Uri.parse('$baseUrl/tv').replace(
      queryParameters: {'query': query},
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List results = data['results'];

      return results
          .map((show) => Map<String, dynamic>.from(show))
          .toList();
    }

    throw Exception('Failed to search TV shows: ${response.statusCode}');
  }

  // Get movie details
  Future<Map<String, dynamic>> getMovieDetails(int id) async {
    final uri = Uri.parse('$baseUrl/movies/$id');

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception('Failed to get movie details');
  }

  // Get TV show details
  Future<Map<String, dynamic>> getTVShowDetails(int id) async {
    final uri = Uri.parse('$baseUrl/tv/$id');

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception('Failed to get TV show details');
  }
}
