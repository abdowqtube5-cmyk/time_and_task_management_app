---

description: "Task list for the Task Management feature (001-task-management)"

---

# Tasks: Task Management

**Input**: Design documents from `/specs/001-task-management/` (plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md)

**Constitution**: `.specify/memory/constitution.md` (v1.0.0) — governing authority. Principles I–IX are binding.

**Tests**: Per constitution §Development Workflow, every UseCase and Repository contract MUST have a unit test (`flutter test`, pure-Dart domain). Tests below are therefore mandatory (not optional) and are placed in `test/unit/`.

**Organization**: Tasks are grouped by user story (US1, US2, US3) so each story is independently implementable and testable.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Can run in parallel (different files, no dependencies on incomplete tasks)
- **[Story]**: User story this task belongs to (US1, US2, US3). Setup/Foundational/Polish phases have no story label
- Every task references an exact file path from the plan.md structure

## Path Conventions (from plan.md)

```text
lib/
├── main.dart
├── app/{pages/,bindings/,routes/}
├── core/{di/,theme/,widgets/}
└── features/task/
    ├── domain/{entities/,repositories/,usecases/}
    ├── data/{models/,datasources/,repositories/}
    └── presentation/{bindings/,controllers/,pages/,widgets/}
test/{unit/,widget/,integration/}
```

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure for the Flutter/Dart feature.

- [X] T001 Add runtime deps (`get`, `hive`, `hive_flutter`) and dev deps (`hive_generator`, `build_runner`) to `pubspec.yaml` (research Decision 8) and run `flutter pub get`
- [X] T002 [P] Create feature-based Clean Architecture directory structure under `lib/` per plan.md (`lib/app`, `lib/core`, `lib/features/task/{domain,data,presentation}` with subfolders)
- [X] T003 [P] Configure `analysis_options.yaml` with custom lint rules forbidding `.obs`/`Obx`/`GetX<T>` and `Navigator.push` (constitution Principles III, IV)

**Checkpoint**: Dependencies declared, folders exist, lints enforce GetX-only/GetBuilder-only rules.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Pure-Dart domain, Hive storage, DI, routing, glass/RTL UI, and the 3-tab app shell. MUST complete before ANY user story.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [X] T004 Create `TaskStatus` enum (`pending`/`completed`/`failed`) in `lib/features/task/domain/entities/task_status.dart` (FR-004)
- [X] T005 [P] Create `TaskEntity` in `lib/features/task/domain/entities/task_entity.dart` (id, title, description?, date `YYYY-MM-DD`, time `HH:mm`, status; constitution schema)
- [X] T006 [P] Create `WeeklyDraftEntity` in `lib/features/task/domain/entities/weekly_draft_entity.dart` (id, title, targetDate `YYYY-MM-DD`, createdAt ISO-8601)
- [X] T007 [P] Define `TaskRepository` interface in `lib/features/task/domain/repositories/task_repository.dart` (addTask, getTodayTasks, getTasksByDate, rescheduleTask, retimeTask, completeTask, deleteTask)
- [X] T008 [P] Define `WeeklyDraftRepository` interface in `lib/features/task/domain/repositories/weekly_draft_repository.dart` (saveDraft, getWeeklyItems, getDraftsForDate, promoteDraft, deleteDraft)
- [X] T009 [P] Create `TaskModel` (`@HiveType`, maps 1:1 to `TaskEntity`) in `lib/features/task/data/models/task_model.dart`
- [X] T010 [P] Create `WeeklyDraftModel` (`@HiveType`, maps 1:1 to `WeeklyDraftEntity`) in `lib/features/task/data/models/weekly_draft_model.dart`
- [X] T011 Add `part '*.g.dart'` directives to models and run `flutter pub run build_runner build --delete-conflicting-outputs` to generate Hive type adapters
- [X] T012 Implement `HiveTaskDatasource` applying the internal daily-isolation filter (`date == today`) and `getTasksByDate` in `lib/features/task/data/datasources/hive_task_datasource.dart` (Principle VII, FR-003)
- [X] T013 [P] Implement `TaskRepositoryImpl` in `lib/features/task/data/repositories/task_repository_impl.dart` (add/getToday/getByDate/reschedule/retime/complete/delete over Hive)
- [X] T014 [P] Implement `WeeklyDraftRepositoryImpl` in `lib/features/task/data/repositories/weekly_draft_repository_impl.dart` (save/getWeeklyItems/getDraftsForDate/promote/delete)
- [X] T015 [P] Create glassmorphism + RTL theme tokens in `lib/core/theme/app_theme.dart` (`ClipRRect` + `BackdropFilter(blur:10)`, semi-transparent borders, RTL default) (Principle VIII)
- [X] T016 [P] Create `GlassContainer` and `AppScaffold` core widgets in `lib/core/widgets/glass_container.dart` and `lib/core/widgets/app_scaffold.dart` (Principle VIII)
- [X] T017 Create DI module registering datasource, repositories, and models via `Get.lazyPut`/`Get.put` in `lib/core/di/injection.dart` (Principle V, no empty placeholders)
- [X] T018 Create app shell with 3 tabs (Today, Weekly, Statistics placeholder) + global bindings in `lib/app/pages/app_shell.dart` and `lib/app/bindings/app_binding.dart`
- [X] T019 Create GetX named routes (`AppPages`) per `contracts/navigation.md` in `lib/app/routes/app_routes.dart` (`/today`, `/weekly`, `/task/add`, `/task/add?draftId=`, `/focus-session?taskId=`)
- [X] T020 Wire `lib/main.dart`: init Hive boxes, register DI/bindings, `GetMaterialApp` with routes, RTL locale (Principle IV/VII)
- [X] T021 [P] Unit test `TaskRepositoryImpl` contract in `test/unit/repositories/task_repository_impl_test.dart` (daily isolation, add/get/reschedule/retime/complete/delete)
- [X] T022 [P] Unit test `WeeklyDraftRepositoryImpl` contract in `test/unit/repositories/weekly_draft_repository_impl_test.dart` (save/getWeeklyItems/getDraftsForDate/promote/delete)

**Checkpoint**: Foundation ready — entities, Hive storage, DI, routing, glass/RTL UI, and app shell are wired. User story implementation can now begin.

---

## Phase 3: User Story 1 — Add and schedule a task (Priority: P1) 🎯 MVP

**Goal**: User creates a today task (deep-work morning/evening OR specific time) or saves a future scheduled draft; expose the promotion entry route for the separate Notification Service (FR-001, FR-005, FR-006, FR-017/18).

**Independent Test**: From Today tab tap + → choose "today" → deep-work (morning) → save → appears in the morning block (FR-005, SC-001). Choose "another day" → save → stored as a scheduled draft visible in Weekly (FR-006). Promotion: hit `/task/add?draftId=<id>` → screen pre-seeded with the draft's title/date (FR-017/18).

### Tests for User Story 1 (mandatory per constitution) ⚠️

> NOTE: Write these tests FIRST, ensure they FAIL before implementation.

- [X] T023 [P] [US1] Unit test `AddTaskUseCase` in `test/unit/usecases/add_task_use_case_test.dart` (creates pending Task with all required fields)
- [X] T024 [P] [US1] Unit test `SaveDraftUseCase` in `test/unit/usecases/save_draft_use_case_test.dart` (creates lightweight WeeklyDraft, no time/status)

### Implementation for User Story 1

- [X] T025 [P] [US1] Implement `AddTaskUseCase` in `lib/features/task/domain/usecases/add_task.dart`
- [X] T026 [P] [US1] Implement `SaveDraftUseCase` in `lib/features/task/domain/usecases/save_draft.dart`
- [X] T027 [P] [US1] Implement `PromoteDraftUseCase` in `lib/features/task/domain/usecases/promote_draft.dart` (resolves draft + navigates to `/task/add?draftId=`, Principle IX — never writes DB directly)
- [X] T028 [US1] Implement `TaskAddController` (`GetxController` with `onInit`/`onReady`/`onClose`, `GetBuilder` `update()`) in `lib/features/task/presentation/controllers/task_add_controller.dart`
- [X] T029 [US1] Implement `TaskAddPage` UI (today/other-day choice; deep-work morning/evening vs specific-time) in `lib/features/task/presentation/pages/task_add_page.dart`
- [X] T030 [US1] Wire promotion route handling: `TaskAddPage` reads `draftId` query param, pre-seeds title/date, and chains remaining drafts for that date via `getDraftsForDate` (FR-017/18, `contracts/notification-integration.md`)

**Checkpoint**: User Story 1 fully functional and independently testable (today task + scheduled draft + promotion entry).

---

## Phase 4: User Story 2 — View and complete today's tasks on the hourly timeline (Priority: P1)

**Goal**: Today view shows an hourly timeline; deep-work tasks in morning/evening blocks, specific-time tasks as timed cards; start a focus session, complete/fail; re-time by dragging; strict daily isolation (FR-003, FR-007, FR-014, FR-019, FR-022).

**Independent Test**: Open app on a new day → only today's tasks shown, yesterday absent (SC-002). Start a focus session on a deep-work task → confirm → `status` becomes `completed`/`failed` (FR-007). Drag a specific-time card to another hour → only `time` changes (FR-019); overlapping cards stack (FR-022).

### Tests for User Story 2 (mandatory per constitution) ⚠️

- [X] T031 [P] [US2] Unit test `GetTodayTasksUseCase` (daily isolation) in `test/unit/usecases/get_today_tasks_use_case_test.dart`
- [X] T032 [P] [US2] Unit test `CompleteTaskUseCase` in `test/unit/usecases/complete_task_use_case_test.dart` (explicit completed/failed only)
- [X] T033 [P] [US2] Unit test `RetimeTaskUseCase` (time-only change, other fields unchanged) in `test/unit/usecases/retime_task_use_case_test.dart`

### Implementation for User Story 2

- [X] T034 [P] [US2] Implement `GetTodayTasksUseCase` in `lib/features/task/domain/usecases/get_today_tasks.dart`
- [X] T035 [P] [US2] Implement `CompleteTaskUseCase` in `lib/features/task/domain/usecases/complete_task.dart`
- [X] T036 [P] [US2] Implement `RetimeTaskUseCase` in `lib/features/task/domain/usecases/retime_task.dart`
- [X] T037 [US2] Implement `TodayController` (`GetBuilder`, loads today tasks via daily-isolation) in `lib/features/task/presentation/controllers/today_controller.dart`
- [X] T038 [US2] Implement `HourlyTimeline`, `DeepWorkBlock`, `TaskCard` widgets in `lib/features/task/presentation/widgets/` (hourly_timeline.dart, deep_work_block.dart, task_card.dart; color semantics green/purple/orange)
- [X] T039 [US2] Implement `TodayPage` (timeline + empty state) in `lib/features/task/presentation/pages/today_page.dart`
- [X] T040 [US2] Implement `FocusSessionController` (25/5 `Timer`, disposed in `onClose()`) in `lib/features/task/presentation/controllers/focus_session_controller.dart` (Principle VI, research Decision 7)
- [X] T041 [US2] Implement `FocusSessionPage` (explicit completion/fail confirmation) in `lib/features/task/presentation/pages/focus_session_page.dart`
- [X] T042 [US2] Implement `EmptyState` widget for Today in `lib/features/task/presentation/widgets/empty_state.dart` (FR-021, glassmorphism/RTL)

**Checkpoint**: User Stories 1 AND 2 independently functional and testable.

---

## Phase 5: User Story 3 — Reschedule a task by dragging it to another day (Priority: P2)

**Goal**: Weekly view lists drafts + future tasks; drag a card day→day to reschedule (date only); today-drop categorization; same-day no-op; past-day rejected; delete weekly-only (FR-008, FR-009, FR-011, FR-012, FR-013, FR-015, FR-016).

**Independent Test**: Weekly tab → drag a card day→day → `date` updates, other fields unchanged (FR-008/09, SC-003). Drop on a past day rejected (FR-011, SC-005). Same-day drop is a no-op (FR-012). Delete removes the item (FR-015/16).

### Tests for User Story 3 (mandatory per constitution) ⚠️

- [X] T043 [P] [US3] Unit test `RescheduleTaskUseCase` (date-only, rejects past day) in `test/unit/usecases/reschedule_task_use_case_test.dart`
- [X] T044 [P] [US3] Unit test `DeleteTaskUseCase`/`DeleteDraftUseCase` in `test/unit/usecases/delete_task_use_case_test.dart` (weekly-only; Today delete forbidden)
- [X] T045 [P] [US3] Unit test `GetWeeklyItemsUseCase` in `test/unit/usecases/get_weekly_items_use_case_test.dart` (drafts + future tasks)

### Implementation for User Story 3

- [X] T046 [P] [US3] Implement `RescheduleTaskUseCase` (date-only; past-day rejected; FR-008/09/11) in `lib/features/task/domain/usecases/reschedule_task.dart`
- [X] T047 [P] [US3] Implement `DeleteTaskUseCase` + `DeleteDraftUseCase` in `lib/features/task/domain/usecases/delete_task.dart` and `delete_draft.dart` (weekly-only, FR-015/16)
- [X] T048 [P] [US3] Implement `GetWeeklyItemsUseCase` (drafts + future tasks) in `lib/features/task/domain/usecases/get_weekly_items.dart`
- [X] T049 [US3] Implement `WeeklyController` (`GetBuilder`, load weekly items, drag handlers) in `lib/features/task/presentation/controllers/weekly_controller.dart`
- [X] T050 [US3] Implement `WeeklyGrid` widget + drag-and-drop handlers (`Draggable`/`DragTarget` day→day) in `lib/features/task/presentation/widgets/weekly_grid.dart` (research Decision 6)
- [X] T051 [US3] Implement `WeeklyPage` (weekly grid, today-drop categorization dialog, delete action, empty state) in `lib/features/task/presentation/pages/weekly_page.dart` (FR-010, FR-021)

**Checkpoint**: All user stories independently functional and testable.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Cross-cutting verification and cleanup affecting all stories.

- [X] T052 [P] Run `flutter pub run build_runner build --delete-conflicting-outputs` + `flutter analyze`; confirm zero `.obs`/`Obx`/`GetX<T>` and GetX routing only (Principles III, IV)
- [X] T053 [P] Audit all `GetxController`s for `onInit`/`onReady`/`onClose`; verify `onClose()` disposes `Timer`, `TextEditingController`, Hive boxes (Principle VI)
- [X] T054 [P] Verify strict daily isolation + offline-first: no network calls, Data layer applies `date == today` internally (Principle VII)
- [X] T055 Run the full `quickstart.md` validation (9 scenarios) end-to-end on iOS/Android
- [X] T056 [P] Update `README.md` to reference this constitution + feature (constitution TODO(README))
- [X] T057 Final `flutter test` run (unit + widget + integration) green; re-run Constitution Check gates from plan.md

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately.
- **Foundational (Phase 2)**: Depends on Setup — BLOCKS all user stories.
- **User Stories (Phase 3–5)**: All depend on Foundational completion. US1 (P1) and US2 (P1) may run in parallel; US3 (P2) may also run in parallel (it only needs the repository interfaces/impls from Foundational, not the other stories).
- **Polish (Phase 6)**: Depends on all desired user stories being complete.

### User Story Dependencies

- **US1 (P1)**: After Foundational — no dependency on other stories.
- **US2 (P1)**: After Foundational — no dependency on other stories; shares `TaskRepository`/`TaskEntity` from Foundational.
- **US3 (P2)**: After Foundational — uses `WeeklyDraftRepository`/`TaskRepository` from Foundational; independently testable.

### Within Each User Story

- Tests MUST be written and FAIL before implementation (constitution unit-test mandate).
- Entities/Models (Foundational) before UseCases.
- UseCases before Controllers/Pages.
- Core implementation before integration/Polish.
- Story complete before the next priority checkpoint.

### Parallel Opportunities

- All Setup tasks marked [P] can run in parallel.
- All Foundational tasks marked [P] can run in parallel within Phase 2 (after their prerequisite non-[P] tasks).
- Once Foundational completes, US1, US2, US3 can start in parallel (different files, separate controllers/pages).
- Within a story, UseCases marked [P] and their tests marked [P] can run in parallel.
- Different user stories can be worked on in parallel by different developers.

### Parallel Example: User Story 1

```bash
# Launch all US1 usecase unit tests together (after Foundational + usecases):
Task: "Unit test AddTaskUseCase in test/unit/usecases/add_task_use_case_test.dart"
Task: "Unit test SaveDraftUseCase in test/unit/usecases/save_draft_use_case_test.dart"

# Launch all US1 usecases together (independent pure-Dart files):
Task: "Implement AddTaskUseCase in lib/features/task/domain/usecases/add_task.dart"
Task: "Implement SaveDraftUseCase in lib/features/task/domain/usecases/save_draft.dart"
Task: "Implement PromoteDraftUseCase in lib/features/task/domain/usecases/promote_draft.dart"
```

### Parallel Example: User Stories 2 & 3 together (after Foundational)

```bash
# Developer A — US2 usecases (parallel):
Task: "Implement GetTodayTasksUseCase in lib/features/task/domain/usecases/get_today_tasks.dart"
Task: "Implement CompleteTaskUseCase in lib/features/task/domain/usecases/complete_task.dart"
Task: "Implement RetimeTaskUseCase in lib/features/task/domain/usecases/retime_task.dart"

# Developer B — US3 usecases (parallel):
Task: "Implement RescheduleTaskUseCase in lib/features/task/domain/usecases/reschedule_task.dart"
Task: "Implement DeleteTaskUseCase + DeleteDraftUseCase"
Task: "Implement GetWeeklyItemsUseCase in lib/features/task/domain/usecases/get_weekly_items.dart"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup.
2. Complete Phase 2: Foundational (CRITICAL — blocks all stories).
3. Complete Phase 3: User Story 1 (add today task + scheduled draft + promotion entry).
4. **STOP and VALIDATE**: `flutter test` (domain unit tests green), `flutter analyze` clean, manually add a today task.
5. Demo MVP if ready.

### Incremental Delivery

1. Setup + Foundational → foundation ready.
2. Add US1 → test independently → MVP.
3. Add US2 → test independently (Today timeline + focus/complete/retime).
4. Add US3 → test independently (Weekly drag reschedule + delete).
5. Phase 6 Polish → full `quickstart.md` validation.
6. Each story adds value without breaking previous stories.

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together.
2. Once Foundational is done:
   - Developer A: User Story 1
   - Developer B: User Story 2
   - Developer C: User Story 3
3. Stories complete and integrate independently; Polish phase run collectively.

---

## Notes

- [P] tasks = different files, no dependencies on incomplete tasks.
- [Story] label maps task to US1/US2/US3 for traceability.
- Every UseCase and Repository contract has a mandatory unit test per constitution (placed in `test/unit/`).
- Promotion (FR-017/18) is driven by the separate Notification Service; this feature only exposes `PromoteDraftUseCase` + `/task/add?draftId=` route + `getDraftsForDate` (Principle IX).
- No reactive programming (`.obs`/`Obx`/`GetX<T>`), GetX `GetBuilder`+`update()` only (Principle III).
- Navigation GetX-only (`Get.to`/`Get.off`/`Get.back`/`Get.dialog`/`Get.bottomSheet`) (Principle IV).
- Commit after each task or logical group; stop at any checkpoint to validate a story independently.
