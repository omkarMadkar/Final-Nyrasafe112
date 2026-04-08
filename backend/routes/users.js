const express = require('express');
const router = express.Router();

const users = [
  {
    uid: 'usr_default',
    name: 'Test User',
    email: 'test@example.com',
    password: 'password123',
    phone: '1234567890',
    createdAt: new Date().toISOString(),
    trustedContacts: [],
    settings: { distressCode: 'help me now', darkMode: false }
  }
];

// POST /api/users/login — Login with password or google
router.post('/login', (req, res) => {
  const { email, password, googleSignIn, name } = req.body;
  
  if (googleSignIn) {
    let user = users.find(u => u.email === email);
    if (!user) {
      // Auto-register google users
      user = {
        uid: `goog_${Date.now()}`,
        name: name || email.split('@')[0],
        email,
        createdAt: new Date().toISOString(),
        trustedContacts: [],
        settings: { distressCode: 'help me now', darkMode: false }
      };
      users.push(user);
    }
    return res.json({ success: true, user, token: `fake-jwt-${user.uid}` });
  }

  const user = users.find(u => u.email === email);
  if (!user) {
    return res.status(404).json({ error: 'Account not found. Please create an account first.' });
  }

  if (user.password !== password) {
    return res.status(401).json({ error: 'Invalid credentials.' });
  }
  
  res.json({ success: true, user, token: `fake-jwt-${user.uid}` });
});

// POST /api/users — Register user
router.post('/', (req, res) => {
  const { uid, name, phone, email, password } = req.body;
  
  // Check if user already exists
  if (users.find(u => u.email === email)) {
    return res.status(400).json({ error: 'Email already registered' });
  }
  
  const user = {
    uid: uid || `usr_${Date.now()}`,
    name,
    phone: phone || '',
    email,
    password, // Stored in memory for demo! In production, hash this!
    createdAt: new Date().toISOString(),
    trustedContacts: [],
    settings: { distressCode: 'help me now', darkMode: false },
  };
  users.push(user);
  res.status(201).json({ success: true, user, token: `fake-jwt-${user.uid}` });
});

// GET /api/users/:uid
router.get('/:uid', (req, res) => {
  const user = users.find(u => u.uid === req.params.uid);
  if (!user) return res.status(404).json({ error: 'User not found' });
  res.json(user);
});

// POST /api/users/:uid/contacts — Add trusted contact
router.post('/:uid/contacts', (req, res) => {
  const user = users.find(u => u.uid === req.params.uid);
  if (!user) return res.status(404).json({ error: 'User not found' });

  const { name, phone, relationship } = req.body;
  const otp = Math.floor(100000 + Math.random() * 900000).toString();
  
  const contact = {
    id: `tc_${Date.now()}`,
    name,
    phone,
    relationship: relationship || 'Friend',
    verified: false,
    otp,
  };

  user.trustedContacts.push(contact);
  res.status(201).json({ success: true, contact, message: `OTP ${otp} sent to ${phone}` });
});

// PUT /api/users/:uid/contacts/:contactId/verify — Verify contact with OTP
router.put('/:uid/contacts/:contactId/verify', (req, res) => {
  const user = users.find(u => u.uid === req.params.uid);
  if (!user) return res.status(404).json({ error: 'User not found' });

  const contact = user.trustedContacts.find(c => c.id === req.params.contactId);
  if (!contact) return res.status(404).json({ error: 'Contact not found' });

  if (req.body.otp === contact.otp) {
    contact.verified = true;
    contact.otp = null;
    res.json({ success: true, message: 'Contact verified successfully' });
  } else {
    res.status(400).json({ error: 'Invalid OTP' });
  }
});

module.exports = router;
