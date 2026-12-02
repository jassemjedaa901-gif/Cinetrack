
import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/movie_service.dart';

class EditMovieScreen extends StatefulWidget {
  final Movie movie;

  const EditMovieScreen({
    super.key,
    required this.movie,
  });

  @override
  State<EditMovieScreen> createState() => _EditMovieScreenState();
}

class _EditMovieScreenState extends State<EditMovieScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController yearController;
  late final TextEditingController posterController;
  late final TextEditingController ratingController;
  late final TextEditingController genreController;
  late final TextEditingController overviewController;

  bool isLoading = false;

  static const Color red = Color(0xFFE50914);
  static const Color background = Color(0xFF101014);

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.movie.title);
    yearController = TextEditingController(text: widget.movie.year);
    posterController =
        TextEditingController(text: widget.movie.posterPath);
    ratingController =
        TextEditingController(text: widget.movie.rating.toString());
    genreController = TextEditingController(text: widget.movie.genre);
    overviewController =
        TextEditingController(text: widget.movie.overview);
  }

  @override
  void dispose() {
    titleController.dispose();
    yearController.dispose();
    posterController.dispose();
    ratingController.dispose();
    genreController.dispose();
    overviewController.dispose();
    super.dispose();
  }

  Future<void> updateMovie() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.movie.mongoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie ID not found')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await MovieService().updateMovie(
        mongoId: widget.movie.mongoId!,
        title: titleController.text.trim(),
        year: int.parse(yearController.text.trim()),
        posterPath: posterController.text.trim(),
        rating: double.parse(ratingController.text.trim()),
        overview: overviewController.text.trim(),
        genre: genreController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie updated successfully')),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF25252D),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: red),
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label is required';
          }

          if (value == null || value.trim().isEmpty) return null;

          if (label == 'Year' &&
              int.tryParse(value.trim()) == null) {
            return 'Enter a valid year';
          }

          if (label == 'Rating') {
            final rating = double.tryParse(value.trim());

            if (rating == null || rating < 0 || rating > 10) {
              return 'Rating must be between 0 and 10';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text('Edit Movie'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              buildField(
                label: 'Title',
                controller: titleController,
              ),
              buildField(
                label: 'Year',
                controller: yearController,
                keyboardType: TextInputType.number,
              ),
              buildField(
                label: 'Poster Path',
                controller: posterController,
                required: false,
              ),
              buildField(
                label: 'Rating',
                controller: ratingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              buildField(
                label: 'Genre',
                controller: genreController,
              ),
              buildField(
                label: 'Overview',
                controller: overviewController,
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: isLoading ? null : updateMovie,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    isLoading ? 'Saving...' : 'Save Changes',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
