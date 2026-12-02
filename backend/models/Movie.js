
const mongoose = require('mongoose');

const movieSchema = new mongoose.Schema(
  {
    // Owner of this movie
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },

    // TMDB information
    tmdbId: {
      type: Number,
      default: null,
    },

    mediaType: {
      type: String,
      enum: ['movie', 'tv'],
      default: 'movie',
    },

    title: {
      type: String,
      required: true,
      trim: true,
    },

    year: {
      type: Number,
      required: true,
    },

    posterPath: {
      type: String,
      default: '',
    },

    rating: {
      type: Number,
      default: 0,
      min: 0,
      max: 10,
    },

    overview: {
      type: String,
      default: '',
    },

    genre: {
      type: String,
      default: '',
    },

    // Personal watchlist information
    status: {
      type: String,
      enum: ['watchlist', 'watching', 'watched'],
      default: 'watchlist',
    },

    personalRating: {
      type: Number,
      default: null,
      min: 0,
      max: 10,
    },

    review: {
      type: String,
      default: '',
      trim: true,
      maxlength: 2000,
    },
  },
  {
    timestamps: true,
  }
);

// Prevent duplicate TMDB movies in the same user's list
movieSchema.index(
  { userId: 1, tmdbId: 1, mediaType: 1 },
  {
    unique: true,
    partialFilterExpression: {
      tmdbId: { $type: 'number' },
    },
  }
);

module.exports = mongoose.model('Movie', movieSchema);
