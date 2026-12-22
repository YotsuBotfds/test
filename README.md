# Static compendium and local test server

The offline site is at the repository root. Its files include `index.html`,
`sw.js`, `guides/`, `js/` and `data/`. The Express helper serves only
`public/`. See [CHANGELOG.md](CHANGELOG.md) for the site history.

## Maintenance

Use Node 24 and `npm ci`. Run `npm test`, `npm run build`,
`npm run build:validate` and `npm run check-sizes` separately. Validation
reports missing local files. The size check enforces the original budgets.
After adding or renaming site files, run `npm run build:cache` and review
the generated service worker change before committing it.

The service worker saves the shell at installation. Save guide categories
while online and check them offline before use. Each site manages its own
caches. Local development on localhost disables automatic registration.

## Local test server

A simple Express.js server for local testing of static files and basic APIs.

### Setup

1. Make sure you have [Node.js](https://nodejs.org/) installed
2. Navigate to this directory in your terminal
3. Install dependencies:
   ```bash
   npm ci
   ```

### Running the Server

Start the server with:
```bash
npm start
```

The server will run at `http://localhost:3000`

### Express helper files

```
.
├── server.js          # Express server configuration
├── package.json       # Dependencies
├── public/            # Static files (HTML, CSS, JS)
│   └── index.html    # Main HTML file
└── README.md         # This file
```

### Features

- ✅ Serves static files (HTML, CSS, JS, images, etc.) from the `public/` directory
- ✅ JSON parsing for API requests
- ✅ Health check endpoint at `/api/health`
- ✅ Automatic routing to `index.html` for SPA support
- ✅ Graceful shutdown with Ctrl+C

### Example Usage

1. Create a `public` directory:
   ```bash
   mkdir public
   ```

2. Add your HTML, CSS, and JavaScript files to the `public` directory

3. Start the server:
   ```bash
   npm start
   ```

4. Visit `http://localhost:3000` in your browser

### API Endpoints

- `GET /api/health` - Returns server status
  ```json
  { "status": "ok", "timestamp": "2024-01-15T10:30:00.000Z" }
  ```

### Stopping the Server

Press `Ctrl+C` in your terminal to stop the server.
