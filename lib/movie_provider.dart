import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'movie_model.dart';

class MovieProvider extends ChangeNotifier {
  List<Movie> movies = [];
  List<Movie> searchResults = [];
  List<Movie> favorites = [];
  bool isLoading = false;


  fetchMovies() async {
    isLoading = true;
    notifyListeners();

    try {
      var snapshot = await FirebaseFirestore.instance.collection('movies').get();
      
      movies = snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList();
      print("Got ${movies.length} movies");
    } catch (e) {
      print("Error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

 
  void searchMovies(String query) {
    if (query.isEmpty) {
      searchResults = [];
    } else {
      searchResults = movies
          .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  
  loadFavorites() async {
    var user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      var snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      favorites = snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList();
      notifyListeners();
    }
  }


  void toggleFavorite(Movie movie) async {
    var user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    var docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(movie.id.toString());

    if (favorites.any((m) => m.id == movie.id)) {
      favorites.removeWhere((m) => m.id == movie.id);
      await docRef.delete();
    } else {
      favorites.add(movie);
      await docRef.set(movie.toFirestore());
    }
    notifyListeners();
  }
}