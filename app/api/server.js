const express = require('express');
const cors = require('cors');
const { CosmosClient } = require('@azure/cosmos');

const app = express();
app.use(cors());
app.use(express.json());

// Configuration Cosmos DB via variables d'environnement (injectées par Container Apps)
const endpoint = process.env.COSMOS_ENDPOINT || 'https://localhost:8081';
const key = process.env.COSMOS_KEY;
const databaseName = process.env.DATABASE_NAME || 'appdb';
const containerName = process.env.CONTAINER_NAME || 'items';

// Client Cosmos DB
let container;

try {
  const client = new CosmosClient({ endpoint, key });
  const database = client.database(databaseName);
  container = database.container(containerName);
  console.log('Connexion Cosmos DB initialisée');
} catch (error) {
  console.warn('Cosmos DB non disponible (mode dégradé) :', error.message);
}

// Route Health Check
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    timestamp: new Date().toISOString(),
    environment: process.env.ENVIRONMENT || 'unknown'
  });
});

// Route : Lister tous les items
app.get('/api/items', async (req, res) => {
  try {
    const { resources } = await container.items.readAll().fetchAll();
    res.json(resources);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Route : Créer un item
app.post('/api/items', async (req, res) => {
  try {
    const item = {
      id: Date.now().toString(),
      ...req.body,
      createdAt: new Date().toISOString()
    };
    const { resource } = await container.items.create(item);
    res.status(201).json(resource);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Route : Supprimer un item
app.delete('/api/items/:id', async (req, res) => {
  try {
    await container.item(req.params.id).delete();
    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(\`API Teolia démarrée sur le port \${PORT}\`);
});