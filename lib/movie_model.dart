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
      id: int.parse(json['id']?.toString() ?? '0'),
      title: json['title'] ?? 'No Title',
      
      posterPath: json['posterPath'] ?? '',
      
      rating: double.parse(json['rating']?.toString() ?? '0.0'),
      
      overview: json['overview'] ?? '',
      releaseDate: json['releaseDate'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'posterPath': posterPath, 
      'rating': rating,
      'overview': overview,
      'releaseDate': releaseDate,
    };
  }
}