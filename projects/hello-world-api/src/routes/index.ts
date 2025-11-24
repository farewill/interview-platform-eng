import { Router, Request, Response } from 'express';
import { version } from '../../package.json';

const router = Router();

/**
 * Type definition for root endpoint response
 */
type RootResponse = string;

/**
 * GET / endpoint handler
 * Returns a simple "hello world" greeting message
 * 
 * @param _req - Express request object (unused)
 * @param res - Express response object
 * @returns void
 */
const getRootHandler = (_req: Request, res: Response<RootResponse>): void => {
  try {
    res.type('text/plain');
    res.status(200).send(`hello world! Version: ${version} Timestamp: ${new Date().toISOString()}`);
  } catch (error) {
    console.error('Error in GET / endpoint:', error);
    throw error; // Let error handler middleware catch it
  }
};

router.get('/', getRootHandler);

export default router;

