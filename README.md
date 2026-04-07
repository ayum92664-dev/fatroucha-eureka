# flutter_application_1

A new Flutter project.

# "Explore scientific theories for the first time — with a mystery scientist guiding you through every step."

A Flutter quiz app built for the Boredom Economy bootcamp project. Instead of passive reading, users go on short interactive adventures (1–5 minutes) where a mystery scientist from history guides them through a real scientific discovery, asks questions along the way, reacts to their answers, and reveals their identity at the end with a fun fact and a joke.

---

The Problem
People have small pockets of idle time every day — waiting for transport, standing in a queue, sitting in a waiting room. These moments are too short to start something meaningful, yet long enough to feel wasted. Most apps fill this time with passive scrolling.
The Solution
Fatroucha's Eureka turns idle time into a 2–5 minute guided scientific adventure. A mystery scientist (Marie Curie, Tesla, Galileo, Ada Lovelace…) speaks directly to you, builds a story around a real discovery, asks you questions, reacts to your answers, and reveals themselves at the end. Every adventure is different — generated live by AI.

---

Features
• AI-generated adventures — every session is a unique story built by GPT-4o-mini via OpenRouter
• Mystery scientist reveal — scientist identity hidden until the final moment, with a quote, fun fact, and joke
• Star system — earn up to 5 stars per adventure based on correct answers
• Brain Gems — heart any question during the adventure to save it for later review
• Persistent progress — total score and level (Beginner → Intermediate → Expert → Genius) saved to Supabase
• Short interaction loops — each adventure is 5 questions, completable in under 5 minutes

---

Screens
Screen Description
Home Shows total score, level, and adventure count
Loading Fetches AI questions from OpenRouter
Quiz Story-driven questions with scientist reactions
Reveal Scientist reveals identity with quote, fun fact, joke
Result Score, cumulative progress, Fatroucha progress line
Brain Gems All saved questions with correct answers highlighted

---

Tech Stack
Technology Role
Flutter Cross-platform mobile framework
Provider State management across all screens
Supabase Database — stores total score and favorite questions
OpenRouter API (GPT-4o-mini) Generates story questions and scientist persona
flutter_dotenv Loads API keys securely from .env

---

Bootcamp Concepts Used
• Generative AI — OpenRouter API generates unique story-driven questions and full scientist persona (name, field, quote, fun fact, joke) in one structured JSON call
• Database Integration — Supabase stores persistent total score and user-favorited questions across sessions
• State Management — Provider pattern manages all game state (QuizProvider) with a single notifyListeners() pattern
• Automation — Score is saved to Supabase automatically when a quiz finishes, with no manual user action

---

Project Structure
lib/
├── main.dart # App entry, env loading, Supabase init, Provider setup
├── models/
│ └── question.dart # Question data model
├── providers/
│ └── quiz_provider.dart # All game state — questions, score, level, totalScore
├── screens/
│ ├── home_screen.dart # Home with score and level display
│ ├── quiz_screen.dart # Main adventure screen with stars and heart button
│ ├── reveal_screen.dart # Animated scientist reveal
│ ├── result_screen.dart # Score result and Fatroucha progress line
│ └── favorite_screen.dart # Brain Gems — saved questions
├── services/
│ ├── ai_service.dart # OpenRouter API call and JSON parsing
│ └── supabase_service.dart # All Supabase read/write operations
└── widgets/
├── answer_button.dart # Reusable answer option button
├── fatroucha_line.dart # Animated progress line widget
└── score_line_widget.dart # Score-based position indicator
