const express = require('express');
const router = express.Router();
const { validateToken, exchangeCodeForToken } = require('../services/authService');
const { logger } = require('../utils/logger');

// Validate GitHub token
router.post('/validate', async (req, res) => {
  try {
    const { token } = req.body;

    if (!token) {
      return res.status(400).json({ error: 'Token is required' });
    }

    const isValid = await validateToken(token);
    
    if (isValid) {
      res.json({ valid: true, message: 'Token is valid' });
    } else {
      res.status(401).json({ valid: false, message: 'Invalid token' });
    }
  } catch (error) {
    logger.error('Error validating token:', error);
    res.status(500).json({ error: 'Failed to validate token' });
  }
});

// OAuth callback (if implementing OAuth flow)
router.post('/oauth/callback', async (req, res) => {
  try {
    const { code } = req.body;

    if (!code) {
      return res.status(400).json({ error: 'Authorization code is required' });
    }

    const tokenData = await exchangeCodeForToken(code);
    res.json(tokenData);
  } catch (error) {
    logger.error('Error exchanging code for token:', error);
    res.status(500).json({ error: 'Failed to exchange code for token' });
  }
});

module.exports = router;
