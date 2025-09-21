# GitHub Streak Server

Node.js server for the GitHub Streak Tracker application. This server handles GitHub API requests, token management, and provides a REST API for the macOS client.

## Features

- GitHub GraphQL API integration
- Personal Access Token validation
- OAuth flow support (optional)
- Contribution streak calculation
- Caching for improved performance
- Rate limiting and security middleware
- Comprehensive error handling

## Prerequisites

- Node.js 18.0.0 or higher
- npm or yarn
- GitHub Personal Access Token (for testing)

## Installation

1. Clone the repository and navigate to the server directory:
```bash
cd server
```

2. Install dependencies:
```bash
npm install
```

3. Copy the environment file and configure:
```bash
cp env.example .env
```

4. Edit `.env` file with your configuration:
```env
PORT=3000
NODE_ENV=development
GITHUB_API_URL=https://api.github.com/graphql
JWT_SECRET=your_jwt_secret_key_here
CORS_ORIGIN=http://localhost:3000
CACHE_TTL=3600
MAX_CACHE_SIZE=100
```

## Running the Server

### Development
```bash
npm run dev
```

### Production
```bash
npm start
```

The server will start on the port specified in your `.env` file (default: 3000).

## API Endpoints

### Authentication

#### POST `/api/auth/validate`
Validate a GitHub Personal Access Token.

**Request:**
```json
{
  "token": "your_github_token"
}
```

**Response:**
```json
{
  "valid": true,
  "message": "Token is valid"
}
```

### GitHub Data

#### GET `/api/github/contributions`
Get user contributions for a date range.

**Query Parameters:**
- `username` (required): GitHub username
- `from` (optional): Start date (ISO string)
- `to` (optional): End date (ISO string)

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Response:**
```json
{
  "username": "octocat",
  "name": "The Octocat",
  "avatarUrl": "https://github.com/images/error/octocat_happy.gif",
  "totalContributions": 1234,
  "days": [
    {
      "date": "2024-01-01",
      "count": 5,
      "weekday": 1
    }
  ]
}
```

#### GET `/api/github/streak`
Get streak data for a user.

**Query Parameters:**
- `username` (required): GitHub username

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Response:**
```json
{
  "username": "octocat",
  "currentStreak": 7,
  "longestStreak": 120,
  "totalContributions": 1234,
  "lastContributionDate": "2024-01-15",
  "lastUpdated": "2024-01-15T10:00:00.000Z"
}
```

#### GET `/api/github/profile`
Get user profile information.

**Headers:**
```
Authorization: Bearer <jwt_token>
```

**Response:**
```json
{
  "login": "octocat",
  "name": "The Octocat",
  "email": "octocat@github.com",
  "avatarUrl": "https://github.com/images/error/octocat_happy.gif",
  "bio": "GitHub's mascot",
  "company": "GitHub",
  "location": "San Francisco",
  "websiteUrl": "https://github.com",
  "createdAt": "2011-01-25T18:44:36Z"
}
```

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PORT` | Server port | 3000 |
| `NODE_ENV` | Environment | development |
| `GITHUB_API_URL` | GitHub GraphQL API URL | https://api.github.com/graphql |
| `GITHUB_CLIENT_ID` | GitHub OAuth client ID | - |
| `GITHUB_CLIENT_SECRET` | GitHub OAuth client secret | - |
| `JWT_SECRET` | JWT signing secret | - |
| `CORS_ORIGIN` | CORS allowed origin | http://localhost:3000 |
| `CACHE_TTL` | Cache time-to-live (seconds) | 3600 |
| `MAX_CACHE_SIZE` | Maximum cache entries | 100 |
| `RATE_LIMIT_WINDOW_MS` | Rate limit window (ms) | 900000 |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window | 100 |

## Development

### Project Structure

```
server/
├── src/
│   ├── index.js              # Main server file
│   ├── routes/               # API routes
│   │   ├── auth.js          # Authentication routes
│   │   └── github.js        # GitHub data routes
│   ├── services/            # Business logic
│   │   ├── authService.js   # Authentication service
│   │   └── githubService.js # GitHub API service
│   ├── middleware/          # Express middleware
│   │   ├── auth.js         # Authentication middleware
│   │   └── errorHandler.js # Error handling
│   └── utils/              # Utility functions
│       └── logger.js       # Logging configuration
├── logs/                   # Log files
├── package.json
├── env.example
└── README.md
```

### Testing

Run tests:
```bash
npm test
```

### Linting

Run ESLint:
```bash
npm run lint
```

## Security

- All API endpoints (except health check) require authentication
- Rate limiting is enabled to prevent abuse
- CORS is configured for specific origins
- Security headers are set using Helmet
- Input validation and sanitization
- Comprehensive error handling without information leakage

## Caching

The server implements in-memory caching for:
- User contributions data
- Streak calculations
- User profile information

Cache TTL and size can be configured via environment variables.

## Logging

Logs are written to:
- `logs/combined.log` - All logs
- `logs/error.log` - Error logs only
- Console output (development only)

Log levels can be configured via the `LOG_LEVEL` environment variable.

## Deployment

For production deployment:

1. Set `NODE_ENV=production`
2. Configure proper JWT secret
3. Set up proper CORS origins
4. Configure logging
5. Set up process management (PM2, systemd, etc.)
6. Configure reverse proxy (nginx, Apache)
7. Set up SSL/TLS certificates

## License

MIT
