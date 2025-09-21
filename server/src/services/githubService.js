const axios = require('axios');
const NodeCache = require('node-cache');
const { logger } = require('../utils/logger');

// Cache configuration
const cache = new NodeCache({ 
  stdTTL: parseInt(process.env.CACHE_TTL) || 3600, // 1 hour default
  maxKeys: parseInt(process.env.MAX_CACHE_SIZE) || 100
});

const GITHUB_API_URL = process.env.GITHUB_API_URL || 'https://api.github.com/graphql';

// GraphQL query for contributions
const CONTRIBUTIONS_QUERY = `
  query ($login: String!, $from: DateTime!, $to: DateTime!) {
    user(login: $login) {
      login
      name
      avatarUrl
      contributionsCollection(from: $from, to: $to) {
        contributionCalendar {
          totalContributions
          weeks {
            contributionDays {
              date
              contributionCount
              weekday
            }
          }
        }
      }
    }
  }
`;

// GraphQL query for user profile
const PROFILE_QUERY = `
  query {
    viewer {
      login
      name
      email
      avatarUrl
      bio
      company
      location
      websiteUrl
      createdAt
    }
  }
`;

/**
 * Make authenticated request to GitHub GraphQL API
 */
async function makeGraphQLRequest(query, variables, token) {
  try {
    const response = await axios.post(GITHUB_API_URL, {
      query,
      variables
    }, {
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json',
        'User-Agent': 'GitHub-Streak-Tracker/1.0'
      },
      timeout: 10000
    });

    if (response.data.errors) {
      throw new Error(`GraphQL errors: ${JSON.stringify(response.data.errors)}`);
    }

    return response.data.data;
  } catch (error) {
    logger.error('GraphQL request failed:', error.message);
    throw error;
  }
}

/**
 * Get user contributions for a date range
 */
async function getContributions(username, token, from, to) {
  const cacheKey = `contributions:${username}:${from}:${to}`;
  
  // Check cache first
  const cached = cache.get(cacheKey);
  if (cached) {
    logger.info(`Cache hit for contributions: ${username}`);
    return cached;
  }

  try {
    // Default to last year if no dates provided
    const fromDate = from || new Date(Date.now() - 365 * 24 * 60 * 60 * 1000).toISOString();
    const toDate = to || new Date().toISOString();

    const variables = {
      login: username,
      from: fromDate,
      to: toDate
    };

    const data = await makeGraphQLRequest(CONTRIBUTIONS_QUERY, variables, token);
    
    if (!data.user) {
      throw new Error('User not found');
    }

    const contributions = {
      username: data.user.login,
      name: data.user.name,
      avatarUrl: data.user.avatarUrl,
      totalContributions: data.user.contributionsCollection.contributionCalendar.totalContributions,
      days: []
    };

    // Flatten weeks into days array
    data.user.contributionsCollection.contributionCalendar.weeks.forEach(week => {
      week.contributionDays.forEach(day => {
        contributions.days.push({
          date: day.date,
          count: day.contributionCount,
          weekday: day.weekday
        });
      });
    });

    // Sort days by date
    contributions.days.sort((a, b) => new Date(a.date) - new Date(b.date));

    // Cache the result
    cache.set(cacheKey, contributions);
    
    return contributions;
  } catch (error) {
    logger.error(`Error fetching contributions for ${username}:`, error.message);
    throw error;
  }
}

/**
 * Get streak data (current streak, longest streak, etc.)
 */
async function getStreakData(username, token) {
  const cacheKey = `streak:${username}`;
  
  // Check cache first
  const cached = cache.get(cacheKey);
  if (cached) {
    logger.info(`Cache hit for streak: ${username}`);
    return cached;
  }

  try {
    const contributions = await getContributions(username, token);
    const streakData = calculateStreaks(contributions.days);
    
    const result = {
      username: contributions.username,
      currentStreak: streakData.currentStreak,
      longestStreak: streakData.longestStreak,
      totalContributions: contributions.totalContributions,
      lastContributionDate: streakData.lastContributionDate,
      lastUpdated: new Date().toISOString()
    };

    // Cache the result
    cache.set(cacheKey, result);
    
    return result;
  } catch (error) {
    logger.error(`Error calculating streak for ${username}:`, error.message);
    throw error;
  }
}

/**
 * Calculate current and longest streaks from contribution days
 */
function calculateStreaks(days) {
  if (!days || days.length === 0) {
    return {
      currentStreak: 0,
      longestStreak: 0,
      lastContributionDate: null
    };
  }

  // Sort days by date (most recent first)
  const sortedDays = [...days].sort((a, b) => new Date(b.date) - new Date(a.date));
  
  let currentStreak = 0;
  let longestStreak = 0;
  let tempStreak = 0;
  let lastContributionDate = null;
  
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  
  // Calculate current streak
  for (let i = 0; i < sortedDays.length; i++) {
    const day = sortedDays[i];
    const dayDate = new Date(day.date);
    dayDate.setHours(0, 0, 0, 0);
    
    // Skip future dates
    if (dayDate > today) continue;
    
    // If this is the first day we're checking and it has contributions
    if (i === 0 && day.count > 0) {
      currentStreak = 1;
      lastContributionDate = day.date;
      continue;
    }
    
    // If this day has contributions
    if (day.count > 0) {
      if (i === 0 || isConsecutiveDay(sortedDays[i-1].date, day.date)) {
        currentStreak++;
        lastContributionDate = day.date;
      } else {
        break; // Streak broken
      }
    } else {
      // No contributions on this day
      if (i === 0) {
        // If today has no contributions, check yesterday
        continue;
      } else {
        break; // Streak broken
      }
    }
  }
  
  // Calculate longest streak
  tempStreak = 0;
  for (let i = 0; i < sortedDays.length; i++) {
    const day = sortedDays[i];
    
    if (day.count > 0) {
      if (i === 0 || isConsecutiveDay(sortedDays[i-1].date, day.date)) {
        tempStreak++;
      } else {
        longestStreak = Math.max(longestStreak, tempStreak);
        tempStreak = 1;
      }
    } else {
      longestStreak = Math.max(longestStreak, tempStreak);
      tempStreak = 0;
    }
  }
  longestStreak = Math.max(longestStreak, tempStreak);
  
  return {
    currentStreak,
    longestStreak,
    lastContributionDate
  };
}

/**
 * Check if two dates are consecutive days
 */
function isConsecutiveDay(date1, date2) {
  const d1 = new Date(date1);
  const d2 = new Date(date2);
  const diffTime = Math.abs(d1 - d2);
  const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  return diffDays === 1;
}

/**
 * Get user profile information
 */
async function getProfile(token) {
  const cacheKey = `profile:${token.substring(0, 10)}`;
  
  // Check cache first
  const cached = cache.get(cacheKey);
  if (cached) {
    logger.info('Cache hit for profile');
    return cached;
  }

  try {
    const data = await makeGraphQLRequest(PROFILE_QUERY, {}, token);
    
    if (!data.viewer) {
      throw new Error('Unable to fetch profile');
    }

    const profile = {
      login: data.viewer.login,
      name: data.viewer.name,
      email: data.viewer.email,
      avatarUrl: data.viewer.avatarUrl,
      bio: data.viewer.bio,
      company: data.viewer.company,
      location: data.viewer.location,
      websiteUrl: data.viewer.websiteUrl,
      createdAt: data.viewer.createdAt
    };

    // Cache the result
    cache.set(cacheKey, profile);
    
    return profile;
  } catch (error) {
    logger.error('Error fetching profile:', error.message);
    throw error;
  }
}

module.exports = {
  getContributions,
  getStreakData,
  getProfile
};
