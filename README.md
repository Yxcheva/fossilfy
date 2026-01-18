# Fossilfy (Flutter)

Fossilfy is a **university proof-of-concept** mobile app developed as an industry project in collaboration with **Naturalis Biodiversity Centre**. The goal is to support fossil hunters on the beach with **AI-assisted identification**, plus community features for sharing and discussing finds.

## What this app does

- Help users **scan/identify** fossils (camera-based flow)
- Let users **browse** fossil posts and open a **detail page** with analysis/info
- Support a **community layer** (comments, profiles)
- Provide a **map** experience with fossil hotspots and a fog-of-war style exploration overlay

## Features

- **Auth flow**: splash → login → signup
- **Collections feed**: browse fossil find posts
- **Fossil detail**: images, metadata, AI analysis, and expert info (when available)
- **Comments per fossil post**:
  - Stored in Firestore subcollection: `fossils/{fossilId}/comments`
  - Authenticated users can create comments
  - Users can delete their own comments
  - Expert badge support (based on `users.isExpert`)
- **Profile & edit profile**:
  - Update name/title and experience level (shown as stars)
  - Upload/change profile picture (camera/gallery)
- **Scan**: dedicated scan flow that opens the camera and guides users into identification
- **Fossil Map**: Google Maps-based hotspot map with fog-of-war exploration overlay

## Tech stack

- **Flutter** (Dart)
- **Firebase** (project-dependent): Authentication, Cloud Firestore, Storage
- **Google Maps**: `google_maps_flutter`

## Getting started

### Prerequisites
- Flutter SDK installed (`flutter --version`)
- Xcode (iOS) and/or Android Studio (Android)
- A Firebase project (for backend-enabled features)
- A Google Maps API key (for the map screen)

### Install dependencies
````bash
flutter pub get