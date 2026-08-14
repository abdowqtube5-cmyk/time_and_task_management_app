<!--
Sync Impact Report
- Version change: N/A (unfilled template) → 1.0.0
- Change type: Initial ratification (first fill derived from agent.md Flutter/Dart rules)
- Modified principles: None (all principles are new)
- Added principles:
  I. Strict Feature-Based Clean Architecture
  II. Domain Layer Purity (Pure Dart, Zero Framework Dependencies)
  III. State Management — GetBuilder Only (Reactive Programming Forbidden)
  IV. Navigation — GetX Routing Only
  V. Dependency Injection — Full Bindings, No Empty Placeholders
  VI. Controller Lifecycle & Memory Safety
  VII. Offline-First Storage & Strict Daily Isolation
  VIII. UI/UX — Glassmorphism & RTL
  IX. Notification Service Boundary (UseCase-Triggered)
- Added sections:
  - Task Data Schema & App Structure (Section 2)
  - Development Workflow & Quality Gates (Section 3)
- Removed sections: None
- Templates requiring updates:
  - .specify/templates/plan-template.md → ✅ reviewed, no change required (Constitution Check gate is principle-agnostic)
  - .specify/templates/spec-template.md → ✅ reviewed, no change required
  - .specify/templates/tasks-template.md → ✅ reviewed, no change required
  - .pi/prompts/speckit.*.md → ✅ reviewed, no outdated/agent-specific references found
- Follow-up TODOs:
  - TODO(PUBSEC_DEPS): pubspec.yaml does not yet declare get, hive,
    hive_flutter, or flutter_local_notifications required by these
    principles; add them when the first feature is scaffolded.
  - TODO(README): README.md is the default Flutter template; update it to
    reference this constitution and agent.md once onboarding content is ready.
-->

# Time & Task Management App Constitution

## Core Principles

### I. Strict Feature-Based Clean Architecture
The project MUST follow feature-based Clean Architecture with three strictly
separated layers: Domain (pure business logic), Data (storage/execution), and
Presentation (UI + state controllers). Dependencies MUST point inward only:
Data and Presentation depend on Domain; Domain depends on nothing. No data
enters or exits the system without Domain approval.

- Rationale: Strict layering keeps business rules independent of framework,
  storage, and UI, enabling testability and long-term maintainability.

### II. Domain Layer Purity (Pure Dart, Zero Framework Dependencies)
The Domain layer MUST be Pure Dart with zero Flutter framework dependencies.
It MUST contain Entities (e.g., `TaskEntity`), Repository Interfaces (abstract
contracts such as `TaskRepository`), and UseCases (business-logic units such as
`UpdateTaskStatusUseCase`, `RescheduleTaskUseCase`, `GetTodayTasksUseCase`).
Domain is the sole authority for business rules.

- Rationale: A Pure-Dart domain isolates core logic from Flutter/UI churn and
  makes it unit-testable without a Flutter test harness.

### III. State Management — GetBuilder Only (Reactive Programming Forbidden)
ALL state updates MUST use `GetBuilder` with manual `update()` calls inside the
controller. The following are STRICTLY FORBIDDEN: `.obs`, `RxVariables`, `Obx`,
and `GetX<T>` widgets. Reactive programming is disabled project-wide.

- Rationale: Eliminating the reactive runtime minimizes memory overhead on
  mobile devices and keeps the update flow explicit and traceable.

### IV. Navigation — GetX Routing Only
All navigation MUST use GetX exclusively: `Get.to()`, `Get.off()`, `Get.back()`,
`Get.dialog()`, `Get.bottomSheet()`. The standard Flutter `Navigator.push` MUST
NOT be used. Context-less navigation is preferred.

- Rationale: A single routing mechanism avoids dual navigation stacks and keeps
  route transitions consistent across the app.

### V. Dependency Injection — Full Bindings, No Empty Placeholders
Every Controller, UseCase, and Repository MUST be registered via `Get.lazyPut()`
or `Get.put()`. The DI module MUST NOT be an empty placeholder. The DI tree MUST
be fully connected before the UI references any dependents.

- Rationale: A fully wired DI graph prevents runtime "not found" errors and
  guarantees that controllers and use cases exist when the view builds.

### VI. Controller Lifecycle & Memory Safety
Every `GetxController` MUST implement `onInit()`, `onReady()`, and `onClose()`.
`onClose()` MUST dispose all held resources: `ScrollController`,
`TextEditingController`, `Timer`s, open streams, and Hive boxes. No controller
may leak resources across rebuilds.

- Rationale: Mobile devices have constrained memory; disciplined lifecycle
  disposal prevents leaks and crashes during prolonged use.

### VII. Offline-First Storage & Strict Daily Isolation
Core operation MUST be offline-first: all task data persists locally via Hive
with no network dependency. The Data layer MUST apply the Daily Isolation Filter
(`date == today`) internally and return the filtered, contract-compliant result.
At midnight, all prior-day tasks disappear with no carryover between days. The
`date` field (format `YYYY-MM-DD`) is the daily isolation key.

- Rationale: Offline-first guarantees reliability without connectivity, and
  daily isolation keeps the Today view clean and focused on the current day.

### VIII. UI/UX — Glassmorphism & RTL
The UI MUST use Glassmorphism: `ClipRRect` + `BackdropFilter` (blur: 10) with
semi-transparent containers and thin white borders. All layouts MUST be RTL by
default for Arabic users. UI code MUST stay clean; all logic resides in the
controller, never the view.

- Rationale: Consistent glass visuals and RTL correctness are core to the
  product's identity and its target audience.

### IX. Notification Service Boundary (UseCase-Triggered)
Interactive local notifications (`flutter_local_notifications`) MUST NOT modify
the database directly. On user interaction they MUST trigger a Domain UseCase
(e.g., `UpdateTaskStatusUseCase`) so the change flows through Clean
Architecture boundaries.

- Rationale: Routing side-effects through the domain preserves the single
  source of truth and keeps storage logic centralized in the repository.

## Task Data Schema & App Structure

The canonical task model MUST conform to the schema below and be shared by the
Domain `TaskEntity` (pure Dart) and the Data `TaskModel` (Hive-bound). The
`TaskModel` MUST map exactly to `TaskEntity` structure.

| Field | Type | Rule |
|-------|------|------|
| `id` | `String` (UUID) | Primary key; unique per task |
| `title` | `String` | Task title/name |
| `description` | `String` | Optional notes/details |
| `date` | `String` (YYYY-MM-DD) | Daily isolation key for `date == today` filtering |
| `time` | `String` (HH:mm) | Scheduled execution / notification time |
| `status` | `TaskStatus` (enum) | `pending`, `completed`, or `failed` only |

App structure MUST provide three main tabs: **Today** (hourly timeline),
**Weekly** (scheduled tasks with drag-and-drop reschedule), and **Statistics**
(completion/failure charts from local data). Today view color semantics:
Green = Morning Deep Work block, Purple = Evening Deep Work block,
Orange = independent timed tasks.

## Development Workflow & Quality Gates

- Features MUST follow the Spec Kit flow: spec → plan → tasks. The plan's
  **Constitution Check** gate MUST pass before implementation and be re-checked
  after design.
- Every UseCase and Repository contract MUST have unit tests. The Pure-Dart
  domain layer exists specifically to make this possible; tests MUST run via
  `flutter test`.
- Generated or implemented code MUST be complete: no placeholder comments such
  as `// add logic here` in DI, lifecycle, or use-case methods. `GetBuilder`,
  lifecycle methods, and DI registrations MUST be fully implemented.
- All PRs/reviews MUST verify compliance with these principles. Any complexity
  that conflicts with a principle MUST be justified or rejected.
- Runtime development guidance is centralized in `agent.md`; this constitution
  is the governing authority and supersedes conflicting ad-hoc practices.

## Governance

- This constitution is the governing authority for the project. Where it
  conflicts with other guidance (including `agent.md` workflow details), the
  constitution wins; process detail in `agent.md` remains operative where it
  does not conflict.
- Amendments require: (1) a documented change with rationale, (2) a version
  bump per semantic versioning, (3) a Sync Impact Report, and (4) reviewer
  approval.
- Versioning policy (semver): MAJOR = backward-incompatible principle removal
  or redefinition; MINOR = new principle/section or materially expanded
  guidance; PATCH = clarifications, wording, or typo fixes.
- Compliance review: every spec/plan/tasks cycle MUST load this file and verify
  principle adherence; constitution violations are CRITICAL and MUST be
  remediated before merge.

**Version**: 1.0.0 | **Ratified**: 2026-08-14 | **Last Amended**: 2026-08-14
