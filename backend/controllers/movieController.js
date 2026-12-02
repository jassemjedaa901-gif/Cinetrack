
const Movie = require('../models/Movie');

// Get all movies belonging to the authenticated user
const getMovies = async (req, res) => {
  try {
    const filter = {
      userId: req.user._id,
    };

    if (req.query.status) {
      const allowedStatuses = ['watchlist', 'watching', 'watched'];

      if (!allowedStatuses.includes(req.query.status)) {
        return res.status(400).json({
          message: 'Invalid status',
        });
      }

      filter.status = req.query.status;
    }

    const movies = await Movie.find(filter).sort({ createdAt: -1 });

    res.status(200).json(movies);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Get one movie belonging to the authenticated user
const getMovieById = async (req, res) => {
  try {
    const movie = await Movie.findOne({
      _id: req.params.id,
      userId: req.user._id,
    });

    if (!movie) {
      return res.status(404).json({ message: 'Movie not found' });
    }

    res.status(200).json(movie);
  } catch (error) {
    res.status(400).json({ message: 'Invalid movie ID' });
  }
};

// Add movie or TV show to the user's watchlist
const createMovie = async (req, res) => {
  try {
    const {
      tmdbId,
      mediaType = 'movie',
      title,
      year,
      posterPath = '',
      rating = 0,
      overview = '',
      genre = '',
      status = 'watchlist',
      personalRating = null,
      review = '',
    } = req.body;

    if (!title || year === undefined || year === null) {
      return res.status(400).json({
        message: 'Title and year are required',
      });
    }

    // Check duplicate only in this user's watchlist
    if (tmdbId !== undefined && tmdbId !== null) {
      const existingMovie = await Movie.findOne({
        userId: req.user._id,
        tmdbId,
        mediaType,
      });

      if (existingMovie) {
        return res.status(409).json({
          message: 'This movie or TV show is already in your list',
          movie: existingMovie,
        });
      }
    }

    const movie = await Movie.create({
      userId: req.user._id,
      tmdbId,
      mediaType,
      title,
      year,
      posterPath,
      rating,
      overview,
      genre,
      status,
      personalRating,
      review,
    });

    res.status(201).json(movie);
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({
        message: 'This movie or TV show is already in your list',
      });
    }

    res.status(400).json({ message: error.message });
  }
};

// Update a movie belonging to the authenticated user
const updateMovie = async (req, res) => {
  try {
    const allowedFields = [
      'title',
      'year',
      'posterPath',
      'rating',
      'overview',
      'genre',
      'status',
      'personalRating',
      'review',
    ];

    const updates = {};

    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        updates[field] = req.body[field];
      }
    }

    const movie = await Movie.findOneAndUpdate(
      {
        _id: req.params.id,
        userId: req.user._id,
      },
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!movie) {
      return res.status(404).json({ message: 'Movie not found' });
    }

    res.status(200).json(movie);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

// Delete a movie belonging to the authenticated user
const deleteMovie = async (req, res) => {
  try {
    const movie = await Movie.findOneAndDelete({
      _id: req.params.id,
      userId: req.user._id,
    });

    if (!movie) {
      return res.status(404).json({ message: 'Movie not found' });
    }

    res.status(200).json({
      message: 'Movie deleted successfully',
    });
  } catch (error) {
    res.status(400).json({ message: 'Invalid movie ID' });
  }
};

module.exports = {
  getMovies,
  getMovieById,
  createMovie,
  updateMovie,
  deleteMovie,
};
