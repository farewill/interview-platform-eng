# Hello World API

A minimal REST API service built with Express.js and TypeScript that provides a root endpoint returning "hello world" and a healthcheck endpoint for monitoring.

## Features

- **GET /** - Returns "hello world" message
- **GET /health** - Returns health status with timestamp
- TypeScript for type safety
- Comprehensive test coverage
- CI/CD pipeline support

## Prerequisites

- Node.js LTS (20.x or 22.x)
- npm (comes with Node.js)
- Terraform (for infrastructure)
- Docker (for LocalStack)

## Installation

```bash
# Install dependencies
npm install
```

## Development

```bash
# Start development server with hot reload
npm run dev

# Build for production
npm run build

# Start production server
npm start
```

## Testing

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Run tests with coverage
npm run test:coverage
```

## Code Quality

```bash
# Lint code
npm run lint

# Format code
npm run format

# Type check
npm run type-check
```

## API Endpoints

### GET /

Returns a simple "hello world" greeting message.

**Request:**
```bash
curl http://localhost:3000/
```

**Response:**
```
hello world
```

**Status Codes:**
- `200 OK`: Success
- `500 Internal Server Error`: Server error

---

### GET /health

Returns the health status of the API service.

**Request:**
```bash
curl http://localhost:3000/health
```

**Response:**
```json
{
  "status": "healthy",
  "timestamp": "2025-01-27T12:00:00.000Z"
}
```

**Status Codes:**
- `200 OK`: Service is healthy
- `500 Internal Server Error`: Server error

---

### 404 Not Found

Any undefined routes return a 404 error.

**Response:**
```json
{
  "error": "NotFound",
  "message": "Route GET /unknown not found"
}
```

## Environment Variables

The following environment variables can be configured:

- `PORT` - Server port (default: 3000)
- `NODE_ENV` - Environment mode: `development`, `test`, or `production` (default: `development`)

See `.env.example` for a template.

## Project Structure

```
projects/hello-world-api/
├── src/
│   ├── routes/
│   │   ├── index.ts          # Root endpoint handler
│   │   └── health.ts         # Healthcheck endpoint handler
│   ├── app.ts                # Express app setup
│   └── server.ts             # Server entry point
├── tests/
│   ├── integration/          # Integration tests
│   │   ├── index.test.ts
│   │   └── health.test.ts
│   └── unit/                 # Unit tests
├── dist/                     # Compiled JavaScript (generated)
├── package.json
├── tsconfig.json
└── buildspec.yml             # CodeBuild configuration
```

## Performance Requirements

- Root endpoint (`GET /`): Responds within 1 second (99% of requests)
- Healthcheck endpoint (`GET /health`): Responds within 500ms (99% of requests)

## CI/CD

The project includes a CodeBuild buildspec.yml for automated testing and deployment:

1. Install dependencies
2. Lint and type check
3. Run tests
4. Build application
5. Deploy to target environment
6. Verify deployment with healthcheck

## Local Development with LocalStack

See the [quickstart guide](../../../specs/001-hello-world-api/quickstart.md) for instructions on running the API with LocalStack for local AWS service emulation.

## License

UNLICENSED

