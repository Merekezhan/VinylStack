# VinylStack — Project Proposal

> Collect. Listen. Remember.

**Course:** Mobile Development
**Project:** Lab 2 & Final Project
**Platform:** Flutter / Dart

## 1. Project Overview

VinylStack is a mobile application for music lovers
and vinyl collectors to discover albums, manage
personal collections, and record listening experiences.

## 2. Main Features

- Catalogue — album discovery, search and pagination.
- Collection — personal collection with full CRUD.
- Listening Diary — listening history and statistics.
- Vinyl Roulette — random album recommendation.

## 3. Application Screens

1. Login
2. Discover
3. Album Details
4. My Collection
5. Wishlist
6. Add / Edit Album
7. Listening Diary
8. Statistics
9. Vinyl Roulette
10. Profile & Settings
11. About

All list screens support Loading, Error, Empty
and Data states.

## 4. API & Data Sources

- MusicBrainz API — public music catalogue.
- MockAPI — personal collection CRUD backend.
- Cover Art Archive — optional album artwork.

### Album Model

id, title, artist, releaseGroup, releaseDate,
country, media.

Nested objects: artist, releaseGroup, media.
Nullable fields: releaseDate, country.

### CollectionItem Model

id, releaseId, releaseGroupId, albumTitle,
artist, releaseYear, pressing, status, rating,
boughtAt, review, coverUrl, createdAt.

Nullable fields: rating, boughtAt, review,
coverUrl.

## 5. Storage & Device Features

- Secure Storage — authentication token.
- Shared Preferences — theme and default filter.
- File Storage — offline cache and profile photo.
- Camera — profile photo with permission handling.

## 6. Architecture & Quality

Feature-based architecture, Provider,
ChangeNotifier, HTTP and Fake repositories.

- Offline support
- Adaptive layouts
- Minimum 15 automated tests
- Two signed GitHub Releases
- USE_FAKES=true support

## 7. Team Responsibilities

The project is developed individually by
Zhandarbek Mereke (23B030354).

The student is responsible for all features,
architecture, UI/UX, testing and release.

See TEAM.md for detailed ownership.
Individual submission requires instructor approval.

## 8. Risks & Mitigation

- Missing artwork: local placeholder images.
- Network failures and API limits: caching,
  throttling and deterministic fake repositories.