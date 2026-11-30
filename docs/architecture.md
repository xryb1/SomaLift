# SomaLift Codebase Guide

This project is organized so anyone can understand where things live:

- `lib/main.dart`: Starts the app.
- `lib/app/`: Holds the main app setup and the screens users see (like `HomeScreen`).
- `lib/features/`: Holds the core features of the app, grouped by topic:
  - `workouts/`: Workout sessions and logging.
  - `exercises/`: Exercise library and details.
  - `recovery/`: Mind-body check-ins (energy, soreness).
- `lib/data/`: Handles saving and loading data on the device.
- `lib/shared/`: Reusable UI pieces (like buttons) shared across screens.
