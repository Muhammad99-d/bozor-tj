const express = require('express');
const cors = require('cors');
const crypto = require('crypto');
const { loadDb, saveDb } = require('./store');

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json({ limit: '10mb' }));

// Health check
app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'bozor-tj-api' });
});

// --- AUTH ---
app.post('/api/auth/login', (req, res) => {
  const { phone, password } = req.body || {};
  const db = loadDb();
  const normalized = (phone || '').replace(/\s+/g, '');
  const user = db.users.find(
    (u) => u.phone.replace(/\s+/g, '') === normalized && u.password === password
  );
  if (!user) {
    return res.status(401).json({ error: 'Invalid phone number or password' });
  }
  const { password: _, ...safeUser } = user;
  res.json({ user: safeUser, token: `tok_${user.id}` });
});

app.post('/api/auth/register', (req, res) => {
  const { name, phone, password, city } = req.body || {};
  if (!name || !phone || !password) {
    return res.status(400).json({ error: 'Name, phone, and password are required' });
  }
  const db = loadDb();
  const normalized = phone.replace(/\s+/g, '');
  if (db.users.some((u) => u.phone.replace(/\s+/g, '') === normalized)) {
    return res.status(409).json({ error: 'Phone number already registered' });
  }
  const newUser = {
    id: `u-${crypto.randomBytes(4).toString('hex')}`,
    name: name.trim(),
    phone: phone.trim(),
    password,
    city: city || 'Dushanbe',
    role: 'user',
    createdAt: new Date().toISOString()
  };
  db.users.push(newUser);
  saveDb(db);
  const { password: _, ...safeUser } = newUser;
  res.status(201).json({ user: safeUser, token: `tok_${newUser.id}` });
});

// --- LISTINGS ---
app.get('/api/listings', (req, res) => {
  const {
    q,
    category,
    city,
    minPrice,
    maxPrice,
    condition,
    sellerId,
    includeAllStatuses
  } = req.query;

  const db = loadDb();
  let items = db.listings.slice();

  if (includeAllStatuses !== 'true') {
    items = items.filter((l) => l.status === 'approved');
  }
  if (category && category !== 'all') {
    items = items.filter((l) => l.category === category);
  }
  if (city && city !== 'all') {
    items = items.filter((l) => l.city === city);
  }
  if (condition && condition !== 'all') {
    items = items.filter((l) => l.condition === condition);
  }
  if (sellerId) {
    items = items.filter((l) => l.sellerId === sellerId);
  }
  if (minPrice) {
    items = items.filter((l) => l.price >= Number(minPrice));
  }
  if (maxPrice) {
    items = items.filter((l) => l.price <= Number(maxPrice));
  }
  if (q) {
    const query = String(q).toLowerCase();
    items = items.filter(
      (l) =>
        l.title.toLowerCase().includes(query) ||
        l.description.toLowerCase().includes(query) ||
        l.city.toLowerCase().includes(query)
    );
  }

  // Sort: VIP first, then TOP, then newest
  const rank = { vip: 0, top: 1, none: 2 };
  items.sort((a, b) => {
    const rDiff = (rank[a.promotion] ?? 2) - (rank[b.promotion] ?? 2);
    if (rDiff !== 0) return rDiff;
    return new Date(b.createdAt) - new Date(a.createdAt);
  });

  res.json({ listings: items });
});

app.get('/api/listings/:id', (req, res) => {
  const db = loadDb();
  const listing = db.listings.find((l) => l.id === req.params.id);
  if (!listing) return res.status(404).json({ error: 'Listing not found' });
  listing.views = (listing.views || 0) + 1;
  saveDb(db);
  res.json({ listing });
});

app.post('/api/listings', (req, res) => {
  const {
    title,
    description,
    price,
    category,
    city,
    condition,
    images,
    sellerId,
    sellerName,
    sellerPhone,
    promotion
  } = req.body || {};

  if (!title || !price || !category || !city) {
    return res.status(400).json({ error: 'Title, price, category, and city are required' });
  }

  const db = loadDb();
  const newListing = {
    id: `l-${crypto.randomBytes(4).toString('hex')}`,
    title: title.trim(),
    description: (description || '').trim(),
    price: Number(price),
    currency: 'TJS',
    category,
    city,
    condition: condition || 'used',
    images:
      Array.isArray(images) && images.length > 0
        ? images
        : [
            'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=800&q=80'
          ],
    sellerId: sellerId || 'u-1',
    sellerName: sellerName || 'Bozor User',
    sellerPhone: sellerPhone || '+992 93 555 1234',
    promotion: promotion || 'none',
    status: 'approved',
    views: 1,
    createdAt: new Date().toISOString()
  };

  db.listings.unshift(newListing);
  saveDb(db);
  res.status(201).json({ listing: newListing });
});

app.patch('/api/listings/:id', (req, res) => {
  const db = loadDb();
  const idx = db.listings.findIndex((l) => l.id === req.params.id);
  if (idx === -1) return res.status(404).json({ error: 'Listing not found' });

  const allowed = ['title', 'description', 'price', 'category', 'city', 'condition', 'promotion', 'status'];
  for (const key of allowed) {
    if (req.body[key] !== undefined) {
      db.listings[idx][key] = req.body[key];
    }
  }
  saveDb(db);
  res.json({ listing: db.listings[idx] });
});

app.delete('/api/listings/:id', (req, res) => {
  const db = loadDb();
  const before = db.listings.length;
  db.listings = db.listings.filter((l) => l.id !== req.params.id);
  if (db.listings.length === before) {
    return res.status(404).json({ error: 'Listing not found' });
  }
  saveDb(db);
  res.json({ deleted: true });
});

// --- FAVORITES ---
app.get('/api/favorites/:userId', (req, res) => {
  const db = loadDb();
  res.json({ favorites: db.favorites[req.params.userId] || [] });
});

app.post('/api/favorites/:userId/toggle', (req, res) => {
  const { listingId } = req.body || {};
  if (!listingId) return res.status(400).json({ error: 'listingId is required' });
  const db = loadDb();
  const list = db.favorites[req.params.userId] || [];
  const exists = list.includes(listingId);
  db.favorites[req.params.userId] = exists
    ? list.filter((id) => id !== listingId)
    : [...list, listingId];
  saveDb(db);
  res.json({ favorites: db.favorites[req.params.userId] });
});

// --- CHAT MESSAGES ---
app.get('/api/messages/:userId', (req, res) => {
  const db = loadDb();
  const uid = req.params.userId;
  const msgs = db.messages.filter((m) => m.senderId === uid || m.receiverId === uid);
  res.json({ messages: msgs });
});

app.post('/api/messages', (req, res) => {
  const { listingId, listingTitle, senderId, senderName, receiverId, receiverName, text } =
    req.body || {};
  if (!senderId || !receiverId || !text) {
    return res.status(400).json({ error: 'senderId, receiverId, and text are required' });
  }
  const db = loadDb();
  const msg = {
    id: `m-${crypto.randomBytes(4).toString('hex')}`,
    listingId: listingId || '',
    listingTitle: listingTitle || '',
    senderId,
    senderName: senderName || 'User',
    receiverId,
    receiverName: receiverName || 'Seller',
    text: text.trim(),
    createdAt: new Date().toISOString()
  };
  db.messages.push(msg);
  saveDb(db);
  res.status(201).json({ message: msg });
});

// --- ADMIN STATS ---
app.get('/api/admin/stats', (_req, res) => {
  const db = loadDb();
  res.json({
    totalListings: db.listings.length,
    approvedListings: db.listings.filter((l) => l.status === 'approved').length,
    pendingListings: db.listings.filter((l) => l.status === 'pending').length,
    vipListings: db.listings.filter((l) => l.promotion === 'vip').length,
    topListings: db.listings.filter((l) => l.promotion === 'top').length,
    totalUsers: db.users.length,
    totalMessages: db.messages.length
  });
});

app.listen(PORT, () => {
  console.log(`Bozor.tj API running on http://localhost:${PORT}`);
});
