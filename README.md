# Instagram Home Feed Clone — Flutter

A pixel-perfect clone of the Instagram Home Feed built with Flutter,
replicating the core UI, interactions, and architecture of the real app.

---
## 📱 Screenshots

| Shimmer Loading | Dark Mode Feed |
|---|---|
| ![Shimmer](shimmer.jpeg) | ![Dark Feed](dark_feed.jpeg) |

| Light Mode Feed | Like & Save Active |
|---|---|
| ![Light Feed](light_feed.jpeg) | ![Interactions](interactions.jpeg) |

## ✨ Features

- **Frosted Glass AppBar** — Blur backdrop with gradient Instagram wordmark
- **Stories Tray** — Horizontal scroll with gradient rings, glow effect, and "Your Story" badge
- **Post Feed** — Card-based layout with avatar, location, image, actions, and caption
- **Carousel Posts** — Multi-image posts with animated pill dot indicator and page counter badge
- **Pinch-to-Zoom** — Scale image over entire UI with dark overlay; animates back on release
- **Like Toggle** — Animated bounce heart with red fill and live count update
- **Save Toggle** — Bookmark with gradient border glow when saved
- **Snackbar Feedback** — Custom glass-style snackbar for unimplemented actions (Comment, Share)
- **Shimmer Loading** — Full skeleton shimmer matching real post structure on initial load
- **Infinite Scroll** — Lazy pagination: loads next 10 posts when 2 posts from bottom
- **Pull-to-Refresh** — RefreshIndicator resets and reloads the full feed
- **Error State** — Wifi-off screen with Retry button on network failure
- **Empty State** — Gradient icon + Refresh button if feed returns no posts
- **Dark / Light Theme** — Toggle via sun/moon button in AppBar; full dual palette

---

## 🏗️ State Management — Provider (ChangeNotifier)

This project uses **Provider** with `ChangeNotifier` as the state management solution.

### Why Provider?

| Reason | Detail |
|---|---|
| **Simplicity** | No boilerplate — `ChangeNotifier` + `context.watch` is readable by any Flutter developer |
| **Separation of concerns** | Business logic lives entirely in `FeedController` and `ThemeController`, never in widgets |
| **Reactivity** | `notifyListeners()` triggers only the widgets that called `context.watch`, avoiding unnecessary rebuilds |
| **Scalability** | Easy to add new controllers (e.g., `AuthController`, `NotificationController`) via `MultiProvider` |

### Data Flow

PostRepository → FeedController → HomeScreen / PostCard
(fetch Future) (ChangeNotifier) (context.watch)


- **Widgets never call the repository directly** — only the controller does
- **`context.read`** is used in action callbacks (like, save) to avoid rebuild on every tap
- **`context.watch`** is used only at the screen level where UI needs to react to state changes

---

## 📁 Project Structure

lib/
├── main.dart # App entry, MultiProvider setup
├── models/
│ └── post.dart # Pure Dart data class, no Flutter imports
├── services/
│ └── post_repository.dart # Mock data layer with 1.5s latency simulation
├── state/
│ ├── feed_controller.dart # Feed pagination, like/save toggles, error state
│ └── theme_controller.dart # Dark/light theme toggle
├── theme/
│ └── app_theme.dart # Brand colors, gradients, dual palette helpers
├── screens/
│ └── home_screen.dart # Main layout, scroll controller, shimmer, error/empty states
└── widgets/
├── post_card.dart # PostCard, PostHeader, PostMedia, ZoomableImage, actions, footer
└── stories_tray.dart # Horizontal stories with gradient rings



---

## 🚀 How to Run

### Prerequisites

- Flutter SDK `>=3.0.0` installed — [Install Flutter](https://docs.flutter.dev/get-started/install)
- An Android or iOS device / emulator connected
- Internet connection (images loaded from Pexels public URLs)

### Steps

```

# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/instagram_feed_clone.git

# 2. Navigate into the project
cd instagram_feed_clone

# 3. Install dependencies
flutter pub get

# 4. Run the app in debug mode
flutter run

# 5. (Optional) Run in release mode for best performance
flutter run --release



Hot Reload / Restart

r      # Hot reload — apply code changes instantly
R      # Hot restart — full restart from scratch (use this to see shimmer)
q      # Quit


📦 Dependencies

| Package                   | Version | Purpose                                   |
| ------------------------- | ------- | ----------------------------------------- |
| provider                  | ^6.1.2  | State management                          |
| cached_network_image      | ^3.3.1  | Image loading with memory + disk cache    |
| shimmer                   | ^3.0.0  | Skeleton loading animation                |
| pinch_zoom_release_unzoom | ^0.0.12 | Pinch-to-zoom with overlay and auto-reset |


🧪 Testing the Features

| Feature          | How to trigger                                      |
| ---------------- | --------------------------------------------------- |
| Shimmer          | Press R in terminal for hot restart                 |
| Infinite scroll  | Scroll to bottom — 10 more posts load automatically |
| Pull-to-refresh  | Pull down from top of feed                          |
| Pinch-to-zoom    | Place two fingers on image and spread apart         |
| Like toggle      | Tap the ❤️ icon on any post                         | 
| Save toggle      | Tap the 🔖 icon on any post                         |
| Snackbar         | Tap 💬 comment or ➤ share icon                     |
| Dark/Light theme | Tap ☀️/🌙 icon in top-right AppBar                 |
| Error state      | Disable internet and press R to restart             |


👨‍💻 Author

Vansh Rajput
Mobile Application Developer
