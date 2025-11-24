import request from 'supertest';
import createApp from '../../src/app';

describe('GET /', () => {
  let app: ReturnType<typeof createApp>;

  beforeEach(() => {
    app = createApp();
  });

  afterEach(() => {
    // Cleanup: app instance is recreated in beforeEach, no persistent state to clean
  });

  it('should return "hello world" with HTTP 200 status', async () => {
    const response = await request(app).get('/');

    expect(response.status).toBe(200);
    expect(response.type).toMatch(/text\/plain/);
    expect(response.text).toBe('hello world');
  });

  it('should return text/plain content type', async () => {
    const response = await request(app).get('/');

    expect(response.headers['content-type']).toMatch(/text\/plain/);
  });

  it('should return 200 status code for successful requests', async () => {
    const response = await request(app).get('/');
    expect(response.status).toBe(200);
  });
});

