# Navigation Contract (GetX)

All navigation uses GetX exclusively (constitution Principle IV): `Get.to`,
`Get.off`, `Get.back`, `Get.dialog`, `Get.bottomSheet`. No `Navigator.push`.

## Named routes

| Route | Screen | Notes |
|-------|--------|-------|
| `/today` | `TodayPage` | Hourly timeline; applies daily-isolation filter |
| `/weekly` | `WeeklyPage` | Drag-to-reschedule; shows drafts + future tasks |
| `/task/add` | `TaskAddPage` | No args → "today or other day" choice. Optional arg `date` (YYYY-MM-DD) pre-seeds the scheduled day |
| `/task/add?draftId=<id>` | `TaskAddPage` | Promotion entry: loads the `WeeklyDraft` (title + `targetDate`), user fills `time` + type |
| `/focus-session?taskId=<id>` | `FocusSessionPage` | Runs 25/5 `Timer`; explicit completion confirm |

## Tab shell

`AppPages` bottom navigation with three tabs: **Today**, **Weekly**, and a
**Statistics** placeholder (owned by a different feature). Today and Weekly are
implemented here.

## Rules

- Every screen is backed by a `GetxController` and a `GetBuilder`; state updates
  call `update()` (Principle III).
- All controllers / usecases / repositories are registered in `task_binding.dart`
  via `Get.lazyPut` / `Get.put` before the UI builds (Principle V).
- `FocusSessionController` disposes its `Timer` in `onClose()` (Principle VI).
