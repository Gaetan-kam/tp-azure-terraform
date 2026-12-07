const express = require('express');
const cors = require('cors');
const { CosmosClient } = require('@azure/cosmos');

const app = express();
app.use(cors());
app.use(express.json());

const endpoint = process.env.COSMOS_ENDPOINT || 'https://cosmos-teolia-dev.documents.azure.com:443/';
const key = process.env.COSMOS_KEY;
const databaseName = process.env.DATABASE_NAME || 'teolia-db';
const containerName = process.env.CONTAINER_NAME || 'items';

let container;
try {
  const client = new CosmosClient({ endpoint, key });
  const database = client.database(databaseName);
  container = database.container(containerName);
  console.log('Cosmos DB connected');
} catch (error) {
  console.warn('Cosmos DB unavailable:', error.message);
}

app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    environment: process.env.ENVIRONMENT || 'unknown'
  });
});

app.get('/api/items', async (req, res) => {
  try {
    const { resources } = await container.items.readAll().fetchAll();
    res.json(resources);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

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

app.delete('/api/items/:id', async (req, res) => {
  try {
    // Le 2ème paramètre est la Partition Key. 
    // Ici, puisque la clé est "/id", sa valeur est la même que l'ID lui-même.
    await container.item(req.params.id, req.params.id).delete();
    res.status(204).send();
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, function () {
  console.log('API Teolia listening on port ' + PORT);
});
