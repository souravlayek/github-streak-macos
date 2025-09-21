const axios = require('axios');
const { logger } = require('../utils/logger');

const GITHUB_API_URL = process.env.GITHUB_API_URL || 'https://api.github.com/graphql';
const GITHUB_CLIENT_ID = process.env.GITHUB_CLIENT_ID;
const GITHUB_CLIENT_SECRET = process.env.GITHUB_CLIENT_SECRET;

/**
 * Validate GitHub Personal Access Token
 */
async function validateToken(token) {
  try {
    const response = await axios.get('https://api.github.com/user', {
      headers: {
        'Authorization': `Bearer ${token}`,
        'User-Agent': 'GitHub-Streak-Tracker/1.0'
      },
      timeout: 5000
    });

    return response.status === 200;
  } catch (error) {
    logger.error('Token validation failed:', error.message);
    return false;
  }
}

/**
 * Exchange OAuth code for access token
 */
async function exchangeCodeForToken(code) {
  try {
    if (!GITHUB_CLIENT_ID || !GITHUB_CLIENT_SECRET) {
      throw new Error('GitHub OAuth credentials not configured');
    }

    const response = await axios.post('https://github.com/login/oauth/access_token', {
      client_id: GITHUB_CLIENT_ID,
      client_secret: GITHUB_CLIENT_SECRET,
      code: code
    }, {
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      timeout: 10000
    });

    if (response.data.error) {
      throw new Error(`OAuth error: ${response.data.error_description || response.data.error}`);
    }

    return {
      access_token: response.data.access_token,
      token_type: response.data.token_type,
      scope: response.data.scope
    };
  } catch (error) {
    logger.error('OAuth token exchange failed:', error.message);
    throw error;
  }
}

/**
 * Get OAuth authorization URL
 */
function getOAuthUrl() {
  if (!GITHUB_CLIENT_ID) {
    throw new Error('GitHub OAuth client ID not configured');
  }

  const params = new URLSearchParams({
    client_id: GITHUB_CLIENT_ID,
    redirect_uri: 'http://localhost:3000/auth/callback',
    scope: 'read:user',
    state: generateRandomState()
  });

  return `https://github.com/login/oauth/authorize?${params.toString()}`;
}

/**
 * Generate random state for OAuth
 */
function generateRandomState() {
  return Math.random().toString(36).substring(2, 15) + 
         Math.random().toString(36).substring(2, 15);
}

module.exports = {
  validateToken,
  exchangeCodeForToken,
  getOAuthUrl
};
