
const axios = require('axios');

const TMDB_BASE_URL = 'https://api.themoviedb.org/3';

const tmdbApi = axios.create({
  baseURL: TMDB_BASE_URL,
  params: {
    api_key: process.env.TMDB_API_KEY,
    language: 'fr-FR',
  },
  timeout: 15000,
});

// Search movies
const searchMovies = async (query, page = 1) => {
  const response = await tmdbApi.get('/search/movie', {
    params: { query, page },
  });

  return response.data;
};

// Search TV series
const searchTVShows = async (query, page = 1) => {
  const response = await tmdbApi.get('/search/tv', {
    params: { query, page },
  });

  return response.data;
};

// Get movie details
const getMovieDetails = async (id) => {
  const response = await tmdbApi.get(`/movie/${id}`);

  return response.data;
};

// Get TV show details
const getTVShowDetails = async (id) => {
  const response = await tmdbApi.get(`/tv/${id}`);

  return response.data;
};

module.exports = {
  searchMovies,
  searchTVShows,
  getMovieDetails,
  getTVShowDetails,
};
