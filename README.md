# Time & Task Management App

Offline-first personal task management for Arabic (RTL) users, built with Flutter/Dart.

## Architecture

This project follows the **constitution** (`.specify/memory/constitution.md`), which is the
governing authority and enforces:

- **Strict feature-based Clean Architecture** — `Domain` (pure Dart) / `Data` (Hive) /
  `Presentation` (GetX). Dependencies point inward only.
- **GetX only** — `GetBuilder` + manual `update()` (no `.obs`/`Obx`/reactive), GetX routing
  (`Get.to`/`Get.off`/...), and `Get.lazyPut`/`Get.put` DI with no empty placeholders.
- **Offline-first + daily isolation** — all tasks persist in Hive with no network; the Data
  layer filters `date == today` internally so previous days never leak into the Today view.
- **Glassmorphism + RTL** — `ClipRRect` + `BackdropFilter(blur: 10)` surfaces, RTL by default.

## Feature: Task Management (001-task-management)

Owns the **Today** (hourly timeline) and **Weekly** (drag-to-reschedule) tabs. The third tab
(Statistics) and the Notification/Accountability Service are separate, out-of-scope features.

- **Today**: add a task for today (deep-work morning/evening or a specific time) or schedule a
  future draft; start a 25/5 focus session; complete/fail; re-time a specific-time card by
  dragging it to another hour.
- **Weekly**: drag a task card day→day to reschedule (date only); today-drop prompts for
  categorization; past-day drops rejected; same-day drops are a no-op; delete is weekly-only.
- **Promotion**: the separate Notification Service triggers promotion via
  `PromoteDraftUseCase` / the `/task/add?draftId=` route (it never writes the DB directly).

## Development

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs   # generate Hive adapters
flutter analyze
flutter test                                                   # domain unit tests (mandatory)
flutter run                                                    # manual end-to-end
```

## Project layout

```
lib/
├── app/        # shell (3 tabs) + bindings + GetX routes
├── core/       # di, theme (glass/RTL), shared widgets
└── features/task/
    ├── domain/      # entities, repositories (interfaces), usecases
    ├── data/        # Hive models, datasource (daily isolation), repository impls
    └── presentation/ # bindings, controllers (GetBuilder), pages, widgets
```

See `specs/001-task-management/` for the full spec, plan, data-model, contracts, and tasks.
