import express, { Request, Response, NextFunction } from 'express';
import indexRouter from './routes/index';
import healthRouter from './routes/health';

/**
 * Express application setup
 * Configures middleware, routes, error handling, and 404 handler
 */
const createApp = (): express.Application => {
  const app = express();

  // Middleware
  app.use(express.json());
  app.use(express.urlencoded({ extended: true }));

  // Request/response logging middleware
  app.use((req: Request, res: Response, next: NextFunction) => {
    const startTime = Date.now();
    const requestId = `${Date.now()}-${Math.random().toString(36).substring(2, 11)}`;

    // Log request
    console.log(`[${new Date().toISOString()}] [${requestId}] ${req.method} ${req.path}`, {
      ip: req.ip,
      userAgent: req.get('user-agent'),
      contentType: req.get('content-type'),
    });

    // Capture response finish event
    res.on('finish', () => {
      const duration = Date.now() - startTime;
      console.log(
        `[${new Date().toISOString()}] [${requestId}] ${req.method} ${req.path} ${res.statusCode} ${duration}ms`
      );
    });

    next();
  });

  // Routes
  app.use('/', indexRouter);
  app.use('/health', healthRouter);

  // 404 handler for undefined routes
  app.use((req: Request, res: Response) => {
    res.status(404).json({
      error: 'NotFound',
      message: `Route ${req.method} ${req.path} not found`,
    });
  });

  // Error handling middleware
  app.use((err: Error, _req: Request, res: Response, _next: NextFunction) => {
    console.error('Error:', err);

    // Don't leak error details in production
    const isDevelopment = process.env.NODE_ENV === 'development';

    res.status(500).json({
      error: 'InternalServerError',
      message: isDevelopment ? err.message : 'An unexpected error occurred',
      ...(isDevelopment && { stack: err.stack }),
    });
  });

  return app;
};

export default createApp;

