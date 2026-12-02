
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middleware/authMiddleware');

const {
  getMovies,
  getMovieById,
  createMovie,
  updateMovie,
  deleteMovie,
} = require('../controllers/movieController');

// Protect all movie routes
router.use(authMiddleware);

// GET all movies belonging to the logged-in user
router.get('/', getMovies);

// POST a new movie or TV show
router.post('/', createMovie);

// GET one movie by MongoDB ID
router.get('/:id', getMovieById);

// UPDATE movie information
router.put('/:id', updateMovie);

// DELETE movie
router.delete('/:id', deleteMovie);

module.exports = router;
