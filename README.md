# AI Food Companion

AI Food Companion is a student-focused food recommendation application that helps users decide **what to eat or cook** based on their remaining budget, protein requirement, taste preferences, available mess food, and available ingredients.

The project is designed to work with a **local dataset and rule-based recommendation engine**, so the first version does not depend on expensive paid AI APIs.

---

## Project Idea

Students often struggle with questions like:

* What should I eat today?
* What can I eat within my remaining budget?
* How can I complete my daily protein target?
* What can I cook with the ingredients available?
* Which option matches my taste preference?
* What should I choose from today’s mess menu?

AI Food Companion combines these conditions and suggests practical meal options.

### Example

```text
Remaining budget: ₹30
Remaining protein: 15 g
Taste profile: Simple and healthy
Mess availability: Eggs, banana, dal

Suggestion:
2 boiled eggs + 1 banana
```

---

## Core Features

### 1. Personalized Food Suggestions

The app recommends meals using:

* Remaining daily budget
* Remaining protein target
* Taste profile
* Vegetarian or non-vegetarian preference
* Mess or canteen availability
* User likes and dislikes
* Meal type
* Time of day

---

### 2. What Can I Cook?

Users who select **“I can cook”** can enter their available ingredients.

The app then recommends recipes based on:

* Available ingredients
* Cooking time
* Budget
* Protein requirement
* Taste preference
* Recipe difficulty

### Example

```text
Available ingredients:
Egg, onion, tomato, roti

Cooking time:
15 minutes

Suggestion:
Egg bhurji with 2 rotis
```

---

### 3. Budget Tracking

The app tracks:

* Daily food budget
* Amount already spent
* Remaining budget
* Cost of recommended meals

The recommendation engine avoids meals that exceed the user’s available budget.

---

### 4. Protein Tracking

The app calculates:

* Daily protein target
* Protein already consumed
* Remaining protein requirement
* Protein provided by each suggested meal

---

### 5. Mess Availability

Users can select or manually enter the food available in their mess or canteen.

The app gives higher priority to foods that are currently available.

Example:

```text
Today's mess menu:
Dal, rice, roti, curd and boiled eggs
```

---

### 6. Taste Profile

The app learns or stores user preferences such as:

* Spicy
* Sweet
* Simple
* Healthy
* Light
* High-protein
* Indian
* Vegetarian
* Non-vegetarian

Users can also like, dislike, accept, or reject suggestions.

---

### 7. Food Logging

Users can log what they have eaten.

The app updates:

* Calories consumed
* Protein consumed
* Money spent
* Remaining budget
* Remaining nutrition target

---

## How Recommendations Work

The first version uses a **rule-based recommendation engine**.

It does not require a trained machine-learning model.

### Recommendation Flow

```text
User Profile
      ↓
Remaining Budget
      ↓
Remaining Protein
      ↓
Taste Preference
      ↓
Mess Availability or Ingredients
      ↓
Filter Matching Foods
      ↓
Calculate Best Food Combinations
      ↓
Rank Suggestions
      ↓
Show Final Recommendation
```

### Basic Rules

```text
1. Remove foods that exceed the remaining budget.
2. Remove unavailable foods.
3. Match the user's dietary preference.
4. Prefer meals that complete the protein requirement.
5. Match the user's taste profile.
6. Prefer liked foods.
7. Avoid disliked foods.
8. Rank the best combinations.
```

---

## Does This Project Need AI Model Training?

Not for the first version.

The MVP can work using:

```text
Food Dataset
+
Recipe Dataset
+
Rule-Based Recommendation Engine
+
User Preference Scores
```

Machine learning can be added later after enough user interaction data is collected.

### Future ML Use Cases

A custom ML model may later be used for:

* Predicting user food preferences
* Ranking meal recommendations
* Predicting which suggestion the user will accept
* Classifying taste profiles
* Personalizing suggestions from previous food history

---

## API Requirement

The MVP does not require a paid AI API.

| Feature             | Paid API Required? | MVP Solution               |
| ------------------- | -----------------: | -------------------------- |
| Food recommendation |                 No | Dataset and rules          |
| Protein calculation |                 No | Local calculation          |
| Budget calculation  |                 No | Local calculation          |
| Recipe suggestions  |                 No | Local recipe dataset       |
| Taste matching      |                 No | Tags and preference scores |
| Mess menu           |                 No | Manual or local input      |
| Food logging        |                 No | Local database             |
| Chat assistant      |           Optional | Gemini or OpenAI later     |
| Cloud sync          |           Optional | Firebase or Supabase later |

---

## Recommended Technology Stack

### Frontend

* Flutter
* Dart
* Material 3

### State Management

* Provider or Riverpod

### Local Storage

* SharedPreferences
* Hive
* SQLite or Drift

### Dataset Format

* JSON
* CSV
* Local SQLite database

### Optional Backend

* Firebase
* Supabase
* Node.js
* FastAPI

### Optional AI Integration

* Gemini API
* OpenAI API
* Custom machine-learning model

---

## Suggested Project Structure

```text
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
│
├── data/
│   ├── models/
│   ├── repositories/
│   ├── local/
│   └── datasets/
│
├── features/
│   ├── onboarding/
│   ├── dashboard/
│   ├── food_logger/
│   ├── recommendations/
│   ├── cook_suggestions/
│   ├── budget_tracker/
│   ├── protein_tracker/
│   ├── mess_menu/
│   └── profile/
│
├── services/
│   ├── recommendation_engine.dart
│   ├── nutrition_service.dart
│   ├── recipe_matcher.dart
│   └── preference_service.dart
│
├── providers/
├── widgets/
└── main.dart

assets/
├── data/
│   ├── foods.json
│   ├── recipes.json
│   ├── taste_tags.json
│   └── sample_mess_menu.json
│
├── images/
└── icons/
```

---

## Sample Food Dataset

```json
{
  "id": "food_001",
  "name": "Boiled Egg",
  "category": "Protein",
  "cost": 10,
  "calories": 70,
  "protein": 6,
  "carbohydrates": 1,
  "fat": 5,
  "mealTypes": [
    "breakfast",
    "snack"
  ],
  "tasteTags": [
    "simple",
    "healthy",
    "high-protein"
  ],
  "availability": [
    "mess",
    "canteen",
    "home"
  ],
  "isVegetarian": false
}
```

---

## Sample Recipe Dataset

```json
{
  "id": "recipe_001",
  "name": "Egg Bhurji with Roti",
  "ingredients": [
    "egg",
    "onion",
    "tomato",
    "spices",
    "roti"
  ],
  "cookingTimeMinutes": 15,
  "estimatedCost": 35,
  "calories": 350,
  "protein": 18,
  "difficulty": "easy",
  "tasteTags": [
    "spicy",
    "Indian",
    "high-protein"
  ],
  "instructions": [
    "Chop the onion and tomato.",
    "Heat a pan and cook the vegetables.",
    "Add eggs and spices.",
    "Cook until the eggs are ready.",
    "Serve with roti."
  ]
}
```

---

## Recommendation Score Example

Each food or recipe can receive a score.

```text
Budget match       = 30 points
Protein match      = 30 points
Taste match        = 20 points
Availability       = 10 points
User preference    = 10 points
--------------------------------
Maximum score      = 100 points
```

The food combination with the highest valid score is recommended first.

---

## Development Roadmap

### Phase 1: Basic MVP

* User onboarding
* Budget input
* Protein target input
* Taste preference selection
* Mess menu selection
* Basic food recommendations
* Local food dataset

### Phase 2: Cooking Suggestions

* “I can cook” option
* Ingredient selection
* Recipe matching
* Cooking-time filter
* Recipe instructions

### Phase 3: Food Logging

* Log consumed meals
* Track spending
* Track protein
* Daily progress dashboard
* Meal history

### Phase 4: Personalization

* Like and dislike system
* Accepted and rejected suggestions
* Preference scoring
* Improved recommendation ranking

### Phase 5: Optional AI and ML

* Natural-language food queries
* Chat-based assistant
* Custom preference-prediction model
* Cloud synchronization
* Personalized weekly reports

---

## Installation

### Prerequisites

Install:

* Flutter SDK
* Dart SDK
* Android Studio or VS Code
* Android SDK
* Git

Check your Flutter setup:

```bash
flutter doctor
```

### Clone the Repository

```bash
git clone https://github.com/your-username/ai-food-companion.git
```

### Open the Project

```bash
cd ai-food-companion
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

```bash
flutter run
```

---

## Build APK

To generate a debug APK:

```bash
flutter build apk --debug
```

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available inside:

```text
build/app/outputs/flutter-apk/
```

---

## Project Goals

The main goals of this project are:

* Help students eat better within a limited budget
* Make protein and nutrition tracking easier
* Reduce confusion about what to eat
* Use mess and canteen food effectively
* Suggest simple meals based on available ingredients
* Avoid unnecessary dependency on expensive AI APIs
* Build a recommendation system that can improve over time

---

## Future Improvements

* Barcode scanning
* Food image recognition
* Voice-based food logging
* Weekly meal planning
* Gym-focused meal mode
* Weight gain and weight loss modes
* Medical diet filters
* Allergy warnings
* Mess administrator dashboard
* Community-shared mess menus
* Offline nutrition database
* Personalized ML recommendation model
* Hindi and Hinglish support

---

## Important Note

This application is intended for educational and general wellness purposes.

It should not replace professional medical or nutritional advice. Users with allergies, medical conditions, or strict dietary requirements should consult a qualified healthcare or nutrition professional.

---

## Contributors

* Member 1 – Dataset and nutrition data
* Member 2 – Flutter frontend and UI
* Member 3 – Recommendation logic and backend
* Member 4 – Testing, documentation and presentation

---

## License

This project is created for educational purposes.

You may add an open-source license such as the MIT License depending on your project requirements.

---

## Project Status

```text
Status: Under Development
Current Stage: MVP Development
Primary Approach: Dataset + Rule-Based Recommendation
Paid AI Dependency: Not Required
```
