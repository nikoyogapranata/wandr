# Wandr — AI Travel Companion iOS App

## Project Overview
Wandr is an AI-powered iOS travel companion app built with SwiftUI.
It covers the full travel lifecycle: Plan (AI itinerary), Explore (AR city storyteller), Remember (auto journal).

## Tech Stack
- iOS 16.4, Xcode 14.3.1
- SwiftUI, MapKit, ARKit, Vision, Core ML, Speech, AVFoundation, AVSpeechSynthesizer, Core Data
- Firebase Auth + Firestore
- Python FastAPI + crewAI backend
- Groq (llama-3.3-70b-versatile for text, llama-3.2-11b-vision-preview for vision)
- Foursquare Places API, Open-Meteo, Wikipedia REST API, Unsplash API, Open Food Facts

## Project Structure
Feature-based folder structure. Each feature is self-contained with its Model, View, and ViewModel.

## Code Rules
- Swift only, SwiftUI only — no UIKit unless absolutely necessary
- MVVM architecture throughout
- All API calls go through a central NetworkManager
- No hardcoded API keys — use a Config.swift file with placeholders
- iOS 16.4 compatible APIs only — no iOS 17+ exclusive modifiers
- Every View gets its own file
- Use async/await for all network calls

## Source Directory
All Swift source files must be created inside `wandr/` (the folder containing wandrApp.swift), NOT at the project root.