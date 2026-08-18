# Quickstart & Validation Guide

End-to-end validation for the Task Management feature. Implementation details
belong in `tasks.md` and the implementation phase; this guide proves the feature
works. See [data-model.md](./data-model.md) and
[contracts/](./contracts/) for structure and interfaces.

## Prerequisites

- Flutter SDK (Dart 3.11.5).
- Add runtime deps `get`, `hive`, `hive_flutter` and dev deps `hive_generator`,
  `build_runner` to `pubspec.yaml` (research Decision 8).
- Generate Hive adapters: `flutter pub run build_runner build --delete-conflicting-outputs`.

## Setup commands

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze      # expect clean; no .obs/Obx usage; GetX routing only
flutter test         # domain unit tests (mandatory per constitution)
flutter run          # manual end-to-end on iOS/Android
```

## Validation scenarios

1. **Domain unit tests** — `flutter test test/unit` covers every UseCase and
   repository contract. Expect green. (Constitution gate.)
2. **Add today task** — Today tab → tap + → choose *today* → deep-work (morning) →
   save → appears in the morning block. (FR-005, SC-001)
3. **Daily isolation** — advance device date to next day → only today's tasks
   show; yesterday absent. (FR-003, SC-002)
4. **Complete / fail** — start a focus session on a deep-work task → confirm →
   `status` becomes `completed` / `failed`. (FR-007)
5. **Weekly reschedule** — Weekly tab → drag a card day→day → `date` updates, other
   fields unchanged (FR-008/09, SC-003); drop on a past day rejected (FR-011,
   SC-005); same-day drop is a no-op (FR-012).
6. **Intra-day re-time** — Today → drag a specific-time card to another hour →
   only `time` changes (FR-019); overlapping cards stack (FR-022).
7. **Delete (weekly only)** — Weekly → delete a scheduled item → removed; Today
   delete is blocked (FR-015/16).
8. **Promotion (contract)** — with a draft for tomorrow, simulate notification
   *accept* → task-add pre-seeded with the date → fill `time` + type → `Task`
   created for that day (FR-017/18). Notification UI is implemented by the
   separate service; validate the route / `PromoteDraftUseCase` here.
9. **Empty state** — clear tasks → Today / Weekly show a friendly prompt with a
   visible add action (FR-021).

## Expected outcome

All nine scenarios pass; `flutter analyze` is clean; controllers dispose timers in
`onClose()`; navigation is GetX-only. The feature is ready to proceed to
`/speckit.tasks`.
