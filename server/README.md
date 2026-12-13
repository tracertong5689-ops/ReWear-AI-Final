# ReWear AI — Mock Server

This folder contains the mock backend for the ReWear AI application.

The server uses `json-server` to provide REST API endpoints for clothing items and saved outfits.

## 1. Requirements

- Node.js
- npm

## 2. Install Dependencies

From the project root directory:

```bash
cd server
npm install
```

## 3. Start the Mock Server

```bash
npm run mock
```

The server runs at:

```text
http://localhost:3000
```

## 4. API Endpoints

### Clothes

| Method | Endpoint | Description |
|---|---|---|
| GET | `/clothes` | Retrieve all clothing items |
| POST | `/clothes` | Add a new clothing item |
| PATCH | `/clothes/:id` | Update an existing clothing item |

### Outfits

| Method | Endpoint | Description |
|---|---|---|
| GET | `/outfits` | Retrieve saved outfits |
| POST | `/outfits` | Save a new outfit |

## 5. Test the API

Retrieve all clothing items:

```bash
curl http://localhost:3000/clothes
```

Retrieve saved outfits:

```bash
curl http://localhost:3000/outfits
```

## 6. Database Files

- `db.json`: Current mock database.
- `db.seed.json`: Initial seed data.

The database contains 20 clothing items across six categories.

**Note:** Resetting the database may overwrite the current data in `db.json` with the initial seed data.

## 7. Project Integration

The Flutter application communicates with this server through the Repository layer.

- `ClothingRepository`: Loads, creates, and updates clothing items.
- `OutfitRepository`: Loads and saves outfits.

Provider and ChangeNotifier manage shared application state.