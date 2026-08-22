# Implementation Plan: Task Management

**Branch**: `001-task-management` | **Date**: 2026-08-18 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-task-management/spec.md`

## Summary

The feature delivers the app's **Today** (hourly timeline) and **Weekly** (drag-to-reschedule) surfaces for personal, offline-first task management. Users create tasks for today (a deep-work block or a specific time) or schedule lightweight **weekly drafts** for future days; a separate Notification Service prompts promotion one day prior. Tasks are immutable except for deletion (Weekly-only), intra-day time re-drag, and status completion. The technical approach follows the project constitution: feature-based Clean Architecture (Domain / Data / Presentation) in Flutter/Dart with GetX (GetBuilder-only), Hive offline storage, and a glassmorphism + RTL UI.

## Technical Context

**Language/Version**: Dart 3.11.5 on the Flutter SDK (stable)

**Primary Dependencies**: `get` (GetX — state + routing + DI), `hive` + `hive_flutter` (offline local storage), `hive_generator` + `build_runner` (dev — Hive type adapters). `flutter_local_notifications` is used by the **separate** Notification Service feature (out of scope here); this feature only defines the contract it must satisfy.

**Storage**: Hive (on-device local NoSQL boxes), offline-first, no network dependency.

**Testing**: `flutter test` — domain unit tests for every UseCase and repository contract are mandatory (per constitution); widget/integration tests recommended.

**Target Platform**: iOS and Android (Flutter mobile), RTL Arabic audience. (The repo also contains linux/macos/windows/web template stubs, but they are not in scope.)

**Project Type**: mobile-app

**Performance Goals**: UI interactions respond < 100 ms; Today timeline renders at 60 fps; add + schedule a task completes in < 30 s (SC-001).

**Constraints**: Offline-capable (no network); low memory footprint — no reactive runtime (GetBuilder only), controllers must dispose all resources in `onClose()`; strict daily isolation (no cross-day carryover).

**Scale/Scope**: Single personal user, local-only; historical tasks retained indefinitely for the future Statistics feature; 2 of 3 app tabs owned here (Today, Weekly); per-day task count unbounded but typically tens.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| # | Principle | Gate | Status |
|---|-----------|------|--------|
| I | Strict Feature-Based Clean Architecture | Domain/Data/Presentation separated; dependencies point inward only | PASS |
| II | Domain Layer Purity (Pure Dart) | Entities / repo interfaces / UseCases are pure Dart, no `flutter` imports | PASS |
| III | GetBuilder Only (no reactive) | No `.obs` / `Obx` / `GetX<T>`; updates via `GetBuilder` + `update()` | PASS |
| IV | GetX Routing Only | Navigation via `Get.to` / `Get.off` / `Get.back` / `Get.dialog` / `Get.bottomSheet` | PASS |
| V | Full Bindings, No Empty Placeholders | All controllers/usecases/repos registered via `Get.lazyPut` / `Get.put` in a binding | PASS |
| VI | Controller Lifecycle & Memory Safety | `onInit`/`onReady`/`onClose`; `onClose` disposes `Timer`, controllers, Hive boxes | PASS |
| VII | Offline-First & Daily Isolation | Hive; Data layer applies `date == today` filter internally; no carryover | PASS |
| VIII | Glassmorphism & RTL | `ClipRRect` + `BackdropFilter(blur: 10)`; RTL default; logic in controller | PASS |
| IX | Notification Service Boundary | Notifications never write DB; on accept they trigger a UseCase / route | PASS |

**Post-design re-check**: All nine gates remain PASS. The promotion flow (FR-017/FR-018) routes the notification accept through `PromoteDraftUseCase` / the task-add route rather than writing Hive directly, satisfying Principle IX. No violations → Complexity Tracking not required.

## Project Structure

### Documentation (this feature)

```text
specs/001-task-management/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── navigation.md
│   └── notification-integration.md
└── tasks.md   # Phase 2 output (/speckit.tasks) — NOT generated here
```

### Source Code (repository root)

```text
lib/
├── main.dart
├── app/
│   ├── pages/              # app shell with 3 tabs (Today, Weekly, Statistics placeholder)
│   └── bindings/           # global + initial bindings
├── core/
│   ├── di/                 # dependency-injection setup (Get.lazyPut/Get.put)
│   ├── theme/              # glassmorphism + RTL theme tokens
│   └── widgets/            # GlassContainer, AppScaffold
└── features/
    └── task/
        ├── domain/
        │   ├── entities/   # task_entity.dart, weekly_draft_entity.dart, task_status.dart, deep_work_block_entity.dart, deep_work_session.dart, block_period.dart
        │   ├── repositories/ # task_repository.dart, weekly_draft_repository.dart
        │   └── usecases/   # add_task, get_today_tasks, get_weekly_items, reschedule_task,
        │                   #   get_deep_work_blocks, add_deep_work_session, complete_deep_work_session, delete_deep_work_session
        │                   #   complete_task, delete_task, retime_task, promote_draft
        ├── data/
        │   ├── models/      # task_model.dart (Hive), weekly_draft_model.dart (Hive), deep_work_block_model.dart (Hive)
        │   ├── datasources/ # hive_task_datasource.dart, hive_deep_work_block_datasource.dart (both apply daily-isolation filter)
        │   └── repositories/ # task_repository_impl.dart, weekly_draft_repository_impl.dart, deep_work_schedule_repository_impl.dart
        └── presentation/
            ├── bindings/    # task_binding.dart (registers all usecases/controllers/repos)
            ├── controllers/ # today_controller, weekly_controller, task_add_controller,
            │   #   deep_work_schedule_controller
            │                #   focus_session_controller
            ├── pages/       # today_page, weekly_page, task_add_page, focus_session_page
            └── widgets/     # hourly_timeline, task_card, deep_work_block, empty_state,
                             #   weekly_grid, drag handlers
test/
├── unit/                   # domain usecases + repository contracts (mandatory)
├── widget/                 # presentation smoke tests
└── integration/            # end-to-end happy paths
```

**Structure Decision**: Feature-based Clean Architecture under `lib/features/task/` (Principle I). `domain/` is pure Dart; `data/` binds Hive; `presentation/` holds GetX controllers/pages/widgets. Cross-cutting glass/RTL theme and DI live in `core/`. Tests mirror the layers — domain unit tests are mandatory per the constitution.

## Complexity Tracking

No constitution violations. (Table intentionally left empty — all gates PASS, no justified complexity required.)
