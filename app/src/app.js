const express = require('express');
const helmet = require('helmet');
const os = require('os');
const path = require('path');

function createApp() {
  const app = express();

  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          scriptSrc: ["'self'", "'unsafe-inline'"],
          styleSrc: ["'self'", "'unsafe-inline'"],
        },
      },
    })
  );
  app.use(express.json());
  app.use(express.static(path.join(__dirname, '..', 'public')));

  const tasks = [
    { id: 1, title: 'Provision VPC with Public & Private Subnets', status: 'done' },
    { id: 2, title: 'Configure ALB + EC2 Auto Scaling Group', status: 'done' },
    { id: 3, title: 'Enforce IMDSv2, Encrypted EBS & SSM Access', status: 'in-progress' },
  ];

  // ALB Target Group health check endpoint
  app.get('/health', (req, res) => {
    res.status(200).json({
      status: 'healthy',
      uptimeSeconds: Math.floor(process.uptime()),
      timestamp: new Date().toISOString(),
    });
  });

  // Runtime metadata endpoint (shows load balancing across ASG instances)
  app.get('/api/info', (req, res) => {
    res.json({
      service: 'aws-devops-portfolio-webapp',
      version: process.env.APP_VERSION || '1.0.0',
      environment: process.env.NODE_ENV || 'development',
      hostname: os.hostname(),
      platform: `${os.type()} ${os.release()}`,
      uptimeSeconds: Math.floor(process.uptime()),
      memoryUsageMB: Math.round(process.memoryUsage().rss / 1024 / 1024),
    });
  });

  // Simple CRUD endpoints for the interactive checklist UI
  app.get('/api/tasks', (req, res) => {
    res.json(tasks);
  });

  app.post('/api/tasks', (req, res) => {
    const title = typeof req.body?.title === 'string' ? req.body.title.trim() : '';
    if (!title || title.length > 120) {
      return res.status(400).json({ error: 'Task title is required (max 120 chars).' });
    }
    const task = {
      id: tasks.length ? Math.max(...tasks.map((t) => t.id)) + 1 : 1,
      title,
      status: 'pending',
    };
    tasks.push(task);
    res.status(201).json(task);
  });

  app.patch('/api/tasks/:id', (req, res) => {
    const id = Number(req.params.id);
    const task = tasks.find((t) => t.id === id);
    if (!task) {
      return res.status(404).json({ error: 'Task not found.' });
    }
    const nextStatus = req.body?.status;
    if (!['pending', 'in-progress', 'done'].includes(nextStatus)) {
      return res.status(400).json({ error: 'Invalid status.' });
    }
    task.status = nextStatus;
    res.json(task);
  });

  app.delete('/api/tasks/:id', (req, res) => {
    const id = Number(req.params.id);
    const idx = tasks.findIndex((t) => t.id === id);
    if (idx === -1) {
      return res.status(404).json({ error: 'Task not found.' });
    }
    tasks.splice(idx, 1);
    res.status(204).send();
  });

  return app;
}

module.exports = { createApp };
