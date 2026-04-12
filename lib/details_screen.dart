import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'movie_model.dart';
import 'movie_provider.dart';

class DetailsScreen extends StatelessWidget {
  final Movie movie;
  const DetailsScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF6C63FF);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 450,
            pinned: true,
            backgroundColor: const Color(0xFF0F1117),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(movie.posterPath, fit: BoxFit.cover),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          movie.title,
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                      ),
                     
                      IconButton(
                        icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 30),
                        onPressed: () {
                          context.read<MovieProvider>().toggleFavorite(movie);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Added to favorites!"), duration: Duration(seconds: 1)),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                      Text(" ${movie.rating} ", style: const TextStyle(color: Colors.white, fontSize: 16)),
                      const SizedBox(width: 15),
                      Text(movie.releaseDate, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text("Overview", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview,
                    style: const TextStyle(color: Colors.grey, fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}