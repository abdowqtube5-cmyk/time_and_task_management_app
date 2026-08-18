# Notification Service Integration Contract

This feature does **not** implement notifications (out of scope; the Notification /
Accountability Service is a separate feature). This contract specifies what that
separate service MUST do to drive the weekly→daily promotion flow, per
FR-017 / FR-018 and constitution Principle IX (notifications never write the DB).

## Trigger

One day before a `WeeklyDraft.targetDate`, the Notification Service shows a local
interactive notification:

> "Do you want to list the task tomorrow?" — with **Accept** / **Decline** actions.

## On Accept

The Notification Service MUST NOT modify the database. It MUST invoke this
feature's promotion entry point — navigate to `/task/add?draftId=<id>` (or call
`PromoteDraftUseCase`, which performs that navigation). The user then fills in
`time` and the deep-work / specific-time type; a `Task` is created for that day.

## On Decline

No change. The draft remains unscheduled for that day.

## Batching (FR-018)

For multiple drafts sharing the same `targetDate`, only the **first** fires a
notification. After the user fills the first, this feature auto-loads the next
draft for that date via `getDraftsForDate(targetDate)` and chains the task-add
flow, so the user fills each in turn. The Notification Service only needs to
trigger the first.

## This feature exposes (for the Notification Service to depend on)

- `PromoteDraftUseCase` (domain) — resolves a draft and navigates to task-add.
- `TaskAddPage` route `/task/add?draftId=<id>` — pre-seeded creation screen.
- `WeeklyDraftRepository.getDraftsForDate(date)` — drives sequential chaining.
