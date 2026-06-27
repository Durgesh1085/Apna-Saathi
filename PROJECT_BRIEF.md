# AI Food Companion - Project Brief

## Product Direction

AI Food Companion is a smart Indian food guidance Android mobile app for students, hostel students, PG residents, bachelors, and gym-going users. It helps users decide what to eat next based on budget, protein target, lifestyle, taste preferences, mess availability, and meal logs.

The app should feel like a daily food companion for young Indian users who often need quick, realistic, affordable meal decisions. It should not feel like a strict diet app. It should help users make better choices from the food options they actually have: mess food, PG meals, canteen snacks, street food, home-style tiffin, grocery basics, and gym-friendly add-ons.

## Phase Ownership

This is frontend-only Member 2 work.

Backend and AI systems are not ready. All app data must come from mock services, static mock models, or local placeholder data. Do not add API calls, authentication backends, real AI integrations, image recognition, speech recognition, push notification services, or remote databases in this phase.

## Target Users

- College students
- Hostel students
- PG residents
- Bachelors living away from home
- Gym-going users tracking protein or healthier choices
- Budget-conscious users who still want tasty Indian meals

## Core User Problem

Users often ask:

- What should I eat next?
- Is mess food good enough today?
- How can I hit my protein target on a low budget?
- What can I eat that matches my taste and lifestyle?
- Am I eating too much junk this week?
- What did I eat recently?

AI Food Companion should make these decisions simpler, friendlier, and more contextual.

## Main App Flow

Welcome -> Onboarding -> Food Preference Swipe Game -> Home Feed -> Food Logger -> Mess Menu -> Insights -> Profile/Settings

## Phase 0 Scope

Only build setup and structure in this phase:

1. Clean Flutter folder structure.
2. Theme system with light and dark themes.
3. App shell.
4. Bottom navigation placeholder.
5. Reusable common widgets:
   - AnimatedBackground
   - AppCard
   - PrimaryButton
   - ComingSoonModal
   - ThemeToggle
6. Placeholder screens:
   - Welcome
   - Onboarding
   - Swipe
   - Home
   - Logger
   - Mess
   - Insights
   - Profile
7. Working navigation.
8. Working dark/light theme.
9. Mock placeholder data only.

Do not build full production screens yet.

## Future-Ready Actions

The frontend should include visible placeholder buttons or entry points for future features:

- Upload Food Photo
- Voice Log
- Ask AI
- Notifications
- Mess Photo Upload
- Fitness Mode
- Weekly Review

These actions must open coming-soon UI only. They must not call real services.

## Tech Direction

- Flutter
- Dart
- Material 3
- Provider for local app state
- SharedPreferences/local persistence
- Smooth animations
- Dark and light theme
- Android-first mobile UI
- Mock services only

## Design Style

The app should feel premium, modern, smooth, student-friendly, and Indian-context aware.

Design traits:

- Hinglish microcopy
- Rounded cards
- Gradient cards
- Floating background shapes
- Bottom navigation
- Big touch-friendly buttons
- Smooth slide/fade animations
- SafeArea on screens
- No overflow errors
- Mobile-first layouts

## Color System

### Light Theme

- Background: `#F5F7FB`
- Card: `#FFFFFF`
- Primary Blue: `#2563EB`
- Text: `#111827`
- Muted: `#6B7280`
- Yellow: `#F59E0B`
- Green: `#10B981`
- Red: `#EF4444`

### Dark Theme

- Background: `#070B14`
- Card: `#111827`
- Elevated Card: `#1F2937`
- Primary Blue: `#3B82F6`
- Yellow: `#FBBF24`
- Text: `#F9FAFB`
- Muted: `#9CA3AF`
- Border: `#374151`

## Important Constraints

- Keep the app runnable.
- Avoid overflow errors.
- Use SafeArea.
- Do not add backend code.
- Do not add real AI.
- Do not build full detailed screens yet.
- Use mock placeholder data only.
