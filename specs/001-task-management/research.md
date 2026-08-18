# Research: Task Management

Decisions below resolve every technical unknown for this feature. No external
research was required because the project **constitution** is the governing
authority and already fixes the architecture, state management, storage, and UI
rules. Each decision records the choice, rationale, and rejected alternatives.

## Decision 1 — Local storage: Hive

- **Decision**: Hive (typed key-value boxes via generated `@HiveType` adapters).
- **Rationale**: Offline-first (Principle VII), no SQL, fast, typed models, no
  network. Matches the constitution's fixed `Task` schema.
- **Alternatives considered**: `sqflite`/`drift` (SQL, heavier, invites reactive
  drift), `shared_preferences` (simple KV, no querying/filtering), `Isar`
  (modern but an extra dependency). Hive chosen per constitution.

## Decision 2 — State / routing / DI: GetX (GetBuilder-only)

- **Decision**: `get` package — `GetBuilder` for state, GetX routes for navigation,
  `Get.lazyPut`/`Get.put` for DI.
- **Rationale**: Constitution Principles III, IV, V mandate exactly this. Minimal
  boilerplate, single mechanism.
- **Alternatives considered**: `Bloc` (verbose), `Provider` (manual wiring),
  `Riverpod` (reactive — forbidden by Principle III). All rejected.

## Decision 3 — WeeklyDraft vs Task modeling

- **Decision**: Two distinct entities. `WeeklyDraftEntity` (lightweight: `id`,
  `title`, `targetDate`) represents a not-yet-promoted schedule. `TaskEntity`
  (full: `id`, `title`, `description?`, `date`, `time`, `status`) represents a
  created/promoted task. Promotion **creates** a `Task` from the draft and
  consumes the draft.
- **Rationale**: The constitution `Task` schema requires `time` + `status`; a
  future schedule lacks them until the user fills details on accept (FR-017 /
  Assumptions). A single required-`time` `Task` cannot represent a pre-promotion
  draft without violating FR-004. A separate lightweight draft avoids that.
- **Alternatives considered**: one `Task` with nullable `time` + a `promoted`
  flag — rejected because it contradicts the fixed constitution schema (`time` is
  a required `String`; `status` allows only 3 values).

## Decision 4 — Daily isolation & midnight rollover

- **Decision**: The Data layer filters `date == today` internally (Principle VII).
  No background scheduler/cron; "tasks disappear at midnight" is a read-time
  filter. Historical tasks are retained (for Statistics) but excluded from Today.
- **Rationale**: Simple and correct, no background work. Satisfies SC-002 (100%
  absent, zero carryover).

## Decision 5 — Notification Service boundary & promotion contract

- **Decision**: The separate Notification Service (out of scope here) delivers the
  "Do you want to list the task tomorrow?" prompt one day before `targetDate`. On
  **accept** it MUST NOT write the DB; it triggers this feature via a GetX route to
  the task-add screen pre-seeded with the draft's date (or calls
  `PromoteDraftUseCase`, which navigates). This feature exposes that route and the
  UseCase (Principle IX). Sequential chaining (FR-018) is handled by the task-add
  flow reading remaining drafts for that date.
- **Rationale**: Keeps storage centralized in the repository/domain; notifications
  are side-effects only. Matches FR-017/FR-018.
- **Alternatives considered**: Notification writes Hive directly — rejected
  (violates Principle IX).

## Decision 6 — Drag-and-drop

- **Decision**: Use Flutter built-in `Draggable` / `DragTarget` (and
  `LongPressDraggable` for the timeline) — **no extra dependency**. Weekly: drag
  card day→day. Today: drag a specific-time card hour→hour (updates `time` only,
  FR-019). Overlap allowed; cards stack (FR-022).
- **Rationale**: Avoids adding a drag package; keeps the dependency set minimal and
  aligned with the constitution.
- **Alternatives considered**: `reorderables` / `draggable_gridview` packages —
  rejected to minimize dependencies.

## Decision 7 — Focus session timing

- **Decision**: 25-min focus / 5-min break `Timer` inside `FocusSessionController`;
  `Timer` disposed in `onClose()` (Principle VI). Completion is confirmed
  explicitly by the user (no auto-complete) → `status` becomes `completed`/`failed`.

## Decision 8 — Pubspec dependencies to add

- **Decision**: Add `get`, `hive`, `hive_flutter` (runtime) and `hive_generator`,
  `build_runner` (dev). `flutter_local_notifications` belongs to the separate
  Notification Service feature; this feature only defines the contract.
- **Rationale**: Resolves the constitution `TODO(PUBSEC_DEPS)` (deps not yet
  declared in `pubspec.yaml`).

## Deferred (non-blocking, plan-level — flagged during /speckit.clarify)

- **Data retention policy**: indefinite local retention assumed (for Statistics);
  no purge logic.
- **Local DB encryption at rest**: not required for this personal offline feature;
  can be added later.
- **Observability**: minimal for a local app; rely on `flutter test` + manual QA.

None of these block this plan.
