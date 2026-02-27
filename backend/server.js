const express = require("express");
const { Pool } = require("pg");
const redis = require("redis");

const app = express();
app.use(express.json());

// CORS - allow frontend to call backend from different origin
app.use((_req, res, next) => {
  res.header("Access-Control-Allow-Origin", "*");
  res.header("Access-Control-Allow-Headers", "Origin, X-Requested-With, Content-Type, Accept");
  next();
});

const pool = new Pool({
  host: process.env.DB_HOST || "postgres",
  user: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD || "password",
  database: process.env.DB_NAME || "shopmicro",
  port: Number(process.env.DB_PORT || 5432),
});

const cache = redis.createClient({
  url: process.env.REDIS_URL || "redis://redis:6379",
});
cache.connect().catch(() => {});

// Simple metrics counters
let requestCount = 0;
let errorCount = 0;

app.get("/health", async (_req, res) => {
  res.json({ status: "ok", service: "backend" });
});

app.get("/metrics", (_req, res) => {
  res.set("Content-Type", "text/plain; version=0.0.4");
  res.send(
    `# HELP http_requests_total Total HTTP requests\n` +
    `# TYPE http_requests_total counter\n` +
    `http_requests_total{job="backend"} ${requestCount}\n` +
    `# HELP http_errors_total Total HTTP errors\n` +
    `# TYPE http_errors_total counter\n` +
    `http_errors_total{job="backend"} ${errorCount}\n` +
    `# HELP up Service health\n` +
    `# TYPE up gauge\n` +
    `up{job="backend"} 1\n`
  );
});

app.get("/products", async (_req, res) => {
  requestCount++;
  try {
    // Try cache first, but don't let it block if Redis is down
    try {
      if (cache.isReady) {
        const cached = await cache.get("products");
        if (cached) return res.json(JSON.parse(cached));
      }
    } catch (_cacheErr) { /* cache miss, fall through to DB */ }

    const result = await pool.query("SELECT id, name, price FROM products ORDER BY id");

    // Try to populate cache but don't block on it
    try {
      if (cache.isReady) await cache.setEx("products", 30, JSON.stringify(result.rows));
    } catch (_cacheErr) { /* ignore cache write failure */ }

    res.json(result.rows);
  } catch (err) {
    errorCount++;
    res.status(500).json({ error: "backend_error", detail: err.message });
  }
});

app.listen(8080, () => console.log("backend listening on 8080"));