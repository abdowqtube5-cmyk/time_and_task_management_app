# Data Model: Task Management

## Entities (Domain — pure Dart)

### TaskEntity

The full task record. Mirrors the constitution `Task` schema 1:1.

| Field | Type | Rule |
|-------|------|------|
| `id` | `String` (UUID) | Primary key; unique per task |
| `title` | `String` | Non-empty |
| `description` | `String?` | Optional notes |
| `date` | `String` (YYYY-MM-DD) | Daily-isolation key (`date == today`) |
| `time` | `String` (HH:mm) | Scheduled / notification time |
| `status` | `TaskStatus` | `pending` \| `completed` \| `failed` |

**Validation**
- `title` non-empty.
- `date` matches `YYYY-MM-DD`.
- `time` matches `HH:mm`.
- `status` ∈ {`pending`, `completed`, `failed`} (FR-004).

**State transitions**
- `pending` → `completed` (explicit user confirm).
- `pending` → `failed` (explicit user confirm / session not done).
- No auto-transitions. After creation, only `time` may change (intra-day
  re-drag, FR-019); `title`/`description`/`type` are immutable (FR-020).

### WeeklyDraftEntity

Lightweight scheduled draft for a future day (not yet promoted).

| Field | Type | Rule |
|-------|------|------|
| `id` | `String` (UUID) | Primary key |
| `title` | `String` | Non-empty |
| `targetDate` | `String` (YYYY-MM-DD) | Future day it is scheduled for |
| `createdAt` | `String` (ISO-8601) | Audit timestamp |

**Validation**
- `title` non-empty.
- `targetDate` is a future date (promotion prompt fires on `targetDate - 1`).
- Does **not** require `time` / `status` (filled on promotion).

### TaskStatus (enum)

`pending`, `completed`, `failed`

### DeepWorkBlockEntity (dedicated work schedule)

A separate, dedicated schedule for focused deep work — distinct from specific-time
tasks, which each occupy their own timeline slot. One `DeepWorkBlockEntity` exists
per `date` + `period` combination.

| Field | Type | Rule |
|-------|------|------|
| `id` | `String` (UUID) | Primary key |
| `date` | `String` (YYYY-MM-DD) | Daily-isolation key (`date == today`) |
| `period` | `BlockPeriod` (enum) | `morning` \| `evening` |
| `startTime` | `String` (HH:mm) | Block start (default per constitution; configurable later) |
| `endTime` | `String` (HH:mm) | Block end |
| `sessions` | `List<DeepWorkSession>` | Deep-work tasks within this block |

**DeepWorkSession** (nested)

| Field | Type | Rule |
|-------|------|------|
| `id` | `String` (UUID) | Primary key |
| `title` | `String` | Non-empty |
| `description` | `String?` | Optional notes |
| `status` | `TaskStatus` | `pending` \| `completed` \| `failed` |

**Validation**
- `date` matches `YYYY-MM-DD`.
- `period` ∈ {`morning`, `evening`} (FR-005, FR-014).
- `startTime` < `endTime`.
- Each `session.title` non-empty; `session.status` ∈ {`pending`, `completed`, `failed`}.
- Sessions have **no individual `time`** — they render inside the block (FR-014).

### BlockPeriod (enum)

`morning`, `evening`

## Relationships

- `WeeklyDraftEntity` (1 → 1, consumed into) a scheduled unit on promotion: a draft
  with `targetDate = D`, when accepted on `D-1`, produces either a specific-time `Task`
  (dated `D`, with a `time`) or a `DeepWorkSession` inside a `DeepWorkBlock` (dated `D`,
  `morning`/`evening`); `status = pending`; the draft is removed.
- `TaskEntity.date` is the isolation key. The Data layer filters `date == today`
  for the Today view and `date >= today` (future) for the Weekly view.

## Repository interfaces (Domain)

```text
TaskRepository
  addTask(TaskEntity)                  -> TaskEntity
  getTodayTasks()                      -> List<TaskEntity>   # applies date == today
  getTasksByDate(date)                -> List<TaskEntity>
  rescheduleTask(id, newDate)         -> TaskEntity          # date only (FR-008/09)
  retimeTask(id, newTime)             -> TaskEntity          # time only (FR-019)
  completeTask(id, TaskStatus)        -> TaskEntity          # completed/failed (FR-007)
  deleteTask(id)                                           # weekly-only (FR-015/16)

WeeklyDraftRepository
  saveDraft(WeeklyDraftEntity)        -> WeeklyDraftEntity
  getWeeklyItems()                    -> List<dynamic>       # drafts + future tasks
  getDraftsForDate(date)              -> List<WeeklyDraftEntity>  # for FR-018 chaining
  promoteDraft(id)                    -> TaskEntity          # draft -> task (FR-017)
  deleteDraft(id)

DeepWorkScheduleRepository
  getBlocksForDate(date)                 -> List<DeepWorkBlockEntity>  # applies date == today
  addSession(blockId, DeepWorkSession)   -> DeepWorkBlockEntity         # FR-005
  completeSession(sessionId, TaskStatus) -> DeepWorkBlockEntity         # FR-007
  deleteSession(sessionId)                                                  # weekly-only (FR-015/16)
```

## Data models (Hive-bound, map 1:1 to entities)

- `TaskModel` — `@HiveType`; fields `id`/`title`/`description`/`date`/`time`/
  `status`; `status` via a `@HiveType` enum adapter.
- `WeeklyDraftModel` — `@HiveType`; fields `id`/`title`/`targetDate`/`createdAt`.
- `DeepWorkBlockModel` — `@HiveType`; fields `id`/`date`/`period`/`startTime`/`endTime`/`sessions`; `period` via a `@HiveType` `BlockPeriod` adapter; `sessions` is a list of `DeepWorkSessionModel` (`@HiveType`: `id`/`title`/`description`/`status`).

Both MUST map exactly to their entities (constitution schema rule).

## Lifecycle / state notes

- **Creation**: today task → `Task` (`pending`); future → `WeeklyDraft`.
- **Deep-work schedule**: a `DeepWorkBlock` (morning/evening) is created for a `date`; `DeepWorkSession`s are added to it (FR-005) and completed/failed explicitly (FR-007). Sessions have no individual `time`; they live inside the block. Deletion of a session is weekly-only (FR-015/16).
- **Promotion**: `WeeklyDraft` → `Task` (`pending`) on accept (FR-017). For
  multiple drafts on the same day, only the first is prompted; the rest chain
  sequentially via `getDraftsForDate` (FR-018).
- **Completion**: `pending` → `completed` / `failed` (explicit).
- **Deletion**: allowed only in the Weekly view (FR-015/16) for both future
  `Task` and `Draft`; forbidden in the Today view.
- **Reschedule**: change `date` only (FR-009); intra-day: change `time` only
  (FR-19). Dropping on a past day is rejected (FR-011); same-day is a no-op
  (FR-012).
- **Daily isolation**: previous-day tasks are retained but filtered out of Today
  (SC-002).
- **Overlap**: multiple tasks may share a `time`; cards stack on the timeline
  (FR-022).
