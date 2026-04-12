import 'dart:convert';

class Movie {
  final int id;
  final String title;
  final String posterPath;
  final double rating;
  final String overview;
  final String releaseDate;

  Movie({
    required this.id, 
    required this.title, 
    required this.posterPath, 
    required this.rating, 
    required this.overview, 
    required this.releaseDate
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'No Title',
      posterPath: json['poster_path'] != null 
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}' 
          : 'https://via.placeholder.com/500x750?text=No+Image',
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      overview: json['overview'] ?? '',
      releaseDate: json['release_date'] ?? 'Unknown',
    );
  }


  String toRawJson() => jsonEncode({
    'id': id,
    'title': title,
    'poster_path': posterPath.replaceFirst('https://image.tmdb.org/t/p/w500', ''),
    'vote_average': rating,
    'overview': overview,
    'release_date': releaseDate,
  });
}