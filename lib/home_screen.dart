import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'movie_provider.dart';
import 'details_screen.dart';
import 'favourites_screen.dart'; 
import 'auth_provider.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isDarkMode = true;

  @override
  void initState() {
    super.initState();
   
    Future.microtask(() {
      final provider = context.read<MovieProvider>();
      provider.fetchMovies();
      provider.loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isDarkMode ? const Color(0xFF0F1117) : const Color(0xFFF5F5F7);
    final cardColor = isDarkMode ? const Color(0xFF1B1E26) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    const accentColor = Color(0xFF6C63FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 110,
        leading: Row(
          children: [
            const SizedBox(width: 5),
            IconButton(
              icon: Icon(
                isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                color: isDarkMode ? Colors.amber : Colors.indigo,
              ),
              onPressed: () => setState(() => isDarkMode = !isDarkMode),
            ),
            IconButton(
              icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const FavoritesPage())
              ),
            ),
          ],
        ),
        title: Text(
          "ALL MOVIES",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            fontSize: 20,
            color: textColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: isDarkMode ? Colors.white70 : Colors.black54),
            onPressed: () async {
              await context.read<MyAuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            }
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: TextField(
                onChanged: (value) => context.read<MovieProvider>().searchMovies(value),
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: "Search for movies...",
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: accentColor),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          Expanded(
            child: Consumer<MovieProvider>(
              builder: (context, provider, _) {
              
                final list = provider.searchResults.isNotEmpty 
                    ? provider.searchResults 
                    : provider.movies;

                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: accentColor));
                }

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      "No movies found", 
                      style: TextStyle(color: textColor.withOpacity(0.5))
                    )
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65, 
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final movie = list[index];
                    return _buildMovieCard(context, movie, accentColor, cardColor, textColor);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

 Widget _buildMovieCard(BuildContext context, dynamic movie, Color accentColor, Color cardColor, Color textColor) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: cardColor,
      boxShadow: [
        if (!isDarkMode)
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movie: movie))),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(
                movie.posterPath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
        ),
        
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                    Text(
                      " ${movie.rating}",
                      style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 12),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  height: 32,
                  child: Consumer<MovieProvider>(
                    builder: (context, provider, _) {                
                      final bool isFav = provider.favorites.any((m) => m.id == movie.id);

                      return ElevatedButton(
                        onPressed: () {
                        
                          provider.toggleFavorite(movie);
                          
                          
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(!isFav ? "Added to Favorites!" : "Removed from Favorites"),
                              backgroundColor: !isFav ? accentColor : Colors.redAccent,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFav ? Colors.redAccent.withOpacity(0.1) : accentColor,
                          foregroundColor: isFav ? Colors.redAccent : Colors.white,
                          side: isFav ? const BorderSide(color: Colors.redAccent) : BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: Text(
                          isFav ? "Remove" : "Add to Favorites", 
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}}