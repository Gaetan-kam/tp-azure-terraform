import { useState, useEffect } from 'react'
import './App.css'

const API_URL = import.meta.env.VITE_API_URL || 'https://ca-teolia-dev-api.salmonbay-e3c6763b.francecentral.azurecontainerapps.io/'

function App() {
  const [items, setItems] = useState([])
  const [newItem, setNewItem] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)

  useEffect(() => {
    fetchItems()
  }, [])

  const fetchItems = async () => {
    try {
      setLoading(true)
      const res = await fetch(`${API_URL}/api/items`)
      if (!res.ok) throw new Error('Erreur réseau')
      const data = await res.json()
      setItems(data)
      setError(null)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  const addItem = async (e) => {
    e.preventDefault()
    if (!newItem.trim()) return
    try {
      const res = await fetch(`${API_URL}/api/items`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ label: newItem })
      })
      if (!res.ok) throw new Error('Erreur lors de la création')
      setNewItem('')
      await fetchItems()
    } catch (err) {
      setError(err.message)
    }
  }

  const deleteItem = async (id) => {
    try {
      const res = await fetch(`${API_URL}/api/items/${id}`, { method: 'DELETE' })
      if (!res.ok) throw new Error('Erreur lors de la suppression')
      await fetchItems()
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <div className="app">
      <header>
        <h1> Teolia - Gestionnaire d'items</h1>
        <p className="subtitle">Front React + API Node.js + Cosmos DB</p>
      </header>

      <main>
        <form onSubmit={addItem} className="add-form">
          <input
            type="text"
            value={newItem}
            onChange={(e) => setNewItem(e.target.value)}
            placeholder="Nouvel item..."
          />
          <button type="submit">Ajouter</button>
        </form>

        {error && <div className="error">⚠️ {error}</div>}
        {loading && <p>Chargement...</p>}

        <ul className="items-list">
          {items.map((item) => (
            <li key={item.id} className="item">
              <span>{item.label}</span>
              <button onClick={() => deleteItem(item.id)}>🗑️</button>
            </li>
          ))}
        </ul>

        {items.length === 0 && !loading && (
          <p className="empty">Aucun item. Ajoute-en un !</p>
        )}
      </main>

      <footer>
        <p>Environnement : {import.meta.env.VITE_ENV}</p>
      </footer>
    </div>
  )
}

export default App