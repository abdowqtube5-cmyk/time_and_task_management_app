pi# Feature Specification: Task Management

**Feature Branch**: `001-task-management`

**Created**: 2026-08-16

**Status**: Draft

**Input**: User description: "Create specification for the new feature I went to create and all the details about it exist in @docs/task_management_feature.md"

## Clarifications

### Session 2026-08-18

- Q: Can users edit or delete existing tasks? → A: Deletion is allowed but ONLY from the Weekly view; tasks in the day/Today view cannot be deleted. (Editing is resolved separately in the Question 3 clarification.)
- Q: How are weekly scheduled drafts promoted to the daily schedule, and what is the Notification Service's role? → A: The separate Notification/Accountability Service (out of scope for implementation) is the trigger: on the scheduled day it sends an accept/decline prompt. Accepting opens the day's task-creation page to fill in the task details; declining leaves the draft unscheduled for that day.
- Q: What details are required when scheduling a weekly task versus filled on the day? → A: Option A — title and target day captured at scheduling; the morning/evening deep-work block or a specific time filled when the user accepts the prompt. Refinement: a local interactive notification is sent one day before the scheduled date ('Do you want to list the task tomorrow?'); accepting opens the task-addition screen. For multiple tasks on the same day, only the first triggers a notification, after which tasks are auto-assigned sequentially for the user to fill in.
- Q: Can users edit a task's details (title, time, type) after creation? → A: Editing of task details is prohibited. The only permitted modification is changing a specific-time task's scheduled time by dragging its card to another hour within the Today timeline (analogous to the weekly day-drag); this updates the `time` field only. Title, description, and scheduling (block membership for deep-work, time slot for specific-time) remain immutable.
- Q: What should the Today and Weekly views show when there are no tasks? → A: Option A — a friendly empty-state prompt with the add-task action visible on each view (e.g., 'No tasks today — tap + to add one' / 'Plan your week — nothing scheduled yet'), styled in the glassmorphism/RTL visual language.
- Q: What happens when a specific-time task is dragged onto an hour that already holds another task? → A: Option A — overlap is allowed; multiple tasks may share the same time and their cards stack on the Today timeline (no conflict blocking). Weekly day-drops already permit many tasks per day.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Add and schedule a task (Priority: P1)

A user creates a new task and decides when it should run. They are first asked
whether the task is for **today** or for **another day**. If it is for today, they
are then asked about the *nature of the task's time*: a **deep-work block**
(morning or evening focus session) or a **specific time** (a precise moment with
its own card on the timeline). If the task is for a future day, it is saved as a scheduled draft (title + target day). One day before the scheduled date, the separate Notification Service sends a proactive confirmation ('Do you want to list the task tomorrow?'). Accepting opens the task-addition page (pre-seeded to that date) so the user chooses the `morning`/`evening` deep-work block or sets a specific `HH:mm` time; declining leaves the draft unscheduled. When several tasks share the same day, only the first prompts, then the remaining tasks are auto-assigned sequentially for the user to fill in.

**Why this priority**: Adding a task is the entry point to the entire feature.
Without it, nothing else (tracking, completing, rescheduling) is possible, so it
is the most critical, independently shippable slice.

**Independent Test**: Can be fully tested by creating one task for today (choosing
deep work vs specific time) and one task for a future day, then confirming both
appear on their intended surfaces.

**Acceptance Scenarios**:

1. **Given** the user taps "add task", **When** they choose "today", **Then** they are asked whether the task is deep-work (morning/evening) or a specific time.
2. **Given** the user chooses a future day, **When** they save, **Then** the task is stored for that day as a scheduled draft without further prompts.
3. **Given** a task is created, **When** it is saved, **Then** it has a title, an optional description, a date, a time, and a status.

---

### User Story 2 - View and complete today's tasks on the hourly timeline (Priority: P1)

The Today screen shows the current day as an hourly timeline. Deep-work tasks
appear inside morning and evening focus blocks; specific-time tasks appear as
timed cards at their exact minutes. The user can start a focus session for a
deep-work task, work through it, and mark it complete. A specific-time task may be re-timed by dragging its card to another hour on the timeline (only its time changes). A task that is not
completed is recorded as failed rather than silently lost. Each new day starts
clean: the previous day's tasks are no longer shown.

**Why this priority**: This is the core daily loop that delivers the app's primary
value (focused execution). It is independently testable and shippable alongside
Story 1.

**Independent Test**: Can be fully tested by opening the app on a new day, seeing
only today's tasks, starting a focus session on a deep-work task, and marking it
completed or failed.

**Acceptance Scenarios**:

1. **Given** a new day has started, **When** the user opens the app, **Then** only tasks dated to today are shown and yesterday's tasks are absent.
2. **Given** a deep-work task, **When** the user starts it, **Then** a focus session runs for that block.
3. **Given** a task's session ends, **When** the user confirms completion, **Then** the task is recorded as completed (and if not done, as failed).

---

### User Story 3 - Reschedule a task by dragging it to another day (Priority: P2)

In the Weekly view, the user sees tasks scheduled for upcoming days and can
**drag a task card from one day to another** to reschedule it. The change takes
effect immediately on screen and updates the task's scheduled day. Special rules
apply: dropping a task on **today** opens a quick categorization step; dropping on
the **same day** does nothing; dropping on a **past day** is not allowed.

**Why this priority**: Rescheduling greatly improves flexibility but depends on
tasks already existing (Stories 1–2). It is a high-value enhancement that can
ship after the core loop.

**Independent Test**: Can be fully tested by dragging a task from one future day
to another and confirming its day updates, plus verifying the today / same-day /
past-day rules.

**Acceptance Scenarios**:

1. **Given** a task on one day, **When** the user drags it to a different (non-past) day, **Then** the task's scheduled day becomes that day and all other details stay the same.
2. **Given** a task dragged onto today, **When** it is dropped, **Then** a categorization step appears asking deep work vs specific time.
3. **Given** a task dragged onto its current day, **When** it is dropped, **Then** nothing changes.
4. **Given** a task dragged onto a past day, **When** it is dropped, **Then** the drop is rejected.

---

### Edge Cases

- What happens at midnight? Yesterday's tasks stop appearing in the Today view (daily isolation), but they are retained in storage so historical data remains available to other features later. They are never carried over to the new day.
- What if a focus session ends and the task is not actually done? The task returns to a pending state for a break and is not auto-marked completed; only an explicit user confirmation marks it completed or failed.
- What if a user drops a task on a past day? The action is blocked to protect daily isolation.
- What if a user reschedules a task? Only the date changes — the title, description, time, and status are preserved.
- What if a user drops a task on the same day it already belongs to? No change is made and no data is rewritten.
- What if a user tries to delete a task from the day/Today view? Deletion is not permitted there; it is available only in the Weekly view.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST let users create a task with at least a title, a date, a time, and a status, with an optional description.
- **FR-002**: System MUST store all task data locally on the user's device and remain fully usable without a network connection (offline-first).
- **FR-003**: System MUST show, on the Today view, only tasks whose date equals the current day; tasks from other days MUST NOT appear and MUST NOT be carried over to the next day (strict daily isolation).
- **FR-004**: System MUST treat a task's status as exactly one of three values: `pending`, `completed`, or `failed`. No other status is permitted.
- **FR-005**: System MUST let users add work for today by choosing between the **dedicated Deep-Work Schedule** (assigning the work to a `morning` or `evening` block) or a **specific-time task** (its own `HH:mm` slot on the timeline).
- **FR-006**: System MUST let users save a task for a future day as a scheduled draft.
- **FR-007**: System MUST let users start a focus session for deep-work tasks and record the outcome as completed or failed based on explicit user confirmation.
- **FR-008**: System MUST let users reschedule a task by changing only its date to another valid (non-past) day.
- **FR-009**: System MUST update only the date when rescheduling; the title, description, time, and status MUST remain unchanged.
- **FR-010**: When a task is dropped onto the current day in the Weekly view, the system MUST prompt the user to categorize it (deep work vs specific time) before placing it.
- **FR-011**: System MUST reject any attempt to reschedule a task onto a past day.
- **FR-012**: System MUST treat a same-day drop as a no-op: no visible change and no data rewrite.
- **FR-013**: The Weekly view MUST display tasks scheduled for upcoming days and support drag-and-drop rescheduling.
- **FR-014**: The Today view MUST present the dedicated Deep-Work Schedule as distinct `morning` and `evening` focus blocks (rendered from `DeepWorkBlock` entities) and specific-time tasks as timed cards on the hourly timeline, using distinct visual treatment (morning block, evening block, specific-time card).
- **FR-015**: System MUST allow users to delete a task from the Weekly view.
- **FR-016**: System MUST NOT permit deletion of tasks from the day/Today view; deletion is restricted to the Weekly view.
- **FR-017**: System MUST support promoting a weekly scheduled draft into the daily schedule. One day before the scheduled date, a local interactive notification MUST ask the user to confirm listing the task for the next day ('Do you want to list the task tomorrow?'); accepting opens the task-addition screen (pre-seeded to the draft's date) for the user to choose the `morning`/`evening` deep-work block or set a specific `HH:mm` time, while declining leaves the draft unscheduled. The notification is delivered by the separate Notification Service (implemented out of scope), which this feature relies on as the promotion trigger.
- **FR-018**: When multiple tasks are scheduled for the same day, the system MUST send a notification for only the first task; after the user fills it in, the remaining tasks MUST be auto-assigned sequentially so the user fills in each one in turn.
- **FR-019**: System MUST allow a user to change a specific-time task's scheduled time by dragging its card to a different hour within the Today timeline; this MUST update only the `time` field and leave all other attributes unchanged.
- **FR-020**: System MUST NOT permit editing of a task's title, description, or scheduling after creation. Specific-time tasks are immutable except for the deletion rule (FR-015/FR-016) and the intra-day time change (FR-019); deep-work sessions are immutable except for the deletion rule (FR-015/FR-016) and completion (FR-007). A specific-time task's slot and a deep-work session's block membership (morning/evening) are fixed at creation.
- **FR-021**: System MUST display a friendly empty-state prompt with a visible add-task action on the Today view when there are no tasks for the day, and on the Weekly view when there are no scheduled tasks, using the glassmorphism/RTL visual language.
- **FR-022**: System MUST allow multiple tasks to share the same time on the Today timeline; when a specific-time task is dragged onto an occupied hour, the drop MUST succeed and the cards MUST stack/overlap on the timeline (no conflict blocking).

### Key Entities *(include if feature involves data)*

- **Task** (specific-time): A single unit of planned work that occupies its own slot on the Today timeline. Key attributes: a unique identifier, a title, an optional description, a date (`YYYY-MM-DD`) that determines which day it belongs to, a time (`HH:mm`) that positions its card on the timeline, and a status (`pending`, `completed`, or `failed`). The date is the daily-isolation key that decides whether the task appears in the Today view.

- **DeepWorkBlock** (dedicated work schedule): A separate, dedicated schedule for focused deep work, distinct from the per-task timeline. One block exists per `date` + `period`. Key attributes: a unique identifier, a `date` (`YYYY-MM-DD`, the daily-isolation key), a `period` (`morning` or `evening`), a `range` (`startTime`/`endTime`, `HH:mm`), and an ordered list of **DeepWorkSession** entries. Each `DeepWorkSession` has a unique identifier, a title, an optional description, and a status (`pending`, `completed`, or `failed`). Sessions have no individual timeline slot — they render inside their block. Editing a session's block membership (morning/evening) after creation is prohibited (FR-020).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can add and schedule a task in under 30 seconds.
- **SC-002**: 100% of tasks from previous days are absent from the Today view at the start of a new day, with zero tasks carried over.
- **SC-003**: Rescheduling a task updates its scheduled day immediately on screen and preserves all other task details in 100% of cases.
- **SC-004**: In a guided test session, a user can complete the core loop (add a task → see it on Today → mark it done) without errors.
- **SC-005**: Attempts to move a task to a past day are prevented in 100% of cases, and same-day drops produce zero data changes in 100% of cases.
- **SC-006**: At least 90% of first-time test users can add, view, and reschedule a task without assistance.

## Assumptions

- Tasks are personal and stored only on the user's device; this feature includes no account, cloud sync, or sharing (offline-first).
- The app presents content right-to-left for Arabic-speaking users and uses a consistent glass-style visual language.
- The **Notification / Accountability Service** and the **Statistics** page are separate features and are explicitly out of scope for this specification; they will be specified and built later.
- Although the Notification Service is implemented separately and out of scope here, this feature depends on it as the trigger that promotes a weekly scheduled draft to the daily schedule: one day before the scheduled date it delivers a proactive accept/decline prompt ('Do you want to list the task tomorrow?'), and accepting launches the day's task-creation page; for several tasks on the same day only the first prompts, then tasks are auto-assigned sequentially.
- A weekly scheduled draft is a lightweight record (at minimum a title and target date) that is completed into a full Task — either a specific-time task (with a time) or a deep-work session assigned to a `morning`/`evening` block — with status defaulting to `pending`, upon promotion; it is not required to satisfy FR-001 until it is promoted into the daily schedule.
- Deep-work sessions use a 25-minute focus / 5-minute break pattern by default.
- This feature owns the **Today** and **Weekly** surfaces; the third app tab (Statistics) belongs to a different feature.
- All underlying data is retained locally so that future features (e.g., Statistics) can read historical task records.
