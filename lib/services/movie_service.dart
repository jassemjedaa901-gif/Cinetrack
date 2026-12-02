
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/movie.dart';
import 'auth_service.dart';

class MovieService {
  final AuthService _authService = AuthService();

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api/movies';
    }

    return 'http://10.0.2.2:5000/api/movies';
  }

  // Headers with JWT authentication
  Future<Map<String, String>> _headers({
    bool jsonContent = false,
  }) async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('You must login to access your movies');
    }

    return {
      if (jsonContent) 'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Get movies
  Future<List<Movie>> getMovies({String? status}) async {
    final uri = Uri.parse(baseUrl);

    final requestUri = status == null
        ? uri
        : uri.replace(queryParameters: {'status': status});

    final response = await http
        .get(
          requestUri,
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Movie.fromJson(json)).toList();
    }

    throw Exception('Failed to load movies: ${response.body}');
  }

  // Create movie
  Future<Movie> createMovie({
    required String title,
    required int year,
    required String posterPath,
    required double rating,
    required String overview,
    required String genre,
    int? tmdbId,
    String mediaType = 'movie',
    String status = 'watchlist',
    double? personalRating,
    String review = '',
  }) async {
    final response = await http
        .post(
          Uri.parse(baseUrl),
          headers: await _headers(jsonContent: true),
          body: jsonEncode({
            'tmdbId': tmdbId,
            'mediaType': mediaType,
            'title': title,
            'year': year,
            'posterPath': posterPath,
            'rating': rating,
            'overview': overview,
            'genre': genre,
            'status': status,
            'personalRating': personalRating,
            'review': review,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    }

    if (response.statusCode == 409) {
      throw Exception('This movie or TV show is already in your list');
    }

    throw Exception('Failed to add movie: ${response.body}');
  }

  // Update movie
  Future<Movie> updateMovie({
    required String mongoId,
    required String title,
    required int year,
    required String posterPath,
    required double rating,
    required String overview,
    required String genre,
    String? status,
    double? personalRating,
    String? review,
  }) async {
    final Map<String, dynamic> body = {
      'title': title,
      'year': year,
      'posterPath': posterPath,
      'rating': rating,
      'overview': overview,
      'genre': genre,
    };

    if (status != null) body['status'] = status;
    if (personalRating != null) body['personalRating'] = personalRating;
    if (review != null) body['review'] = review;

    final response = await http
        .put(
          Uri.parse('$baseUrl/$mongoId'),
          headers: await _headers(jsonContent: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to update movie: ${response.body}');
  }

  // Update movie status
  Future<Movie> updateStatus({
    required String mongoId,
    required String status,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/$mongoId'),
          headers: await _headers(jsonContent: true),
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to update status: ${response.body}');
  }

  // Update movie review
  Future<Movie> updateReview({
    required String mongoId,
    double? personalRating,
    String? review,
  }) async {
    final Map<String, dynamic> body = {};

    if (personalRating != null) {
      body['personalRating'] = personalRating;
    }

    if (review != null) {
      body['review'] = review;
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/$mongoId'),
          headers: await _headers(jsonContent: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return Movie.fromJson(jsonDecode(response.body));
    }

    throw Exception('Failed to update review: ${response.body}');
  }

  // Delete movie
  Future<void> deleteMovie(String mongoId) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/$mongoId'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete movie: ${response.body}');
    }
  }
}
