const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { createClient } = require('@supabase/supabase-js');

// ═══════════════════════════════════
// CONFIG
// ═══════════════════════════════════
const JWT_SECRET = process.env.JWT_SECRET || 'lkpd_sprint1_secret_key_2026';
const SUPABASE_URL = process.env.SUPABASE_URL || '';
const SUPABASE_KEY = process.env.SUPABASE_KEY || '';

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);
const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// ═══════════════════════════════════
// JWT Middleware
// ═══════════════════════════════════
function authenticateToken(req, res, next) {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).json({ success: false, message: 'Access denied. No token provided.' });
    }

    try {
        const decoded = jwt.verify(token, JWT_SECRET);
        req.user = decoded;
        next();
    } catch (err) {
        return res.status(403).json({ success: false, message: 'Invalid or expired token.' });
    }
}

// ═══════════════════════════════════
// ROUTES
// ═══════════════════════════════════

// Health check
app.get('/', (req, res) => {
    res.json({ success: true, message: 'LKPD Backend API is running 🚀', version: '2.0.0' });
});

app.get('/api', (req, res) => {
    res.json({ success: true, message: 'LKPD Backend API is running 🚀', version: '2.0.0' });
});

// POST /api/register
app.post('/api/register', async (req, res) => {
    try {
        const { username, password } = req.body;

        if (!username || !password) {
            return res.status(400).json({ success: false, message: 'Username dan password wajib diisi.' });
        }
        if (username.length < 3) {
            return res.status(400).json({ success: false, message: 'Username minimal 3 karakter.' });
        }
        if (password.length < 6) {
            return res.status(400).json({ success: false, message: 'Password minimal 6 karakter.' });
        }

        // Check existing user
        const { data: existingUser } = await supabase
            .from('users')
            .select('id')
            .eq('username', username)
            .single();

        if (existingUser) {
            return res.status(409).json({ success: false, message: 'Username sudah terdaftar.' });
        }

        // Hash password & insert
        const salt = bcrypt.genSaltSync(10);
        const passwordHash = bcrypt.hashSync(password, salt);

        const { data: newUser, error } = await supabase
            .from('users')
            .insert({ username, password_hash: passwordHash, saldo_uang: 10000 })
            .select('id, username, saldo_uang')
            .single();

        if (error) {
            console.error('Supabase insert error:', error);
            return res.status(500).json({ success: false, message: 'Gagal mendaftarkan akun.' });
        }

        const token = jwt.sign({ id: newUser.id, username: newUser.username }, JWT_SECRET, { expiresIn: '7d' });

        res.status(201).json({
            success: true,
            message: 'Registrasi berhasil!',
            data: { id: newUser.id, username: newUser.username, saldo_uang: newUser.saldo_uang, token },
        });
    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// POST /api/login
app.post('/api/login', async (req, res) => {
    try {
        const { username, password } = req.body;

        if (!username || !password) {
            return res.status(400).json({ success: false, message: 'Username dan password wajib diisi.' });
        }

        const { data: user, error } = await supabase
            .from('users')
            .select('*')
            .eq('username', username)
            .single();

        if (error || !user) {
            return res.status(401).json({ success: false, message: 'Username atau password salah.' });
        }

        const isPasswordValid = bcrypt.compareSync(password, user.password_hash);
        if (!isPasswordValid) {
            return res.status(401).json({ success: false, message: 'Username atau password salah.' });
        }

        const token = jwt.sign({ id: user.id, username: user.username }, JWT_SECRET, { expiresIn: '7d' });

        res.json({
            success: true,
            message: 'Login berhasil!',
            data: { id: user.id, username: user.username, saldo_uang: user.saldo_uang, token },
        });
    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// GET /api/profile (Protected) - Sprint 1
app.get('/api/profile', authenticateToken, async (req, res) => {
    try {
        const { data: user, error } = await supabase
            .from('users')
            .select('id, username, saldo_uang, created_at')
            .eq('id', req.user.id)
            .single();

        if (error || !user) {
            return res.status(404).json({ success: false, message: 'User tidak ditemukan.' });
        }

        res.json({ success: true, data: user });
    } catch (error) {
        console.error('Profile error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// ═══════════════════════════════════
// SPRINT 2 ENDPOINTS
// ═══════════════════════════════════

// GET /api/user/profile (Protected) - Sprint 2: Profile + saldo + collection count
app.get('/api/user/profile', authenticateToken, async (req, res) => {
    try {
        const { data: user, error: userError } = await supabase
            .from('users')
            .select('id, username, saldo_uang, created_at')
            .eq('id', req.user.id)
            .single();

        if (userError || !user) {
            return res.status(404).json({ success: false, message: 'User tidak ditemukan.' });
        }

        // Get collection count
        const { count, error: countError } = await supabase
            .from('user_collections')
            .select('*', { count: 'exact', head: true })
            .eq('user_id', req.user.id);

        res.json({
            success: true,
            data: {
                ...user,
                collection_count: count || 0,
            },
        });
    } catch (error) {
        console.error('User profile error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// GET /api/card-prices - Get rarity price list
app.get('/api/card-prices', async (req, res) => {
    try {
        const { data, error } = await supabase
            .from('card_prices')
            .select('rarity, price')
            .order('price', { ascending: true });

        if (error) {
            // If table doesn't exist yet, return default prices
            return res.json({
                success: true,
                data: [
                    { rarity: 'Common', price: 100 },
                    { rarity: 'Uncommon', price: 250 },
                    { rarity: 'Rare', price: 500 },
                    { rarity: 'Rare Holo', price: 1000 },
                    { rarity: 'Rare Holo EX', price: 2000 },
                    { rarity: 'Rare Ultra', price: 3500 },
                    { rarity: 'Rare Secret', price: 5000 },
                ],
            });
        }

        res.json({ success: true, data });
    } catch (error) {
        console.error('Card prices error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// GET /api/collections (Protected) - Get user's card collection
app.get('/api/collections', authenticateToken, async (req, res) => {
    try {
        const { data, error } = await supabase
            .from('user_collections')
            .select('*')
            .eq('user_id', req.user.id)
            .order('acquired_at', { ascending: false });

        if (error) {
            console.error('Fetch collections error:', error);
            return res.json({ success: true, data: [] });
        }

        res.json({ success: true, data: data || [] });
    } catch (error) {
        console.error('Collections error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// POST /api/collections (Protected) - Add card to user collection
app.post('/api/collections', authenticateToken, async (req, res) => {
    try {
        const { card_id_tcgdex, card_name, card_image, card_rarity } = req.body;

        if (!card_id_tcgdex) {
            return res.status(400).json({ success: false, message: 'card_id_tcgdex wajib diisi.' });
        }

        const { data, error } = await supabase
            .from('user_collections')
            .insert({
                user_id: req.user.id,
                card_id_tcgdex,
                card_name: card_name || '',
                card_image: card_image || '',
                card_rarity: card_rarity || 'Common',
            })
            .select()
            .single();

        if (error) {
            if (error.code === '23505') {
                return res.status(409).json({ success: false, message: 'Kartu sudah ada di koleksi.' });
            }
            console.error('Add collection error:', error);
            return res.status(500).json({ success: false, message: 'Gagal menambahkan kartu.' });
        }

        res.status(201).json({ success: true, message: 'Kartu berhasil ditambahkan ke koleksi!', data });
    } catch (error) {
        console.error('Add collection error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// DELETE /api/collections/:cardId (Protected) - Remove card from collection
app.delete('/api/collections/:cardId', authenticateToken, async (req, res) => {
    try {
        const { cardId } = req.params;

        const { error } = await supabase
            .from('user_collections')
            .delete()
            .eq('user_id', req.user.id)
            .eq('card_id_tcgdex', cardId);

        if (error) {
            console.error('Delete collection error:', error);
            return res.status(500).json({ success: false, message: 'Gagal menghapus kartu.' });
        }

        res.json({ success: true, message: 'Kartu dihapus dari koleksi.' });
    } catch (error) {
        console.error('Delete collection error:', error);
        res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server.' });
    }
});

// Export for Vercel
module.exports = app;
