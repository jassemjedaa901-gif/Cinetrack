
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/movie.dart';
import '../services/movie_service.dart';
import 'movie_details_screen.dart';
import 'watchlist_screen.dart';
import 'profile_screen.dart';
import 'add_movie_screen.dart';
import 'tmdb_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color background = Color(0xFF101014);
  static const Color red = Color(0xFFE50914);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchQuery = '';

  final MovieService movieService = MovieService();

  late Future<List<Movie>> moviesFuture;

  @override
  void initState() {
    super.initState();
    moviesFuture = movieService.getMovies();
  }

  void refreshMovies() {
    setState(() {
      moviesFuture = movieService.getMovies();
    });
  }

  Future<void> openMovieDetails(Movie movie) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailsScreen(movie: movie),
      ),
    );

    if (result == true && mounted) {
      refreshMovies();
    }
  }

  Future<void> openAddMovieScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddMovieScreen(),
      ),
    );

    if (result == true && mounted) {
      refreshMovies();
    }
  }

  void openTmdbSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TmdbSearchScreen(),
      ),
    );
  }

  void openWatchlist() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WatchlistScreen(),
      ),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.background,
      body: SafeArea(
        child: FutureBuilder<List<Movie>>(
          future: moviesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: HomeScreen.red,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        color: Colors.white54,
                        size: 55,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Unable to connect to CineTrack API',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: refreshMovies,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final movies = snapshot.data ?? [];

            final filteredMovies = movies.where((movie) {
              return movie.title.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );
            }).toList();

            final featuredMovie =
                movies.isNotEmpty ? movies.first : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Row(
                    children: [
                      const Icon(
                        Icons.movie_creation_outlined,
                        color: HomeScreen.red,
                        size: 32,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'CineTrack',
                        style: GoogleFonts.poppins(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const CircleAvatar(
                        backgroundColor: Color(0xFF292930),
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Text(
                    'Discover Movies',
                    style: GoogleFonts.poppins(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Find your next favorite movie.',
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // SEARCH BAR
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF202027),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        icon: const Icon(
                          Icons.search,
                          color: Colors.white54,
                        ),
                        hintText: 'Search movies...',
                        hintStyle: const TextStyle(
                          color: Colors.white54,
                        ),
                        border: InputBorder.none,
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    searchQuery = '';
                                  });
                                },
                              )
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // SEARCH RESULTS
                  if (searchQuery.isNotEmpty) ...[
                    Text(
                      'Search Results (${filteredMovies.length})',
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (filteredMovies.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 55,
                                color: Colors.white24,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No movies found!',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filteredMovies.map(
                        (movie) => SearchMovieItem(
                          movie: movie,
                          onOpenMovie: openMovieDetails,
                        ),
                      ),
                  ] else ...[
                    // FEATURED MOVIE
                    Text(
                      'Featured Movie',
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    if (featuredMovie != null)
                      FeaturedMovieCard(
                        movie: featuredMovie,
                        onOpenMovie: openMovieDetails,
                      )
                    else
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: Text(
                            'No movies available yet.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),

                    const SizedBox(height: 30),

                    // TRENDING NOW
                    Row(
                      children: [
                        Text(
                          'Trending Now',
                          style: GoogleFonts.poppins(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'See all',
                          style: TextStyle(color: HomeScreen.red),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    if (movies.isEmpty)
                      const Text(
                        'No trending movies yet.',
                        style: TextStyle(color: Colors.white54),
                      )
                    else
                      SizedBox(
                        height: 245,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movies.length,
                          itemBuilder: (context, index) {
                            return MovieItem(
                              movie: movies[index],
                              onOpenMovie: openMovieDetails,
                            );
                          },
                        ),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),

      // ADD MOVIE BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: openAddMovieScreen,
        backgroundColor: HomeScreen.red,
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 30,
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF19191F),
        selectedItemColor: HomeScreen.red,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            openTmdbSearch();
          } else if (index == 2) {
            openWatchlist();
          } else if (index == 3) {
            openProfile();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outline),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// FEATURED MOVIE CARD
class FeaturedMovieCard extends StatelessWidget {
  final Movie movie;
  final Future<void> Function(Movie) onOpenMovie;

  const FeaturedMovieCard({
    super.key,
    required this.movie,
    required this.onOpenMovie,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onOpenMovie(movie),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 210,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: movie.posterUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: const Color(0xFF292930)),
                errorWidget: (context, url, error) =>
                    Container(color: const Color(0xFF292930)),
              ),

              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xEE000000),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'CINEMA SPOTLIGHT',
                      style: TextStyle(
                        color: Color(0xFFFF5555),
                        letterSpacing: 2,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      movie.title,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${movie.year} • ⭐ ${movie.rating}',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SEARCH MOVIE ITEM
class SearchMovieItem extends StatelessWidget {
  final Movie movie;
  final Future<void> Function(Movie) onOpenMovie;

  const SearchMovieItem({
    super.key,
    required this.movie,
    required this.onOpenMovie,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onOpenMovie(movie),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C24),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(14),
              ),
              child: CachedNetworkImage(
                imageUrl: movie.posterUrl,
                width: 90,
                height: 120,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) =>
                    Container(
                      width: 90,
                      height: 120,
                      color: const Color(0xFF25252D),
                      child: const Icon(Icons.movie),
                    ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie.year,
                      style: const TextStyle(color: Colors.white54),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '⭐ ${movie.rating}',
                      style: const TextStyle(color: Colors.amber),
                    ),
                  ],
                ),
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white38,
              size: 16,
            ),
            const SizedBox(width: 15),
          ],
        ),
      ),
    );
  }
}

// TRENDING MOVIE ITEM
class MovieItem extends StatelessWidget {
  final Movie movie;
  final Future<void> Function(Movie) onOpenMovie;

  const MovieItem({
    super.key,
    required this.movie,
    required this.onOpenMovie,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onOpenMovie(movie),
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: movie.posterUrl,
                width: 140,
                height: 185,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 140,
                  height: 185,
                  color: const Color(0xFF25252D),
                  child: const Icon(
                    Icons.movie,
                    color: Colors.white54,
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 140,
                  height: 185,
                  color: const Color(0xFF25252D),
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${movie.year} • ⭐ ${movie.rating}',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
