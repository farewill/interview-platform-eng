import request from 'supertest';
import createApp from '../../src/app';

describe('Performance Requirements', () => {
  let app: ReturnType<typeof createApp>;

  beforeEach(() => {
    app = createApp();
  });

  afterEach(() => {
    // Cleanup: app instance is recreated in beforeEach, no persistent state to clean
  });

  describe('GET /', () => {
    it('should respond within 1 second (99% requirement)', async () => {
      const startTime = Date.now();
      const response = await request(app).get('/');
      const duration = Date.now() - startTime;

      expect(response.status).toBe(200);
      expect(duration).toBeLessThan(1000); // 1 second = 1000ms
    });

    it('should consistently respond quickly (multiple requests)', async () => {
      const requests = Array.from({ length: 10 }, () => {
        const startTime = Date.now();
        return request(app)
          .get('/')
          .then((response) => ({
            status: response.status,
            duration: Date.now() - startTime,
          }));
      });

      const results = await Promise.all(requests);
      const allUnderLimit = results.every((result) => result.duration < 1000);

      expect(allUnderLimit).toBe(true);
      results.forEach((result) => {
        expect(result.status).toBe(200);
      });
    });
  });

  describe('GET /health', () => {
    it('should respond within 500ms (99% requirement)', async () => {
      const startTime = Date.now();
      const response = await request(app).get('/health');
      const duration = Date.now() - startTime;

      expect(response.status).toBe(200);
      expect(duration).toBeLessThan(500); // 500ms requirement
    });

    it('should consistently respond quickly (multiple requests)', async () => {
      const requests = Array.from({ length: 10 }, () => {
        const startTime = Date.now();
        return request(app)
          .get('/health')
          .then((response) => ({
            status: response.status,
            duration: Date.now() - startTime,
          }));
      });

      const results = await Promise.all(requests);
      const allUnderLimit = results.every((result) => result.duration < 500);

      expect(allUnderLimit).toBe(true);
      results.forEach((result) => {
        expect(result.status).toBe(200);
      });
    });
  });
});

