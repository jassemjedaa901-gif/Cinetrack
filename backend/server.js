
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
const movieRoutes = require('./routes/movieRoutes');
const tmdbRoutes = require('./routes/tmdbRoutes');
const authRoutes = require('./routes/authRoutes');

// Test route
app.get('/', (req, res) => {
  res.json({
    message: 'Welcome to CineTrack API!',
    status: 'Server is running'
  });
});

// Authentication API
app.use('/api/auth', authRoutes);

// Movie CRUD API
app.use('/api/movies', movieRoutes);

// TMDB API
app.use('/api/tmdb', tmdbRoutes);

// MongoDB connection
mongoose
  .connect(process.env.MONGO_URI)
  .then(() => {
    console.log('MongoDB Connected Successfully');

    const PORT = process.env.PORT || 5000;

    app.listen(PORT, '0.0.0.0', () => {
      console.log(`CineTrack API running on port ${PORT}`);
    });
  })
  .catch((error) => {
    console.error('MongoDB Connection Error:', error.message);
  });
