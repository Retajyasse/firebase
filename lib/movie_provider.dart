import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'movie_model.dart';

class MovieProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  final String _apiKey = '1243bb15a4a850188442e1672509e21f';

  List<Movie> _movies = [];
  List<Movie> _searchResults = [];
  List<Movie> _favorites = [];
  bool _isLoading = false;

  List<Movie> get movies => _movies;
  List<Movie> get searchResults => _searchResults;
  List<Movie> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> fetchMovies() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dio.get('https://api.themoviedb.org/3/movie/popular', 
          queryParameters: {'api_key': _apiKey});
      _movies = (response.data['results'] as List).map((m) => Movie.fromJson(m)).toList();
    } catch (e) { debugPrint("Fetch Error: $e"); }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dio.get('https://api.themoviedb.org/3/search/movie', 
          queryParameters: {'api_key': _apiKey, 'query': query});
      _searchResults = (response.data['results'] as List).map((m) => Movie.fromJson(m)).toList();
    } catch (e) { debugPrint("Search Error: $e"); }
    _isLoading = false;
    notifyListeners();
  }

  void toggleFavorite(Movie movie) async {
    final isExist = _favorites.any((m) => m.id == movie.id);
    if (isExist) {
      _favorites.removeWhere((m) => m.id == movie.id);
    } else {
      _favorites.add(movie);
    }
    notifyListeners();
    _saveToPrefs();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favList = _favorites.map((m) => m.toRawJson()).toList();
    await prefs.setStringList('fav_movies', favList);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? favList = prefs.getStringList('fav_movies');
    if (favList != null) {
      _favorites = favList.map((item) => Movie.fromJson(jsonDecode(item))).toList();
      notifyListeners();
    }
  }
}