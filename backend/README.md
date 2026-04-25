# HabitTracker Cloud Sync Backend

## Deploy to Render.com (Recommended - Free Tier)

### Option A: Blueprint (render.yaml) - Easiest

1. **Create a Render account**: https://render.com
2. Push this repo to GitHub (including `backend/render.yaml`)
3. In Render dashboard → **Blueprints** → **New Blueprint Instance**
4. Connect your GitHub repo
5. Render automatically reads `render.yaml` and deploys the service
6. The disk is automatically mounted at `/data` for SQLite persistence

### Option B: Manual Web Service

1. **Create a Render account**: https://render.com
2. **New Web Service** → Connect GitHub repo or use "Deploy from Git"
3. **Root directory**: `backend`
4. **Build command**: `npm install`
5. **Start command**: `node server.js`
6. **Free tier** is sufficient for personal use

### Environment Variables
- `PORT` → auto-set by Render (default: 3000)
- `DATA_DIR` → `/data` (must match render.yaml disk mount path)

### Render.com Disk (for data persistence)
If using Option B (manual), add a disk:
1. Go to **Disks** in your Web Service settings
2. **Mount path**: `/data`
3. **Size**: 1 GB (free tier max)
4. This ensures SQLite data persists across deploys

## Deploy to Railway (Alternative)

1. **Railway account**: https://railway.app
2. New project → Deploy from GitHub repo
3. Root directory: `backend`
4. Railway provides HTTPS automatically

## Local Testing

```bash
cd backend
npm install
npm start
```

Server runs on `http://localhost:3000`

### Test with iPhone on same WiFi

1. Find your Mac's local IP: `ipconfig getifaddr en0` (or `ifconfig | grep inet`)
2. iPhone uses `http://YOUR_MAC_IP:3000` as the sync URL
3. Both devices must be on the **same WiFi network**

### Expose localhost with ngrok (for remote testing)

1. Install ngrok: `brew install ngrok` (or download from ngrok.com)
2. Start backend: `npm start`
3. In another terminal: `ngrok http 3000`
4. Copy the HTTPS URL (e.g., `https://abc123.ngrok-free.app`)
5. Use this URL in both iOS app and Web app Profile → Server URL
6. **Note**: ngrok URLs change every session unless you have a paid plan

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Health check |
| GET | `/sync/:userId` | Pull all data for user |
| POST | `/sync/:userId` | Push (merge) data from client |
| GET | `/sync/:userId/status` | Get sync status & counts |

## Client Configuration

### iOS App
- Default URL: `http://localhost:8766` (simulator) or deployed URL
- User ID is auto-generated and stored in UserDefaults
- Change URL in Profile → Server URL setting

### Web App
- Default URL: `http://localhost:8766`
- User ID stored in localStorage (`sync_user_id`)
- Change URL in Profile → Server URL input field

## Non-Destructive Merge Logic

The server implements intelligent merge:
- **Empty data is never overwritten** → existing data is preserved
- **Both have data** → server-side data takes precedence (last-write-wins)
- **Profile XP** → uses `max(existing, incoming)`
- **Profile fields** → non-empty values are preferred

## Same User ID = Same Data

Both iOS and Web must use the **same `userId`** to see each other's data:
- Copy the User ID from one device to the other
- Or share the same `sync_user_id` across devices
