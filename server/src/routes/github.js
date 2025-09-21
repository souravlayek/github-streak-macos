const express = require('express');
const router = express.Router();
const { getContributions, getStreakData } = require('../services/githubService');
const { authenticateToken } = require('../middleware/auth');
const { logger } = require('../utils/logger');

// Get user contributions
router.get('/contributions', authenticateToken, async (req, res) => {
  try {
    const { username, from, to } = req.query;
    const token = req.user.token;

    if (!username) {
      return res.status(400).json({ error: 'Username is required' });
    }

    const contributions = await getContributions(username, token, from, to);
    res.json(contributions);
  } catch (error) {
    logger.error('Error fetching contributions:', error);
    res.status(500).json({ error: 'Failed to fetch contributions' });
  }
});

// Get streak data (current streak, longest streak, etc.)
router.get('/streak', authenticateToken, async (req, res) => {
  try {
    const { username } = req.query;
    const token = req.user.token;

    if (!username) {
      return res.status(400).json({ error: 'Username is required' });
    }

    const streakData = await getStreakData(username, token);
    res.json(streakData);
  } catch (error) {
    logger.error('Error fetching streak data:', error);
    res.status(500).json({ error: 'Failed to fetch streak data' });
  }
});

// Get user profile information
router.get('/profile', authenticateToken, async (req, res) => {
  try {
    const token = req.user.token;
    const profile = await getProfile(token);
    res.json(profile);
  } catch (error) {
    logger.error('Error fetching profile:', error);
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
});

module.exports = router;
