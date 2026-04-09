const express = require('express');
const router = express.Router();

const admin = require('firebase-admin');
const db = admin.firestore();
// Note: Ensure admin is initialized in your main server.js: admin.initializeApp();

/**
 * POST /api/voice/register
 * Enrolls a user's base voice embedding
 */
router.post('/register', async (req, res) => {
    try {
        const { userId, voiceEmbedding } = req.body;

        if (!userId || !voiceEmbedding) {
            return res.status(400).json({ error: 'Missing userId or embedding data' });
        }

        // Save to Firebase Firestore
        await db.collection('users').doc(userId).set({ voiceProfile: voiceEmbedding }, { merge: true });

        res.status(200).json({ message: 'Voice profile enrolled successfully.' });
    } catch (error) {
        console.error('Voice Registration Error:', error);
        res.status(500).json({ error: 'Server error during enrollment.' });
    }
});

/**
 * POST /api/voice/verify
 * Compares an incoming embedding with the stored embedding
 */
router.post('/verify', async (req, res) => {
    try {
        const { userId, incomingEmbedding } = req.body;

        // Fetch stored embedding from Firestore
        const userDoc = await db.collection('users').doc(userId).get();
        if (!userDoc.exists || !userDoc.data().voiceProfile) {
            return res.status(404).json({ error: 'Voice profile not found.' });
        }
        
        const storedEmbedding = userDoc.data().voiceProfile;
        
        // Execute Cosine Similarity against the actual stored vector
        const similarity = calculateCosineSimilarity(incomingEmbedding, storedEmbedding);
        const isMatch = similarity > 0.75;

        res.status(200).json({ 
            match: isMatch, 
            confidence: similarity 
        });
    } catch (error) {
        console.error('Voice Verification Error:', error);
        res.status(500).json({ error: 'Server error during verification.' });
    }
});

// Helper for Cosine Similarity
function calculateCosineSimilarity(vecA, vecB) {
    let dotProduct = 0.0;
    let normA = 0.0;
    let normB = 0.0;
    for (let i = 0; i < vecA.length; i++) {
        dotProduct += vecA[i] * vecB[i];
        normA += vecA[i] ** 2;
        normB += vecB[i] ** 2;
    }
    if (normA === 0 || normB === 0) return 0;
    return dotProduct / (Math.sqrt(normA) * Math.sqrt(normB));
}

module.exports = router;
