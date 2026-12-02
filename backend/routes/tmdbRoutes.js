
const express = require('express');
const router = express.Router();

const {
  searchMovies,
  searchTVShows,
  getMovieDetails,
  getTVShowDetails,
} = require('../services/tmdbService');

// Search movies
router.get('/movies', async (req, res) => {
  try {
    const { query, page = 1 } = req.query;

    if (!query || !query.trim()) {
      return res.status(400).json({
        message: 'Search query is required',
      });
    }

    const results = await searchMovies(query.trim(), page);
    res.status(200).json(results);
  } catch (error) {
    console.error('TMDB movie search error:', error.message);
    res.status(500).json({
      message: 'Failed to search movies',
    });
  }
});

// Search TV shows
router.get('/tv', async (req, res) => {
  try {
    const { query, page = 1 } = req.query;

    if (!query || !query.trim()) {
      return res.status(400).json({
        message: 'Search query is required',
      });
    }

    const results = await searchTVShows(query.trim(), page);
    res.status(200).json(results);
  } catch (error) {
    console.error('TMDB TV search error:', error.message);
    res.status(500).json({
      message: 'Failed to search TV shows',
    });
  }
});

// Movie details
router.get('/movies/:id', async (req, res) => {
  try {
    const movie = await getMovieDetails(req.params.id);
    res.status(200).json(movie);
  } catch (error) {
    console.error('TMDB movie details error:', error.message);
    res.status(500).json({
      message: 'Failed to get movie details',
    });
  }
});

// TV show details
router.get('/tv/:id', async (req, res) => {
  try {
    const show = await getTVShowDetails(req.params.id);
    res.status(200).json(show);
  } catch (error) {
    console.error('TMDB TV details error:', error.message);
    res.status(500).json({
      message: 'Failed to get TV show details',
    });
  }
});

module.exports = router;
