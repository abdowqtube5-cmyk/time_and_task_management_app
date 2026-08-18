# Task Management Feature

> **Goal of this document:** Consolidate the design inputs for the Time & Energy
> Management app into a single, actionable spec for building the **Task Management
> Feature**, and describe *how* to build it on top of the project's strict
> Clean Architecture (Domain → Data → Presentation + Notification Service).

---

## 1. Source Materials

This document is synthesized from four planning files:

| Source file | What it contributes |
| --- | --- |
| `flowchart.md` | UI/UX structure, color semantics, **Strict Daily Isolation**, Add-Task user flow, and Execution nodes. (Notifications & Statistics noted here belong to separate features — see Scope below.) |
| `Entity Relationship.md` | The **Task Data Schema** — the canonical field list (`id`, `title`, `description`, `date`, `time`, `status`) and the `TaskStatus` enum. |
| `Interactive Task Pull Feature in Weekly Schedule.md` | Drag-and-drop rescheduling inside the Weekly View, layer-by-layer (Presentation → Controller → Domain/Data), and its edge-case rules. |
| `Task and Energy Management Application (Offline-First Clean Architecture).md` | The mandated **Clean Architecture** and data flow: Domain is the sole authority, Data hides the Daily Isolation filter, Notifications must trigger UseCases (never touch the DB directly). |

The architecture described below is enforced by the project's `agent.md`
(GetBuilder-only state management, GetX routing, Hive storage, no `.obs`/`Obx`).

> **Scope of this feature.** The Task Management Feature covers the **core task
> lifecycle and scheduling**: the domain/data model, the **Today** page (hourly
> timeline + task execution), the **Week** page (including drag-and-drop
> reschedule), and the Add-Task flow. The **Notification/Accountability Service**
> and the **Statistics** page are **separate features** and are intentionally
> excluded from this document — they will be specified and built later.

---

## 2. Core Concepts

### 2.1 Task Data Schema (the contract for everything)

Every task in the system is described by the following fields. The Hive
`TaskModel` **must map exactly** to the domain `TaskEntity`.

| Field | Type | Notes |
| --- | --- | --- |
| `id` | `String` (UUID) | Primary key, guarantees data integrity. |
| `title` | `String` | Task name. |
| `description` | `String` | Optional extra notes. |
| `date` | `String` (`YYYY-MM-DD`) | **Daily Isolation Key** — used by the repository filter (`date == today`). |
| `time` | `String` (`HH:mm`) | Scheduled execution / notification trigger time. |
| `status` | `TaskStatus` (enum) | One of exactly three: `pending`, `completed`, `failed`. |

```dart
enum TaskStatus { pending, completed, failed }
```

### 2.2 Strict Daily Isolation

- At **midnight**, all of yesterday's tasks **disappear** from the Today view —
  whether they were completed (✓) or failed (✗).
- The Today UI is **always clean and new**; tasks are **never rolled over** to the
  next day.
- The isolation is enforced by a **secret filter inside the Data layer**
  (`date == today`). The Domain asks for "today's tasks"; the repository filters
  and returns only those. The filter is invisible to the rest of the app.

### 2.3 The App's Main Tabs (UI/UX)

The app exposes three main tabs. **This feature owns the first two**; the third is
a separate feature (out of scope here).

1. **Today View (hourly calendar)** — *[part of this feature]* `CustomScrollView` of the day's hours.
   - 🟢 **Green** = Morning *Deep Work* block.
   - 🟣 **Purple** = Evening *Deep Work* block.
   - 🟠 **Orange** = Independent tasks with a specific time (cards at exact minutes).
   - Deep-work tasks run a **focus timer (25 / 5)**.
2. **Weekly View** — *[part of this feature]* shows tasks scheduled for upcoming days; supports drag-and-drop rescheduling.
3. **Statistics** — *[separate feature — not in scope here]* local charts summarizing completion/failure rates of past days from stored data.

### 2.4 Color & Semantic Mapping

| Color | Meaning | Behavior |
| --- | --- | --- |
| Green | Morning deep-work block | 25/5 focus timer |
| Purple | Evening deep-work block | 25/5 focus timer |
| Orange | Specific-time independent task | Precise time + break barriers; renders as a card |

---

## 3. Architecture (as mandated)

Strict, feature-based Clean Architecture. **Domain is the sole authority** — no
data enters or leaves without its approval.

```
┌──────────────────────────────────────────────────────────┐
│                  PRESENTATION LAYER                       │
│  UI (Today / Weekly / Statistics)  +  GetBuilder Controllers│
└───────────────▲───────────────────────┬───────────────────┘
                │ calls                  │ returns entities
┌───────────────┴───────────────────────▼───────────────────┐
│                     DOMAIN LAYER                          │
│  TaskEntity · TaskRepository (interface) · UseCases        │
│  (pure Dart, zero framework dependencies)                  │
└───────────────▲───────────────────────┬───────────────────┘
                │ implements             │ requests data
┌───────────────┴───────────────────────▼───────────────────┐
│                      DATA LAYER                           │
│  TaskRepositoryImpl · TaskModel (Hive) · Hive Box          │
│  (applies Daily Isolation filter internally)               │
└──────────────────────────────────────────────────────────┘
```

| Layer | Responsibility | Dependencies |
| --- | --- | --- |
| **Domain** | Pure business logic: entities, repository interfaces, use cases. | None |
| **Data** | Executes contracts, talks to Hive, hides the daily-isolation filter. | Domain only |
| **Presentation** | UI + `GetBuilder` controllers; calls use cases, updates via `update()`. | Domain only |

---

## 4. How to Build the Task Management Feature

Build **logic-first, in dependency order**: start with the **Domain** (entities,
repository contract, and use cases — pure Dart with no Flutter dependency), then
the **Data** layer (Hive model + repository implementation), and finally the
**Presentation** layer (controllers + UI). Register everything in the DI
container. **Notifications and Statistics are out of scope here** — they are
separate features, built later.

### 4.1 Domain Layer

**Entities**
- `TaskEntity` — pure data class with the six schema fields + `TaskStatus`.

**Repository interface** — `TaskRepository` (abstract contract only):
```dart
abstract class TaskRepository {
  Future<List<TaskEntity>> getTodayTasks();
  Future<List<TaskEntity>> getWeeklyTasks();
  Future<void> addTask(TaskEntity task);
  Future<void> updateTaskStatus(String id, TaskStatus status);
  Future<void> rescheduleTask(String id, String newDate);
}
```

**UseCases** (one class per action, single `call()`):
- `GetTodayTasksUseCase` → returns today's tasks (post-filter).
- `GetWeeklyTasksUseCase` → returns upcoming/this-week tasks.
- `AddTaskUseCase` → persists a new task (today or as a weekly draft).
- `UpdateTaskStatusUseCase` → flips `pending → completed/failed`.
- `RescheduleTaskUseCase` → changes only the `date` field for a task.

> UseCases are the **only** way Presentation/Notification layers mutate state.

### 4.2 Data Layer

- `TaskModel` extends/implements `TaskEntity` and carries Hive `@HiveType` /
  `@HiveField` annotations matching the schema exactly.
- `TaskRepositoryImpl implements TaskRepository`:
  - Holds a Hive `Box<TaskModel>`.
  - `getTodayTasks()`: reads all, **filters by `date == today` internally**, returns
    the matching list upward as `TaskEntity`.
  - `rescheduleTask(id, newDate)`: fetch by `id`, update **only** `date`, persist —
    leave every other field untouched.
  - `updateTaskStatus(id, status)`: fetch by `id`, update `status`, persist.

### 4.3 Presentation Layer (GetBuilder only)

State management rule (from `agent.md`): **use `GetBuilder` for all updates; call
`update()` manually. Never use `.obs`, `Obx`, or `GetX<T>`.**

**Controllers** (one per concern):
- `TodayController` — loads today's tasks, exposes deep-work vs specific-time lists,
  drives the hourly timeline, handles execution nodes.
- `WeeklyController` — loads weekly tasks, handles drag-drop reschedule (optimistic
  update), re-draws via `update()`.

**Add-Task BottomSheet workflow** (state machine in a controller):
1. **Q1 — When?** → *Today* proceeds to Q2; *Another day* simply saves the task as
   a **weekly draft** (its future-day `date` is stored as-is). The proactive
   "one day before" reminder that later nudges the user is owned by the separate
   **Notification feature**, not this one.
2. **Q2 — Nature of time?** → *Deep Work* routes to morning (green) or evening
   (purple) with the 25/5 timer; *Specific time* assigns an exact `HH:mm` and
   break barriers → orange card.

**Execution nodes** (per active task):
`Timer active?` → `Working on task?` → `User done completely?` → `Task finished?`
- If the timer is off, the task moves to **Pending**.
- On timer end, if not fully done → take a break and return to the pending branch.
- On final finish → close the cycle and save to the log/statistics.

### 4.4 Interactive Drag-and-Drop Reschedule (Weekly View)

Layer-by-layer implementation:

**Presentation**
- Wrap each task card in `Draggable<TaskEntity>`:
  - `feedback`: small floating card at `Opacity: 0.8` following the finger.
  - `childWhenDragging`: hide/dim the original card to signal the move.
  - `data`: the full `TaskEntity`.
- Wrap each day column in `DragTarget<TaskEntity>`:
  - `onWillAcceptWithDetails`: accept only if the target day ≠ the task's current
    `date`.
  - `onAcceptWithDetails`: capture the `TaskEntity` + `newDate`, hand both to
    `WeeklyController`.

**Controller**
- Receives the drop → calls `RescheduleTaskUseCase(taskId, newDate)` → performs an
  **optimistic UI update** (move card locally) → `update()` to redraw only the
  weekly `GetBuilder` (high performance).

**Domain & Data**
- `RescheduleTaskUseCase(taskId, newDate)` → `TaskRepository.rescheduleTask`.
- `TaskRepositoryImpl` finds the task in the Hive box by `id` and updates **only**
  the `date` field.

**Edge cases & rules (must enforce):**
1. **Drop on Today** (`newDate == today`): do **not** insert randomly — auto-open
   the daily categorization BottomSheet (deep work vs specific time).
2. **Same-day drop**: ignore the event, snap the card back, **no DB call**.
3. **Past-day drop**: **forbidden** — protect the daily-isolation logic.

---

## 5. Build Order / Implementation Checklist

1. **Domain**
   - [ ] `TaskStatus` enum + `TaskEntity`.
   - [ ] `TaskRepository` interface.
   - [ ] UseCases: `GetTodayTasks`, `GetWeeklyTasks`, `AddTask`,
        `UpdateTaskStatus`, `RescheduleTask`.
2. **Data**
   - [ ] `TaskModel` (Hive-annotated, mirrors schema).
   - [ ] `TaskRepositoryImpl` with internal `date == today` filter.
   - [ ] Hive box init + adapter registration.
3. **DI**
   - [ ] Register models, repository, all use cases, and controllers via
        `Get.lazyPut()` / `Get.put()` (no empty placeholders).
4. **Presentation**
   - [ ] `TodayController` + hourly timeline UI (green/purple/orange semantics).
   - [ ] Add-Task BottomSheet state machine (Q1 → Q2).
   - [ ] `WeeklyController` + `Draggable`/`DragTarget` reschedule + edge cases.
5. **Verify**
   - [ ] Daily Isolation: yesterday's tasks vanish at midnight, never roll over.
   - [ ] Reschedule updates only `date`; other fields untouched.
   - [ ] No `.obs`/`Obx`/`GetX<T>` anywhere — `GetBuilder` + `update()` only.

> **Out of scope for this feature (separate features, built later):**
> - **Notification / Accountability Service** — local notifications, background
>   service, and the ✓/✗ status triggers.
> - **Statistics page** — historical charts and completion/failure aggregation.

---

## 6. Quick Reference: Business Rules

These are **hard constraints** the implementing model must enforce. Each rule maps
directly to a behavior in the code.

- **Daily Isolation = a filter, NOT a deletion.**
  - At midnight the *Today view* must stop showing yesterday's tasks — they are
    **hidden by the `date == today` filter**, and they are **never rolled over** to
    the next day.
  - This is a **query/view filter applied inside `TaskRepositoryImpl`**, not a
    physical delete. The `TaskModel` records **stay in Hive** so the future
    Statistics feature can later read the history.
  - ❌ Do **not** delete tasks from storage at midnight. ✅ Just stop returning them
    for `date == today`.

- **Task status is a closed enum of exactly three values:** `pending`, `completed`,
  `failed`. No fourth state may ever be introduced.

- **Reschedule mutates only `date`.** `RescheduleTaskUseCase` →
  `TaskRepositoryImpl.rescheduleTask(id, newDate)` must update **only** the `date`
  field. `title`, `description`, `time`, and `status` are left untouched.

- **Today-drop auto-opens the categorization BottomSheet (structured, not random, not a coercion).**
  - When a task is dropped on the current day's column (`newDate == today`), do
    **not** insert it arbitrarily.
  - The app **automatically opens** the daily categorization BottomSheet to ask:
    deep work (green/purple) or specific time (orange). The user still **makes the
    choice** — the sheet is a *required step in this flow* because Today's layout is
    structured.
  - "Forces" here means the sheet **appears automatically on that drop**; it does
    **not** mean the user is denied options.

- **Drag-drop guards:**
  - **Past-day drop is blocked** — never allow dropping onto a day earlier than
    today (this protects the daily-isolation logic).
  - **Same-day drop is a no-op** — if `newDate == task.date`, ignore the event and
    snap the card back with **no** repository/DB call.

- **State updates go exclusively through `GetBuilder` + `update()`.**
  - ❌ Never use `.obs`, `Obx`, `GetX<T>`, or any reactive variable.
  - ✅ Call `update()` inside the controller after a mutation to redraw.
