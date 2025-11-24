import { Router, Request, Response } from 'express';

const router = Router();

/**
 * Type definition for health endpoint response
 */
interface HealthResponse {
  status: 'healthy' | 'unhealthy';
  timestamp: string;
}

/**
 * GET /health endpoint handler
 * Returns the health status of the API service.
 * Used by monitoring systems and deployment pipelines to verify service availability.
 * 
 * @param _req - Express request object (unused)
 * @param res - Express response object
 * @returns void
 */
const getHealthHandler = (_req: Request, res: Response<HealthResponse>): void => {
  try {
    res.status(200).json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    console.error('Error in GET /health endpoint:', error);
    throw error; // Let error handler middleware catch it
  }
};

router.get('/', getHealthHandler);

export default router;

