
import 'package:material_ui/material_ui.dart';
import '../services/movie_service.dart';

class AddMovieScreen extends StatefulWidget {
  const AddMovieScreen({super.key});

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = MovieService();

  final _titleController = TextEditingController();
  final _yearController = TextEditingController();
  final _posterController = TextEditingController();
  final _ratingController = TextEditingController();
  final _genreController = TextEditingController();
  final _overviewController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _posterController.dispose();
    _ratingController.dispose();
    _genreController.dispose();
    _overviewController.dispose();
    super.dispose();
  }

  Future<void> _addMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _service.createMovie(
        title: _titleController.text.trim(),
        year: int.parse(_yearController.text.trim()),
        posterPath: _posterController.text.trim(),
        rating: double.parse(_ratingController.text.trim()),
        overview: _overviewController.text.trim(),
        genre: _genreController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movie added successfully!')),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ??
            (value) => value == null || value.trim().isEmpty
                ? 'This field is required'
                : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Movie'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField('Movie Title', _titleController),
              _buildField(
                'Release Year',
                _yearController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || int.tryParse(value) == null) {
                    return 'Enter a valid year';
                  }
                  return null;
                },
              ),
              _buildField(
                'Poster Path',
                _posterController,
                validator: (value) => null,
              ),
              _buildField(
                'Rating (0 - 10)',
                _ratingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final rating = double.tryParse(value ?? '');
                  if (rating == null || rating < 0 || rating > 10) {
                    return 'Enter a rating between 0 and 10';
                  }
                  return null;
                },
              ),
              _buildField('Genre', _genreController),
              _buildField(
                'Overview',
                _overviewController,
                maxLines: 4,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addMovie,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Add Movie'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
