# WhichMedicine
> An AI-powered iOS application for medication recognition and management.

WhichMedicine is a mobile solution developed with SwiftUI and Google Gemini AI to help users identify medications through their camera or gallery. The app provides detailed pharmaceutical information, including active ingredients, usage instructions, and equivalents.

## Features
* **AI Recognition:** Uses Google Gemini 1.5 Flash to identify medications from images and verify if the object is indeed a medicine.
* **Detailed Insights:** Retrieves comprehensive data such as drug purpose, warnings, pregnancy categories, and storage conditions.
* **Equivalents (Generic Drugs):** Lists alternative medications with similar active ingredients.
* **User Management:** Firebase integration for user authentication and personalized medication history.
* **Cloud Storage:** Save recognized medications to a personal profile using Firestore.
* **Community Feed:** Share identified drug information with other users in a global feed.

## Tech Stack
* **Frontend:** SwiftUI (MVVM Architecture)
* **Backend/AI:** Google Gemini API
* **Database & Auth:** Firebase Firestore, Firebase Authentication
* **Language:** Swift 5.10
* **Concurrency:** Modern Swift async/await

## Project Structure
```text
WhichMedicineSUI/
├── Anasayfa/          # Recognition logic and main UI
├── Giris/             # User Authentication views
├── IlacDetay/         # Detailed drug information screens
├── Post/              # Community feed and sharing
├── Profil/            # User history and saved medicines
└── Modeller.swift     # Data structures and schemas
