import request from 'supertest';
import createApp from '../../src/app';

describe('GET /health', () => {
  let app: ReturnType<typeof createApp>;

  beforeEach(() => {
    app = createApp();
  });

  afterEach(() => {
    // Cleanup: app instance is recreated in beforeEach, no persistent state to clean
  });

  it('should return HTTP 200 status with JSON containing status "healthy" and timestamp', async () => {
    const response = await request(app).get('/health');

    expect(response.status).toBe(200);
    expect(response.type).toMatch(/application\/json/);
    expect(response.body).toHaveProperty('status', 'healthy');
    expect(response.body).toHaveProperty('timestamp');
    expect(typeof response.body.timestamp).toBe('string');
    // Verify timestamp is a valid ISO 8601 date string
    expect(() => new Date(response.body.timestamp)).not.toThrow();
    expect(new Date(response.body.timestamp).toISOString()).toBe(response.body.timestamp);
  });

  it('should return application/json content type', async () => {
    const response = await request(app).get('/health');

    expect(response.headers['content-type']).toMatch(/application\/json/);
  });

  it('should return a valid timestamp in ISO 8601 format', async () => {
    const response = await request(app).get('/health');
    const timestamp = response.body.timestamp;

    // Verify it's a valid ISO 8601 date string
    const date = new Date(timestamp);
    expect(date.toISOString()).toBe(timestamp);
  });

  it('should return 200 status code for successful requests', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
  });
});

