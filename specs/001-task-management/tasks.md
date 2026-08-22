p# Tasks: Task Management

**Input**: Design documents from `/specs/001-task-management/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: Domain unit tests for every UseCase and repository contract are included per the project constitution (`.specify/memory/constitution.md`, Section "Development Workflow & Quality Gates" — "Every UseCase and Repository contract MUST have unit tests... tests MUST run via `flutter test`"). quickstart.md scenario 1 also depends on them.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story. Architecture follows feature-based Clean Architecture (Domain / Data / Presentation) with GetX (GetBuilder-only), Hive offline storage, and glassmorphism + RTL UI.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Parallel-safe — touches a different file from its siblings and can be executed by a separate developer **once its stated `depends on` prerequisites are met**. A `[P]` task still honors its dependency notes before it runs.
- **[Story]**: Which user story this task belongs to (US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

Mobile (Flutter) per plan.md:
- Domain (pure Dart): `lib/features/task/domain/`
- Data (Hive): `lib/features/task/data/`
- Presentation (GetX): `lib/features/task/presentation/`
- Cross-cutting: `lib/core/`, `lib/app/`
- Tests: `test/unit/`, `test/widget/`, `test/integration/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [ ] T001 Create feature-based project directory structure per plan.md: `lib/features/task/{domain/{entities,repositories,usecases}, data/{models,datasources,repositories}, presentation/{bindings,controllers,pages,widgets}}`, `lib/core/{di,theme,widgets}`, `lib/app/{pages,bindings}`, and `test/{unit,widget,integration}`.
- [ ] T002 [P] Add dependencies to `pubspec.yaml`: runtime `get`, `hive`, `hive_flutter`; dev `hive_generator`, `build_runner`. Run `flutter pub get`.
- [ ] T003 [P] Create `lib/core/theme/` glassmorphism + RTL theme tokens and `lib/core/widgets/glass_container.dart` (`ClipRRect` + `BackdropFilter(blur: 10)`) per Principle VIII.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [ ] T004 [P] Define domain entities `TaskStatus` (enum), `TaskEntity` (specific-time), `WeeklyDraftEntity`, and the dedicated deep-work schedule entities `BlockPeriod` (enum: `morning`/`evening`), `DeepWorkSession`, `DeepWorkBlockEntity` (date + period + range + sessions) in `lib/features/task/domain/entities/` (pure Dart, Principle II).
- [ ] T005 [P] Define repository interfaces `TaskRepository`, `WeeklyDraftRepository`, and `DeepWorkScheduleRepository` (getBlocksForDate, addSession, completeSession, deleteSession) in `lib/features/task/domain/repositories/` (Principle II).
- [ ] T006 [P] Define Hive models `TaskModel` + `WeeklyDraftModel` + `DeepWorkBlockModel`/`DeepWorkSessionModel`/`BlockPeriod` (`@HiveType`) in `lib/features/task/data/models/` and generate adapters via `flutter pub run build_runner build --delete-conflicting-outputs` (depends on T004).
- [ ] T007 [P] Implement `HiveTaskDataSource` (specific-time tasks) and `HiveDeepWorkBlockDataSource` (deep-work blocks), both applying the daily-isolation filter `date == today` internally, in `lib/features/task/data/datasources/` (Principle VII; depends on T005, T006).
- [ ] T008 [P] Implement repository impls `TaskRepositoryImpl` + `WeeklyDraftRepositoryImpl` + `DeepWorkScheduleRepositoryImpl` in `lib/features/task/data/repositories/` (depends on T005, T006, T007).
- [ ] T009 [P] Create `TaskBinding` registering repositories (`TaskRepository`, `WeeklyDraftRepository`, `DeepWorkScheduleRepository`) + datasources via `Get.lazyPut`/`Get.put` in `lib/features/task/presentation/bindings/task_binding.dart` (Principle V; depends on T008).
- [ ] T010 [P] Create app shell with 3-tab bottom nav (Today, Weekly, Statistics placeholder) and GetX route table `AppPages` (`/today`, `/weekly`, `/task/add`, `/focus-session`) in `lib/app/` (Principle IV).
- [ ] T011 [P] Unit tests for domain entities (validation, incl. `DeepWorkBlockEntity`/`BlockPeriod`) and repository contracts (fakes, incl. `DeepWorkScheduleRepository`) in `test/unit/` (constitution mandate; depends on T004, T005).

**Checkpoint**: Foundation ready — user story implementation can now begin.

---

## Phase 3: User Story 1 - Add and schedule a task (Priority: P1) 🎯 MVP

**Goal**: User can create a task for today (deep-work block: morning/evening, or specific time) or schedule a lightweight weekly draft for a future day; the promotion flow (notification accept) opens task-add pre-seeded to fill time + type.

**Independent Test**: Create one task for today (choosing deep work vs specific time) and one future draft; confirm both appear on their intended surfaces. Simulate promotion accept → task-add pre-seeded with the draft's date → fill time + type → Task created for that day (FR-001, FR-005, FR-006, FR-017, FR-018).

### Implementation for User Story 1

- [ ] T012 [US1] Implement `AddTaskUseCase` + `SaveDraftUseCase` in `lib/features/task/domain/usecases/` (depends on T004, T005).
- [ ] T013 [US1] Implement `PromoteDraftUseCase` (resolves draft, navigates to `/task/add?draftId=`) in `lib/features/task/domain/usecases/` (Principle IX; depends on T005).
- [ ] T014 [US1] Implement `TaskAddBinding` registering `AddTaskUseCase`, `SaveDraftUseCase`, `PromoteDraftUseCase`, `TaskAddController` in `lib/features/task/presentation/bindings/` (depends on T009, T012, T013).
- [ ] T015 [US1] Implement `TaskAddController` (GetBuilder; today-vs-other-day choice, **assign to `morning`/`evening` deep-work block vs create a specific-time task**, pre-seed from `date`/`draftId`) in `lib/features/task/presentation/controllers/task_add_controller.dart` (depends on T014). Implements FR-018 sequential chaining: after a draft is promoted, auto-load the next unscheduled draft for that date via `WeeklyDraftRepository.getDraftsForDate(targetDate)` and chain the task-add flow until none remain.
- [ ] T016 [US1] Implement `TaskAddPage` UI (glassmorphism, RTL, choice flow: deep-work block [morning/evening] vs specific-time with time picker, draft pre-seed) in `lib/features/task/presentation/pages/task_add_page.dart` (depends on T015, T003).
- [ ] T017 [US1] Wire `/task/add` route (`TaskAddBinding` + `TaskAddPage`) into `AppPages` in `lib/app/` (depends on T010, T016, T014).
- [ ] T018 [US1] Unit tests for `AddTaskUseCase`, `SaveDraftUseCase`, `PromoteDraftUseCase`, `AddDeepWorkSessionUseCase`, and FR-018 chaining behavior (only the first draft promotes, remaining chain via `getDraftsForDate`) in `test/unit/` (constitution mandate; depends on T012, T013, T015).

**Checkpoint**: User Story 1 should be fully functional and testable independently.

---

## Phase 4: User Story 2 - View and complete today's tasks on the hourly timeline (Priority: P1)

**Goal**: Today view shows the hourly timeline with deep-work blocks (morning/evening) and specific-time cards; user starts a focus session and marks complete/fail; a specific-time task can be re-timed by dragging to another hour; overlapping tasks stack; empty state shown when no tasks.

**Independent Test**: Open app on a new day → only today's tasks shown; start a focus session on a deep-work task → confirm complete/fail; drag a specific-time card to another hour → only `time` changes (FR-019); overlapping cards stack (FR-022); empty Today shows friendly prompt (FR-021). (FR-002, FR-003, FR-004, FR-007, FR-014)

### Implementation for User Story 2

- [ ] T019 [US2] Implement `GetTodayTasksUseCase` (applies `date == today` filter, specific-time tasks) + `CompleteTaskUseCase` + `GetDeepWorkBlocksUseCase` (applies `date == today`, renders the dedicated schedule) + `CompleteDeepWorkSessionUseCase` in `lib/features/task/domain/usecases/` (depends on T004, T005).
- [ ] T020 [US2] Implement `RetimeTaskUseCase` (updates `time` only, FR-019) in `lib/features/task/domain/usecases/` (depends on T004, T005).
- [ ] T021 [US2] Implement `TodayBinding` registering `GetTodayTasksUseCase`, `CompleteTaskUseCase`, `RetimeTaskUseCase`, `GetDeepWorkBlocksUseCase`, `CompleteDeepWorkSessionUseCase`, `TodayController`, `DeepWorkScheduleController`, `FocusSessionController` in `lib/features/task/presentation/bindings/` (depends on T009, T019, T020).
- [ ] T022 [US2] Implement `TodayController` (GetBuilder; holds today specific-time tasks; retime drag handler) + `DeepWorkScheduleController` (GetBuilder; holds `DeepWorkBlock` entities for today) + `FocusSessionController` (25/5 `Timer` operating on a `DeepWorkSession`, `onClose` disposes `Timer`, explicit complete/fail confirm) in `lib/features/task/presentation/controllers/` (Principle VI; depends on T021, T019).
- [ ] T023 [US2] Implement `TodayPage` + `FocusSessionPage` UI: `HourlyTimeline` widget (specific-time cards), `DeepWorkBlock` (rendered from `DeepWorkBlockEntity`, morning/evening, holds `DeepWorkSession`s), `TaskCard` (specific-time, draggable hour→hour, stacks on overlap per FR-022), `EmptyState` (FR-021) in `lib/features/task/presentation/pages/` and widgets (depends on T022, T003, T020).
- [ ] T024 [US2] Wire `/today` + `/focus-session` routes (`TodayBinding` — which already registers `FocusSessionController` per T021 — + pages) into `AppPages` in `lib/app/` (depends on T010, T023, T021).
- [ ] T025 [US2] Unit tests for `GetTodayTasksUseCase`, `CompleteTaskUseCase`, `RetimeTaskUseCase`, `GetDeepWorkBlocksUseCase`, `CompleteDeepWorkSessionUseCase` in `test/unit/` (constitution mandate; depends on T019, T020).

**Checkpoint**: User Stories 1 AND 2 (the core daily loop) should both work independently.

---

## Phase 5: User Story 3 - Reschedule a task by dragging it to another day (Priority: P2)

**Goal**: Weekly view shows drafts + future tasks and supports drag-and-drop reschedule (date only), with today-drop categorization, past-day rejection, same-day no-op; deletion is allowed only from the Weekly view; weekly empty state.

**Independent Test**: Drag a task day→day → `date` updates, other fields unchanged (FR-009, SC-003); drop on past day rejected (FR-011, SC-005); same-day no-op (FR-012); delete in Weekly works, Today delete blocked (FR-015/16); weekly empty state (FR-021). (FR-008, FR-010, FR-013)

### Implementation for User Story 3

- [ ] T026 [US3] Implement `GetWeeklyItemsUseCase` (drafts + future tasks + future deep-work blocks) + `RescheduleTaskUseCase` (date only, FR-009) + `DeleteTaskUseCase`/`DeleteDraftUseCase` + `DeleteDeepWorkSessionUseCase` (weekly-only, FR-015/16) in `lib/features/task/domain/usecases/` (depends on T004, T005).
- [ ] T027 [US3] Implement `WeeklyBinding` registering above usecases + `WeeklyController` in `lib/features/task/presentation/bindings/` (depends on T009, T026).
- [ ] T028 [US3] Implement `WeeklyController` (GetBuilder; drag day→day handlers, categorize-on-today-drop FR-010, past-day reject FR-011, same-day no-op FR-012, delete weekly-only FR-015/16 for tasks, drafts, and deep-work sessions) in `lib/features/task/presentation/controllers/weekly_controller.dart` (depends on T027, T026).
- [ ] T029 [US3] Implement `WeeklyPage` UI: `WeeklyGrid` (days), draggable task cards (`Draggable`/`DragTarget` day→day), categorization bottom sheet (FR-010), delete affordance (weekly only), `EmptyState` (FR-021) in `lib/features/task/presentation/pages/weekly_page.dart` and widgets (depends on T028, T003, T026).
- [ ] T030 [US3] Wire `/weekly` route (`WeeklyBinding` + `WeeklyPage`) into `AppPages` in `lib/app/` (depends on T010, T029, T027).
- [ ] T031 [US3] Unit tests for `GetWeeklyItemsUseCase`, `RescheduleTaskUseCase`, `DeleteTaskUseCase`, `DeleteDeepWorkSessionUseCase` in `test/unit/` (constitution mandate; depends on T026).

**Checkpoint**: All user stories should now be independently functional.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T032 [P] Run `flutter analyze`; verify no `.obs`/`Obx`, GetX routing only, `onClose` disposes resources (constitution gates).
- [ ] T033 [P] Run `quickstart.md` validation scenarios (flutter test test/unit + manual on device). Explicitly verify **SC-001** (add + schedule a task in < 30 s, quickstart scenario 2) and the plan **Performance Goals** (UI interactions < 100 ms, Today timeline 60 fps) via manual timing/benchmark; record results in the PR.
- [ ] T034 [P] Update `README.md` to reference the constitution + feature (constitution `TODO(README)`).
- [ ] T035 [P] Integration check: daily-isolation + midnight rollover + offline-first (no network) via `test/integration/` or manual.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion — BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories proceed in priority order (US1 → US2 → US3); US2 may follow US1 closely since both are P1 (core loop)
- **Polish (Phase 6)**: Depends on all desired user stories being complete

### User Story Dependencies

- **US1 (P1)**: After Foundational — no dependencies on other stories
- **US2 (P1)**: After Foundational — independently testable; pairs with US1 for the core loop
- **US3 (P2)**: After Foundational — independently testable; depends only on shared entities/repos

### Within Each User Story

- Domain entities/repos (Foundational) before usecases
- UseCases before bindings/controllers
- Controllers before pages
- Page route wiring after page + binding exist
- Unit tests written alongside usecases (constitution mandate)

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel
- All Foundational tasks marked [P] can run in parallel (T004–T011)
- Once Foundational completes, US1/US2/US3 can each be worked by a different developer
- Models/usecases within a story are independent files and can be parallelized
- Polish tasks T032–T035 are all [P]

---

## Parallel Example: User Story 1

```bash
# Launch foundational entities + interfaces together:
Task: "Define domain entities TaskStatus, TaskEntity, WeeklyDraftEntity in lib/features/task/domain/entities/"
Task: "Define repository interfaces TaskRepository and WeeklyDraftRepository in lib/features/task/domain/repositories/"

# Launch US1 usecases together:
Task: "Implement AddTaskUseCase + SaveDraftUseCase in lib/features/task/domain/usecases/"
Task: "Implement PromoteDraftUseCase in lib/features/task/domain/usecases/"
```

---

## Implementation Strategy

### MVP First (User Story 1 + User Story 2)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL — blocks all stories)
3. Complete Phase 3: User Story 1 (add + schedule)
4. Complete Phase 4: User Story 2 (today timeline + complete/fail) — both P1 form the core loop
5. **STOP and VALIDATE**: Test the core loop independently (add → see on Today → mark done)
6. Demo if ready

### Incremental Delivery

1. Setup + Foundational → foundation ready
2. Add US1 → test independently → demo (create + schedule)
3. Add US2 → test independently → demo (core daily loop MVP!)
4. Add US3 → test independently → demo (reschedule + delete)
5. Polish → analyze + quickstart validation

### Parallel Team Strategy

With multiple developers:
1. Team completes Setup + Foundational together
2. Once Foundational is done: Developer A → US1, Developer B → US2, Developer C → US3
3. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- Domain unit tests are mandatory per the constitution and run via `flutter test`
- Commit after each task or logical group
- Stop at any checkpoint to validate a story independently
- Avoid: vague tasks, same-file conflicts, cross-story dependencies that break independence
