# GitHub Streak Tracker

A lightweight macOS application with a Node.js server that tracks your GitHub contribution streak and displays it in the menu bar and as a widget.

## Architecture

This project consists of two main components:

1. **Server** (`/server`) - Node.js backend that handles GitHub API requests and token management
2. **Client** (`/client`) - Swift macOS application with WidgetKit extension

## Features

- 🔥 Real-time GitHub contribution streak tracking
- 📊 Menu bar display with current and longest streaks
- 📱 WidgetKit widget for quick streak overview
- 🔐 Secure token storage using macOS Keychain
- ⚡ Efficient caching with App Group sharing
- 🌐 Configurable server endpoint
- 🎨 Beautiful, native macOS UI

## Quick Start

### Prerequisites

- Node.js 18.0.0 or higher
- Xcode 15.0 or higher
- macOS 13.0 or higher
- GitHub Personal Access Token

### Server Setup

1. Navigate to the server directory:
```bash
cd server
```

2. Install dependencies:
```bash
npm install
```

3. Configure environment:
```bash
cp env.example .env
# Edit .env with your configuration
```

4. Start the server:
```bash
npm run dev
```

The server will start on `http://localhost:3000` by default.

### Client Setup

1. Open the Xcode project:
```bash
cd client
open GitHubStreak.xcodeproj
```

2. Configure the App Group identifier in both targets:
   - Main app: `com.githubstreak.app`
   - Widget: `com.githubstreak.app.widget`

3. Build and run the project in Xcode

4. Configure your GitHub token in the app settings

## Configuration

### Server Configuration

Key environment variables in `.env`:

```env
PORT=3000
NODE_ENV=development
GITHUB_API_URL=https://api.github.com/graphql
JWT_SECRET=your_jwt_secret_key_here
CORS_ORIGIN=http://localhost:3000
CACHE_TTL=3600
MAX_CACHE_SIZE=100
```

### Client Configuration

The macOS app stores configuration in UserDefaults and Keychain:

- **GitHub Token**: Stored securely in Keychain
- **Server URL**: Configurable in settings (default: `http://localhost:3000`)
- **Refresh Interval**: How often to fetch new data (default: 60 minutes)
- **Display Options**: Local time, heatmap visibility, etc.

## API Endpoints

### Authentication
- `POST /api/auth/validate` - Validate GitHub token

### GitHub Data
- `GET /api/github/contributions` - Get user contributions
- `GET /api/github/streak` - Get streak data
- `GET /api/github/profile` - Get user profile

### Health
- `GET /health` - Server health check

## Project Structure

```
GitHubStreakTracker/
├── server/                 # Node.js backend
│   ├── src/
│   │   ├── routes/        # API routes
│   │   ├── services/      # Business logic
│   │   ├── middleware/    # Express middleware
│   │   └── utils/         # Utility functions
│   ├── package.json
│   └── README.md
├── client/                 # Swift macOS app
│   ├── GitHubStreak/      # Main app
│   │   ├── Controllers/   # UI controllers
│   │   ├── Services/      # Network & auth services
│   │   ├── Models/        # Data models
│   │   └── Utils/         # Helper classes
│   ├── GitHubStreakWidget/ # Widget extension
│   └── GitHubStreak.xcodeproj
└── README.md
```

## Development

### Server Development

```bash
cd server
npm run dev    # Start with nodemon
npm test       # Run tests
npm run lint   # Run ESLint
```

### Client Development

1. Open `GitHubStreak.xcodeproj` in Xcode
2. Select the appropriate target (app or widget)
3. Build and run

### Testing

#### Server Tests
```bash
cd server
npm test
```

#### Client Tests
Run tests in Xcode using the built-in test runner.

## Deployment

### Server Deployment

1. Set `NODE_ENV=production`
2. Configure production environment variables
3. Use a process manager like PM2
4. Set up reverse proxy (nginx/Apache)
5. Configure SSL/TLS

### Client Deployment

1. Archive the app in Xcode
2. Export for distribution
3. Sign with your developer certificate
4. Notarize for distribution outside the App Store

## Security

- GitHub tokens are stored securely in macOS Keychain
- All API communication uses HTTPS in production
- Rate limiting prevents API abuse
- Input validation and sanitization
- No sensitive data stored in plain text

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Troubleshooting

### Common Issues

1. **Widget not updating**: Check App Group configuration and entitlements
2. **Token validation fails**: Verify token has correct permissions (`read:user`)
3. **Server connection errors**: Check server URL and network connectivity
4. **Build errors**: Ensure Xcode and macOS versions meet requirements

### Debug Mode

Enable debug logging by setting `NODE_ENV=development` for the server and using Xcode's debug console for the client.

## Support

For issues and questions:
1. Check the troubleshooting section
2. Review the GitHub issues
3. Create a new issue with detailed information

---

Built with ❤️ for GitHub contributors
