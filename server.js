const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Load the native Metis addon
let metis;
try {
  metis = require('./bindings/node/metis_map_editor.node');
} catch (err) {
  console.error('Failed to load Metis native addon:', err.message);
  process.exit(1);
}

app.use(cors());
app.use(express.json({ limit: '10mb' }));

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', version: '1.0.0' });
});

/**
 * POST /api/v1/mission
 * Body: MissionPlannerInput JSON object
 * Response: MissionPlannerOutput JSON object
 */
app.post('/api/v1/mission', (req, res) => {
  try {
    const input = req.body;

    if (!input || typeof input !== 'object') {
      return res.status(400).json({ error: 'Request body must be a valid JSON object' });
    }

    const inputStr = JSON.stringify(input);
    const outputStr = metis.generateMission(inputStr);

    // The addon may return a string or an object
    const output = typeof outputStr === 'string' ? JSON.parse(outputStr) : outputStr;

    res.json(output);
  } catch (err) {
    console.error('Mission planning error:', err.message);
    res.status(500).json({ error: err.message });
  }
});

app.listen(PORT, () => {
  console.log(`Metis API server running on port ${PORT}`);
});
