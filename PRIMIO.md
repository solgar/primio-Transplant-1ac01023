# Transplant

## Overview
A cross-platform music streaming and distribution platform for independent musicians and AI music creators. Mobile (iOS/Android) is streaming-only; web is the marketplace for purchases, licensing, and creator uploads. The brand is modern, inclusive, and future-facing.

## Tech Stack & Key Decisions
- Provider + ChangeNotifier for state — app is medium complexity; providers are app-global here because player/library state persists across all tabs
- go_router with StatefulShellRoute for mobile bottom nav; web redirects to `/web` route via kIsWeb check in router redirect
- Mock repository layer simulates a synced catalog; replacing with real API requires only repository changes
- cached_network_image for all artwork with consistent placeholder/error handling
- google_fonts (Inter) for clean, modern typography fitting the brand

## Architecture
- Data flows: UI → Providers → Services → Repositories → Models
- Repositories are pure data access (mock in-memory); services contain search/filter/business logic
- PlayerProvider simulates playback with a Timer; ready to swap for real audio backend
- LibraryRepository holds favorites and playlists in-memory; ready for persistence layer
- Web and mobile share the same providers/services — router redirect separates the experiences
- All purchasing/licensing UI exists only on the web route; mobile has zero purchase flows by design

## Conventions
- One model per file in `models/`; pure data classes with copyWith and no Flutter imports
- Shared widgets in `widgets/common/` — all take data via constructor, none read providers
- Screen-specific sub-widgets use underscore-prefixed private classes within screen files only when trivially small
- Web-specific screens live in `screens/web/`
- Credits notice and store text appear on every track/album/EP detail via `CreditsNotice` widget

## Key Patterns & Gotchas
- Mobile routes redirect to `/web` on kIsWeb — if testing mobile UI in browser, bypass by navigating directly to `/`
- PlayerProvider Timer ticks every second to simulate playback progress; dispose cancels it
- Album art URLs use picsum.photos with seed-based paths for deterministic placeholder images
- AI creator badge (auto_awesome icon + secondary color) appears on artist cards, track tiles, and detail pages

## Design System
- Dark futuristic aesthetic: near-black surfaces (#0D0D0F) with purple-to-cyan gradient accents
- Inter font throughout for clean readability; bold weights for hierarchy
- All colors in ThemeData + AppColorsExtension; gradient1 (purple) and gradient2 (cyan) are the brand signature
- 8px spacing grid with 12/16/24/32px standard increments; 12px radius for cards, 20px for pills/chips
