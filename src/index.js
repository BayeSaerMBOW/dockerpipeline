
const express = require('express');
const path = require('path');
const app = express();
const PORT = process.env.PORT || 3000;

// Middleware pour servir les fichiers statiques
app.use(express.static('public'));
app.use(express.json());

// Route principale - Page d'accueil
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Route de santé - Page de statut
app.get('/health', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'health.html'));
});

// Route API info - Page d'informations système
app.get('/api/info', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'info.html'));
});

// API JSON endpoints (pour AJAX)
app.get('/api/status', (req, res) => {
  res.json({
    status: 'OK',
    uptime: Math.floor(process.uptime()),
    timestamp: new Date().toISOString(),
    memory: process.memoryUsage()
  });
});

app.get('/api/system', (req, res) => {
  res.json({
    app: 'Mon App Docker',
    version: '1.0.0',
    node_version: process.version,
    platform: process.platform,
    memory_usage: process.memoryUsage(),
    environment: process.env.NODE_ENV || 'development'
  });
});

// Démarrage du serveur
app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server started on port ${PORT}`);
  console.log(`🏠 Home page: http://localhost:${PORT}`);
  console.log(`📊 Health page: http://localhost:${PORT}/health`);
  console.log(`🔍 Info page: http://localhost:${PORT}/api/info`);
});

// Gestion propre de l'arrêt
process.on('SIGTERM', () => {
  console.log('👋 SIGTERM received, shutting down gracefully');
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('👋 SIGINT received, shutting down gracefully');
  process.exit(0);
});