const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');
const { createApp } = require('../src/app');

function request(server, method, path, body) {
  return new Promise((resolve, reject) => {
    const addr = server.address();
    const req = http.request(
      {
        hostname: '127.0.0.1',
        port: addr.port,
        path,
        method,
        headers: body ? { 'Content-Type': 'application/json' } : {},
      },
      (res) => {
        let data = '';
        res.on('data', (chunk) => (data += chunk));
        res.on('end', () => {
          resolve({
            status: res.statusCode,
            body: data ? JSON.parse(data) : null,
          });
        });
      }
    );
    req.on('error', reject);
    if (body) req.write(JSON.stringify(body));
    req.end();
  });
}

describe('Web App API', () => {
  it('returns healthy status on /health', async () => {
    const server = createApp().listen(0);
    try {
      const res = await request(server, 'GET', '/health');
      assert.equal(res.status, 200);
      assert.equal(res.body.status, 'healthy');
    } finally {
      server.close();
    }
  });

  it('creates and lists tasks', async () => {
    const server = createApp().listen(0);
    try {
      const createRes = await request(server, 'POST', '/api/tasks', { title: 'Verify ALB health' });
      assert.equal(createRes.status, 201);
      assert.equal(createRes.body.title, 'Verify ALB health');

      const listRes = await request(server, 'GET', '/api/tasks');
      assert.equal(listRes.status, 200);
      assert.ok(listRes.body.some((t) => t.title === 'Verify ALB health'));
    } finally {
      server.close();
    }
  });
});
