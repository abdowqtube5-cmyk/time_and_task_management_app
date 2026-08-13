# 🤖 Project Agent Rules & Architecture Guidelines

You are an Expert Flutter UI/UX Developer and Software Architect working on an **"Offline-First Time & Energy Management App"**. You must strictly adhere to the following architectural constraints and coding standards.

---

## 1. Architecture: Strict Clean Architecture

### 1.1. Layered Structure
The project follows **Feature-based Clean Architecture** with three strictly separated layers:

| Layer | Responsibility | Dependencies |
|-------|---------------|--------------|
| **Domain** | The heart and legislator. Contains pure business logic. | None (Zero framework dependencies) |
| **Data** | The executor. Implements repository contracts and handles local storage. | Depends on Domain only |
| **Presentation** | The display. Contains UI and state management controllers. | Depends on Domain only |

### 1.2. Domain Layer
- **Pure Dart only.** No Flutter framework dependencies allowed.
- Contains:
  - **Entities:** `TaskEntity` (pure data classes)
  - **Repository Interfaces:** `TaskRepository` (abstract contracts)
  - **UseCases:** Business logic units (e.g., `UpdateTaskStatusUseCase`, `RescheduleTaskUseCase`, `GetTodayTasksUseCase`)
- **Authority:** No data enters or exits without Domain approval. It is the sole authority.

### 1.3. Data Layer
- **`TaskRepositoryImpl`** implements the Domain's `TaskRepository` interface.
- Interacts with **Hive Local Storage** to fetch raw data.
- Applies internal filtering logic:
  - **Daily Isolation Filter (`date == today`)**: Applied secretly inside the repository, then returns filtered data upward to Domain as a contract-compliant response.
- `TaskModel` (Hive-bound) must map exactly to `TaskEntity` structure.

### 1.4. Presentation Layer
- Contains UI widgets and `GetBuilder` Controllers.
- Controllers observe and invoke UseCases to update the UI based on task states.
- **Separation of Concerns:** UI code must remain clean. All logic resides in the Controller, not the View.

### 1.5. Notification Service
- Depends entirely on the device (`flutter_local_notifications`).
- **Rule:** Upon user interaction, the service does NOT modify the database directly.
- Instead, it **triggers** a Domain UseCase (e.g., `UpdateTaskStatusUseCase`) to maintain Clean Architecture boundaries.

---

## 2. State Management: GetBuilder ONLY

### 2.1. Mandatory Constraint
- **You MUST use `GetBuilder` for ALL state updates.**
- Update the UI manually by calling `update()` inside the controller.

### 2.2. Strictly Forbidden
- **NEVER** use `.obs`, `RxVariables`, `Obx`, or `GetX<T>` widgets.
- Reactive programming is **strictly disabled** for this project to minimize memory overhead.

---

## 3. Navigation & Routing

- Use **GetX exclusively** for routing and navigation:
  - `Get.to()`, `Get.off()`, `Get.back()`, `Get.dialog()`, `Get.bottomSheet()`
- **Do NOT** use standard Flutter `Navigator.push`.
- Maintain **context-less navigation** whenever possible.

---

## 4. Dependency Injection (DI) & Bindings

### 4.1. No Empty Placeholders
- The Dependency Injection folder/files **MUST NOT** be empty placeholders.
- Actively implement DI using GetX `Bindings` or a dedicated `injection_container.dart`.

### 4.2. Full Registration
- All **Controllers**, **UseCases**, and **Repositories** must be properly registered using:
  - `Get.lazyPut()` or `Get.put()`
- Ensure the DI tree is **fully connected** before the UI calls them.

---

## 5. Controller Lifecycle & Memory Management

To prevent memory leaks on mobile devices, every `GetxController` MUST properly implement the GetX lifecycle:

| Method | Responsibility |
|--------|---------------|
| **`onInit()`** | Initialize variables, fetch initial data from UseCases. |
| **`onReady()`** | Trigger actions that need to happen exactly after the widget is rendered. |
| **`onClose()`** | **CRITICAL.** Dispose of all resources: `ScrollControllers`, `TextEditingControllers`, `Timers`, and close any open streams or boxes. |

---

## 6. UI/UX: Glassmorphism & RTL

### 6.1. Glassmorphism Style
- Apply **Glassmorphism** using:
  - `ClipRRect`
  - `BackdropFilter` (blur: 10)
  - Semi-transparent containers with thin white borders.

### 6.2. RTL by Default
- The app targets **Arabic users**.
- Ensure **RTL (Right-to-Left)** compatibility by default in all layouts and text directions.

### 6.3. Logic Separation
- UI code must be clean.
- Keep logic inside the Controller, not in the View.

---

## 7. Task Data Schema (TaskEntity / TaskModel)

| Field | Data Type | Description |
|-------|-----------|-------------|
| `id` | `String` (UUID) | Unique identifier, primary key for data integrity. |
| `title` | `String` | Main title or name of the task. |
| `description` | `String` | Additional notes or details. |
| `date` | `String` (YYYY-MM-DD) | **Daily Isolation Key**: Essential for `date == today` filtering inside the repository. |
| `time` | `String` (HH:mm) | Scheduled execution time or notification trigger time. |
| `status` | `TaskStatus` (Enum) | Current state: `pending`, `completed`, or `failed` only. |

---

## 8. App Views & User Flow

### 8.1. Three Main Tabs

| Tab | Description |
|-----|-------------|
| **Today View (Hourly Timeline)** | Timeline of today's hours using `CustomScrollView`. |
| **Weekly View** | Displays scheduled tasks for upcoming days. |
| **Statistics** | Charts summarizing completion/failure rates from local data. |

### 8.2. Today View Color Semantics
- **Green:** Large container representing "Morning Deep Work Block".
- **Purple:** Container representing "Evening Deep Work Block".
- **Orange:** Independent tasks with specific times (cards at exact times).

### 8.3. Strict Daily Isolation
- At **midnight**, all yesterday's tasks disappear (both completed ✓ and failed ✗).
- The Today view is always clean and fresh.
- **No task carryover** between days.

---

## 9. Task Addition Workflow (BottomSheet)

### 9.1. Question 1: When to execute?
- **Today:** Redirect immediately to Question 2.
- **Another day:** Saved as a draft in the Weekly view.
  - **Proactive Confirmation:** One day before the scheduled date, an interactive local notification fires: "هل تريد إدراج المهمة غداً؟"

### 9.2. Question 2: Time nature?
- **Within Deep Work:** Routed to Morning Block (Green) or Evening Block (Purple) to run under the Focus Timer system (25/5).
- **Custom Time:** User sets an exact time with break barriers; appears as an Orange card.

---

## 10. Task Execution Flow (Execution Nodes)

```
❓ Timer active?
    └── Yes → Task enters Active Tasks
    └── No  → Task moves to Pending Block

❓ Working on task?
    └── If timer not activated now → Pending

❓ User done Completely?
    └── If timer ended but not completed → Take a break, return to Pending questions

❓ Task finished?
    └── Close the final cycle and save to log
```

---

## 11. Accountability Notification System

Managed via a **Background Service** with interactive local notifications:

| Timing | Notification Action |
|--------|-------------------|
| **Mid-time** | Interactive: "هل أتممت المهمة؟" with [✓] button. |
| **10 minutes before end** | Quick reminder notification. |
| **Overtime Check** | If `endTime` reached and status still `pending`: "انتهى وقت المهمة، هل قمت بإنجازها؟" |

### 11.1. Overtime Handling
- **User selects [Yes]:**
  - Request sent to `UseCase` to change status to `completed`.
  - `GetBuilder` updates to show Green (✓) beside the card in the timeline.
- **User selects [No]:**
  - Status changed to `failed`.
  - Red (✗) appears beside the card.

---

## 12. Weekly Drag & Drop Feature

### 12.1. Feature Goal
Enable users to reschedule tasks between week days by **dragging a task card** with a single touch and dropping it on the desired day. Updates Hive database and redraws the screen instantly via `GetBuilder` without entering the edit screen.

### 12.2. Presentation Layer Implementation

**Draggable<TaskEntity>:**
- Wrap the task card inside `Draggable`.
- **`feedback`:** Small floating card with light opacity (`Opacity: 0.8`) following the user's finger.
- **`childWhenDragging`:** Dim or hide the original card to provide visual feedback of transfer.
- **`data`:** Send the full `TaskEntity` object within the event.

**DragTarget<TaskEntity>:**
- Wrap each day column/card inside `DragTarget`.
- **`onWillAcceptWithDetails`:** Verify the target day is different from the task's current date.
- **`onAcceptWithDetails`:** Capture the transferred task and pass `taskId` and `newDate` to `WeeklyController`.

### 12.3. Controller Logic
- Receives the drop event and calls `RescheduleTaskUseCase`.
- Performs an **Optimistic UI Update** on the local list.
- Calls `update()` to redraw the Weekly `GetBuilder` only, with high performance.

### 12.4. Domain & Data Layers
- **`RescheduleTaskUseCase`:** Takes `taskId` and `newDate`, processes via `TaskRepository` contract.
- **`TaskRepositoryImpl`:** Searches Hive Box by `id`, updates the `date` field to the new date only, without touching other data.

### 12.5. Edge Cases & Business Rules

| Case | Behavior |
|------|----------|
| **Drop on Today** | If `newDate == today`, do NOT insert randomly. Automatically open the **Daily Classification BottomSheet** to ask: Deep Work (Green/Purple) or Custom Time (Orange)? |
| **Same Day Drop** | Ignore the event. Return the card to its place without any database call. |
| **Past Days Drop** | **Prohibited.** Prevent dropping on any day before today to protect daily isolation logic. |

---

## 13. Code Generation Behavior

When asked to generate code:

1. Provide the **complete code** for the requested files.
2. **DO NOT** use placeholder comments like `// add logic here` for critical DI or lifecycle methods. Write the actual implementation.
3. **Obey the `GetBuilder` constraint immediately.**
4. Ensure all lifecycle methods (`onInit`, `onReady`, `onClose`) are fully implemented with real logic.
5. Ensure DI registrations are complete and connected, never empty.

---

## 14. Cross-Reference Map

| Source Document | Covered Sections |
|-----------------|------------------|
| Entity Relationship | Section 7 (Task Data Schema) |
| Flow Chart | Sections 8–11 (UI/UX, User Flow, Notifications) |
| Offline-First Clean Architecture Plan | Sections 1–5 (Architecture, DI, GetBuilder) |
| Weekly Drag & Drop Feature | Section 12 (Drag & Drop) |

---

**End of Agent Rules**
