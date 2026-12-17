# Apple StandBy Music

A mobile-first web app that emulates Apple's iOS StandBy music screen for YouTube and YouTube Music. It does not need the phone to be charging or docked.

The app has two main views:
- **Library view** (portrait): browse and play YouTube Music playlists.
- **StandBy view** (landscape, manual button, or cinema mode): a full-screen player designed for a bedside or docked display.

## Features

### StandBy View
- **Apple StandBy Experience**: Full-screen landscape UI with large rounded artwork, Apple typography, and a progress scrubber.
- **Cinema Mode**: Plays the music video full-screen with an ambient background behind the letterboxed video. Toggle it from the player controls or by tapping the screen.
- **Dynamic Fluid Ambient Mesh**: A canvas reads the dominant colors from the album art and paints an animated gradient background.
- **Live Synced Lyrics**: Powered by LRCLIB, with line-by-line glowing highlights, auto-centering, and tap-to-seek.
- **Bedside Night Mode**: Deep crimson-red monochrome display for dark rooms.
- **Screen Wake Lock**: Prevents display sleep during active playback.
- **No API Keys**: Plays songs and playlists directly through the YouTube IFrame API.

### YouTube Music Library
- **Home, Explore, Library, and Search tabs**: Browse preloaded playlists, filter by category, and search for songs and artists.
- **Preloaded Library**: Starts with 12 real YouTube Music playlists (259 tracks) from the creator `@HoledkRTF`.
- **Mini-player and Queue**: Shows the current track with play/pause at the bottom. Tracks can be added to, or removed from, the queue.
- **Playback Controls**: Shuffle, repeat, next/previous, and seek.

### Library Sync
Open the sync panel from the Library header. It supports five ways to fill the library:
- **Channel Sync**: Enter a YouTube handle (e.g. `@billieeilish`) or channel URL to list the public playlists of that channel. Pick the playlists to import.
- **Batch Import**: Paste many YouTube Music playlist links at once. The app imports each playlist in turn.
- **Curated Essentials**: Add a set of hand-picked YouTube Music playlists with one tap.
- **Single Playlist**: Paste one playlist link to replace the Home quick picks.
- **Backup and Restore**: Export your own playlists as a JSON file, or import a JSON file to restore them.

Your library and quick picks are saved in the browser with `localStorage`. No server database is used.

### Playlist Management
- **Create Playlists**: Give a title, description, and a cover image. Playlists are saved in your browser.
- **Import from YouTube**: Paste a YouTube Music playlist or song link to create a playlist from it.
- **Playlist Details**: View the song list, play all, shuffle, add a song to the queue, or pin the playlist to Home Quick Picks. Songs load on demand when a playlist opens.
- **Remove Playlists**: Delete playlists from your library.

### iOS Wrapper
The `ios-wrapper/` folder contains a small SwiftUI app that shows the web app in a `WKWebView`.
- Loads `https://standby-music.vercel.app`. Change `appURL` in `Sources/StandByWebView.swift` to use another URL (e.g. a local LAN address for development).
- Allows inline playback and starts playback without a user tap.
- Sends wake-lock and playback state from the web page to native code through the `standbyNative` message bridge.
- Keeps audio playing in the background with the `audio` background mode.
- Keeps the Dynamic Island and lock screen free of media controls while the app is in the foreground. Shows the track info when the app goes to the background.
- Targets iOS 16 (`Package.swift`). `Info.plist` sets the bundle ID `com.standbymusic.app` through `xtool.yml` and allows arbitrary network loads.
- Supports portrait, landscape left, and landscape right orientations.

## Running Locally
```bash
npm install
npm run dev
```
Open `http://localhost:3000`.

To build for production:
```bash
npm run build
npm start
```

## API Routes
- `/api/search`: searches YouTube Music for songs.
- `/api/playlist`: reads a playlist by URL or ID.
- `/api/channel-playlists`: lists the public playlists of a channel.
- `/api/version`: returns the current app version and code name. The app polls it to show updates.

## PWA Updates
The app checks `/api/version` every 30 seconds. When a new version is found, the page reloads once to get the update.
