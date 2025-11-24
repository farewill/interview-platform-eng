import request from 'supertest';
import createApp from '../../src/app';

describe('Error Handling', () => {
  let app: ReturnType<typeof createApp>;

  beforeEach(() => {
    app = createApp();
  });

  afterEach(() => {
    // Cleanup: app instance is recreated in beforeEach, no persistent state to clean
  });

  it('should return 404 status code for undefined routes', async () => {
    const response = await request(app).get('/unknown-route');

    expect(response.status).toBe(404);
    expect(response.body).toHaveProperty('error', 'NotFound');
    expect(response.body).toHaveProperty('message');
    expect(response.body.message).toContain('Route');
    expect(response.body.message).toContain('not found');
  });

  it('should return 404 status code for POST to undefined routes', async () => {
    const response = await request(app).post('/unknown-route');

    expect(response.status).toBe(404);
    expect(response.body).toHaveProperty('error', 'NotFound');
  });

  it('should return 404 status code for PUT to undefined routes', async () => {
    const response = await request(app).put('/unknown-route');

    expect(response.status).toBe(404);
    expect(response.body).toHaveProperty('error', 'NotFound');
  });

  it('should return 404 status code for DELETE to undefined routes', async () => {
    const response = await request(app).delete('/unknown-route');

    expect(response.status).toBe(404);
    expect(response.body).toHaveProperty('error', 'NotFound');
  });
});

