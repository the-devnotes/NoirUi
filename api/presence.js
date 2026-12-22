// Vercel Serverless Function: /api/presence
// shortcut: in-memory Map resets on cold start; upgrade to Upstash Redis / Vercel KV for cross-instance persistence.
const TTL_MS = 45000;
const rooms = globalThis.__noirPresence || (globalThis.__noirPresence = new Map());

export default function handler(req, res) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");

  if (req.method === "OPTIONS") {
    return res.status(204).end();
  }
  if (req.method !== "POST") {
    return res.status(405).json({ error: "Method not allowed" });
  }

  let body = req.body;
  if (typeof body === "string") {
    try {
      body = JSON.parse(body);
    } catch {
      return res.status(400).json({ error: "Invalid JSON" });
    }
  }

  const { jobId, placeId, userId } = body || {};
  if (!jobId || !placeId || !userId) {
    return res.status(400).json({ error: "Missing jobId, placeId, or userId" });
  }

  const key = `${placeId}:${jobId}`;
  const now = Date.now();
  let members = rooms.get(key);
  if (!members) {
    members = new Map();
    rooms.set(key, members);
  }

  members.set(String(userId), now);

  let detected = false;
  for (const [id, ts] of members.entries()) {
    if (now - ts > TTL_MS) {
      members.delete(id);
    } else if (id !== String(userId)) {
      detected = true;
    }
  }

  if (members.size === 0) {
    rooms.delete(key);
  }

  return res.status(200).json({ detected });
}
