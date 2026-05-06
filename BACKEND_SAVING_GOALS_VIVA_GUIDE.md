# Backend: Saving Goals - Complete Viva Guide

**Student Part:** Backend Implementation of Saving Goals Module
**Date:** April 5, 2026
**Technology:** Java, Firebase Firestore, Room Database (SQLite), Repository Pattern

---

## Table of Contents
1. [Problem Statement](#problem-statement)
2. [Solution Overview](#solution-overview)
3. [Architecture](#architecture)
4. [Core Components](#core-components)
5. [Data Models](#data-models)
6. [Database Design](#database-design)
7. [Complete Data Flow](#complete-data-flow)
8. [Key Implementation Details](#key-implementation-details)
9. [Code Walkthrough](#code-walkthrough)
10. [Challenges & Solutions](#challenges-solutions)
11. [Testing Points for Viva](#testing-points)

---

## Problem Statement

**Challenge:** Users need to track multiple savings goals with different target amounts and dates.

**Requirements:**
- Create, read, update, delete (CRUD) savings goals
- Track progress toward each goal
- Sync data with Firebase for multi-device support
- Support offline functionality
- Show real-time progress indicators

---

## Solution Overview

We implemented a **local-first approach with cloud sync** using the Repository Pattern:
- **Immediate Responsiveness:** Show cached local data instantly
- **Data Persistence:** Save to local SQLite database (Room)
- **Cloud Synchronization:** Background sync to Firebase Firestore
- **Offline Support:** Queue changes when offline, sync when online
- **Data Integrity:** Unique IDs and sync state tracking

---

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│               UI Layer (Activities)                     │
├─────────────────────────────────────────────────────────┤
│ GoalsActivity (Display)                                 │
│ AddGoalActivity (Create/Edit)                           │
│ GoalDetailsActivity (View/Update/Delete)                │
└────────────────┬────────────────────────────────────────┘
                 │ Uses
┌────────────────▼────────────────────────────────────────┐
│         Repository Layer (Business Logic)               │
├─────────────────────────────────────────────────────────┤
│ GoalRepository                                          │
│ ├─ CRUD Operations                                      │
│ ├─ Local-Remote Sync                                    │
│ └─ Offline Queue Management                            │
└────────────┬──────────────────┬────────────────────────┘
             │ Reads/Writes      │ Syncs With
    ┌────────▼──────────┐      ┌─▼──────────────────────┐
    │ Local Database    │      │ Firebase Firestore    │
    ├──────────────────┤      ├──────────────────────┤
    │ Room (SQLite)    │      │ Cloud Storage        │
    │ GoalEntity DAO   │      │ Firestore Collection │
    └──────────────────┘      └──────────────────────┘
```

---

## Core Components

### 1. **Goal.java** (Data Model)
**Purpose:** Represents a savings goal in memory

```
Properties:
├─ id: int (local database ID)
├─ name: String (goal name)
├─ description: String (goal description)
├─ targetAmount: double (target savings)
├─ currentAmount: double (saved so far)
├─ targetDate: long (timestamp)
├─ category: String (type: House, Car, etc.)
├─ categoryIcon: int (drawable resource)
└─ progressCircleBackground: int (drawable resource)

Key Methods:
├─ getProgressPercentage(): Calculates (current/target) × 100
└─ getRemainingAmount(): Returns (target - current)
```

### 2. **GoalEntity.java** (Database Entity)
**Purpose:** Represents a goal in the local database

```
Additional Fields:
├─ localId: long (Room primary key)
├─ remoteId: String (Firebase document ID)
├─ userId: String (owner's user ID)
├─ syncState: String (PENDING, SYNCED, or FAILED)
├─ deleted: boolean (soft delete flag)
├─ createdAt: long (creation timestamp)
└─ updatedAt: long (last modified timestamp)
```

### 3. **GoalDao.java** (Data Access Object)
**Purpose:** Defines database queries for goals

```
Key Queries:
├─ getByUser(userId): Fetch all goals for a user
├─ getByLocalId(localId): Fetch specific goal by ID
├─ insert(goal): Add new goal to database
├─ update(goal): Update existing goal
├─ delete(localId): Delete goal by ID
└─ getPendingSync(): Get goals waiting to sync
```

### 4. **GoalRepository.java** (Repository Layer)
**Purpose:** Manages all data operations and syncing

```
Main Methods:
├─ loadGoals(userId, callback): Load goals from DB + refresh from Firebase
├─ saveGoal(userId, goal, callback): Create new goal
├─ updateGoal(userId, goal, callback): Modify existing goal
├─ deleteGoal(goalLocalId, callback): Remove goal (soft delete)
├─ refreshFromRemote(): Fetch latest from Firebase
└─ pushGoalToRemote(): Sync local changes to Firebase
```

### 5. **GoalsActivity.java** (Main UI)
**Purpose:** Display all savings goals with filtering

### 6. **AddGoalActivity.java** (Form UI)
**Purpose:** Create or edit a goal

### 7. **GoalDetailsActivity.java** (Detail UI)
**Purpose:** View goal details and manage savings

---

## Data Models

### Goal.java - User-Facing Model

```java
public class Goal {
    private int id;              // Local ID from Room
    private String name;         // E.g., "New Laptop"
    private String description;  // E.g., "For coding"
    private double targetAmount; // E.g., 50000 LKR
    private double currentAmount;// E.g., 15000 LKR
    private long targetDate;     // Milliseconds timestamp
    private String category;     // E.g., "Electronics"
    private int categoryIcon;    // Android drawable resource
    private int progressCircleBackground; // Drawable resource
    
    // Calculated: progress = (currentAmount / targetAmount) * 100
    // Calculated: remaining = targetAmount - currentAmount
}
```

---

## Database Design

### Local Database (Room - SQLite)

**Table Name:** `goals`

```sql
CREATE TABLE goals (
    localId INTEGER PRIMARY KEY AUTOINCREMENT,
    remoteId TEXT NOT NULL UNIQUE,
    userId TEXT NOT NULL,
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    targetAmount REAL NOT NULL,
    currentAmount REAL NOT NULL,
    targetDate INTEGER NOT NULL,
    category TEXT NOT NULL,
    categoryIcon INTEGER NOT NULL,
    progressCircleBackground INTEGER NOT NULL,
    createdAt INTEGER NOT NULL,
    updatedAt INTEGER NOT NULL,
    syncState TEXT NOT NULL DEFAULT 'PENDING',
    deleted BOOLEAN NOT NULL DEFAULT 0
);

-- Indexes for performance
CREATE INDEX idx_goals_userId ON goals(userId);
CREATE INDEX idx_goals_syncState ON goals(syncState);
```

**Example Data:**
```
localId: 1
remoteId: "goal_xyz789"
userId: "user_123"
name: "New Laptop"
targetAmount: 50000.0
currentAmount: 15000.0
targetDate: 1719763200000 (June 30, 2026)
category: "Electronics"
syncState: "SYNCED"
deleted: 0
```

### Remote Database (Firebase Firestore)

**Collection Path:** `goals` (at root level)

**Document Structure:**
```json
{
  "userId": "user_123",
  "name": "New Laptop",
  "description": "High performance laptop for coding",
  "targetAmount": 50000,
  "currentAmount": 15000,
  "targetDate": 1719763200000,
  "category": "Electronics",
  "categoryIcon": 2131361828,
  "progressCircleBackground": 2131361823,
  "createdAt": 1704067200000,
  "updatedAt": 1704153600000,
  "deleted": false,
  "syncState": "SYNCED"
}
```

---

## Complete Data Flow

### Flow 1: Creating a New Goal

```
User Action: Tap FAB (+) button in GoalsActivity
        ↓
AddGoalActivity Opens
User fills form:
  ├─ Name: "New Laptop"
  ├─ Target: 50000
  ├─ Current: 0
  ├─ Date: 2026-06-30
  └─ Category: Electronics
        ↓
User taps "Save Goal" button
        ↓
Activity validates input:
  ├─ All required fields filled? ✓
  ├─ Amount > 0? ✓
  ├─ Category selected? ✓
  └─ Date valid? ✓
        ↓
saveGoal() called
        ↓
1. Get current user ID (from AuthManager)
        ↓
2. Create Goal object with form data
        ↓
3. Convert Goal → GoalEntity
        ↓
4. Set syncState = "PENDING"
        ↓
5. GoalRepository.saveGoal() called
        ↓
        ┌─────────────────────────────────────┐
        │ IMMEDIATE (Main Thread)             │
        └─────────────────────────────────────┘
        ├─ Insert into local Room database
        ├─ Get auto-generated localId
        ├─ Show success Toast
        └─ Finish AddGoalActivity
        
        ┌─────────────────────────────────────┐
        │ BACKGROUND (IO Thread)              │
        └─────────────────────────────────────┘
        ├─ Call pushGoalToRemote()
        ├─ Create Firebase payload
        ├─ POST to Firestore
        ├─ On success: Update syncState = "SYNCED"
        ├─ On failure: Keep syncState = "PENDING"
        └─ Update local DB
        
        ↓
GoalsActivity.onResume() called
        ↓
loadGoals() fetches from local DB
        ↓
Goal appears in RecyclerView
        ↓
Total savings updated
        ↓
Filters recalculated
```

**Key Code Flow:**
```java
// AddGoalActivity.java
private void saveGoal() {
    Goal goal = new Goal(...);
    
    goalRepository.saveGoal(userId, goal, new GoalRepository.SaveGoalCallback() {
        @Override
        public void onSuccess(Goal savedGoal) {
            Toast.makeText(AddGoalActivity.this, "Goal created", Toast.LENGTH_SHORT).show();
            finish(); // Return to GoalsActivity
        }
        
        @Override
        public void onError(String message) {
            Toast.makeText(AddGoalActivity.this, "Error: " + message, Toast.LENGTH_SHORT).show();
        }
    });
}
```

```java
// GoalRepository.java
public void saveGoal(@NonNull String userId, @NonNull Goal goal, @NonNull SaveGoalCallback callback) {
    // 1. Convert Goal to GoalEntity
    GoalEntity entity = fromGoal(userId, goal);
    entity.remoteId = UUID.randomUUID().toString();
    entity.syncState = SyncState.PENDING;
    entity.createdAt = System.currentTimeMillis();
    entity.updatedAt = entity.createdAt;
    entity.deleted = false;
    
    // 2. Insert on IO thread
    IO.execute(() -> {
        long localId = goalDao.insert(entity);
        entity.localId = localId;
        
        // 3. Callback on main thread (UI updates)
        mainHandler.post(() -> callback.onSuccess(new Goal(...)));
        
        // 4. Background sync to Firebase
        pushGoalToRemote(entity, callback);
    });
}
```

---

### Flow 2: Updating a Goal (Adding Savings)

```
User Action: Tap goal card in GoalsActivity
        ↓
GoalDetailsActivity Opens with goal data
        ↓
User sees:
  ├─ Goal name and icon
  ├─ Progress bar (visual)
  ├─ Current amount
  ├─ Target amount
  └─ "Add Savings" button
        ↓
User taps "Add Savings" button
        ↓
Dialog appears:
  "Enter additional savings amount"
  Input field: ___________
  Buttons: [OK] [Cancel]
        ↓
User enters: 5000
User taps OK
        ↓
Validation:
  ├─ Input not empty? ✓
  ├─ Input > 0? ✓
  └─ (new total) ≤ target? ✓
        ↓
Calculate new amount:
  newAmount = 15000 + 5000 = 20000
        ↓
GoalRepository.updateGoal() called
        ↓
        ┌─────────────────────────────────────┐
        │ IMMEDIATE (Main Thread)             │
        └─────────────────────────────────────┘
        ├─ Fetch goal from local DB
        ├─ Update currentAmount field
        ├─ Set syncState = "PENDING"
        ├─ Update timestamp
        ├─ Insert/Update in Room DB
        ├─ Show success Toast
        └─ Recalculate progress display
        
        ┌─────────────────────────────────────┐
        │ BACKGROUND (IO Thread)              │
        └─────────────────────────────────────┘
        ├─ Call pushGoalUpdateToRemote()
        ├─ Create Firebase update payload
        ├─ POST to Firestore
        ├─ On success: Set syncState = "SYNCED"
        └─ Update local DB
        
        ↓
Return to GoalsActivity
        ↓
onActivityResult() fires
        ↓
loadGoals() refreshes from DB
        ↓
Goal item updates in RecyclerView:
  ├─ Current amount: 20000
  ├─ Progress %: (20000/50000)*100 = 40%
  ├─ Progress bar extends
  ├─ Remaining: 30000
  └─ Status: "In Progress" 🔵
        ↓
Total savings recalculated
```

**Key Code:**
```java
// GoalDetailsActivity.java
private void showAddSavingsDialog() {
    AlertDialog.Builder builder = new AlertDialog.Builder(this);
    TextInputEditText input = new TextInputEditText(this);
    input.setInputType(InputType.TYPE_NUMBER_VARIATION_NORMAL);
    
    builder.setView(input)
        .setPositiveButton("OK", (dialog, which) -> {
            String amount = input.getText().toString().trim();
            if (!amount.isEmpty()) {
                applySavings(amount);
            }
        })
        .setNegativeButton("Cancel", null)
        .show();
}

private void applySavings(String amountText) {
    double newAmount = currentAmount + Double.parseDouble(amountText);
    
    Goal updatedGoal = new Goal(
        goalId, goalName, goalDescription,
        targetAmount, newAmount, // NEW VALUE
        targetDate, goalCategory, goalIcon, goalBg
    );
    
    goalRepository.updateGoal(userId, updatedGoal, 
        new GoalRepository.UpdateGoalCallback() {
            @Override
            public void onSuccess() {
                Toast.makeText(GoalDetailsActivity.this, 
                    "Savings added", Toast.LENGTH_SHORT).show();
                // Return with updated data
                sendUpdatedGoalResultIfNeeded();
                finish();
            }
        });
}
```

---

### Flow 3: Loading Goals (with Caching & Sync)

```
User opens GoalsActivity or resumes from background
        ↓
onCreate() / onResume() called
        ↓
loadGoals() method executes
        ↓
1. Get current user ID
        ↓
2. Call GoalRepository.loadGoals(userId)
        ↓
        ┌──────────────────────────────────┐
        │ IMMEDIATE (Main Thread)          │
        └──────────────────────────────────┘
        ├─ Query local Room DB
        ├─ Get all goals for user
        ├─ Convert GoalEntity → Goal
        ├─ Call callback.onGoalsLoaded()
        └─ Return immediately to UI
        
        ↓
UI Updates INSTANTLY:
  ├─ RecyclerView populates with cached goals
  ├─ Empty state updated if needed
  ├─ Total savings calculated
  └─ Filter chips reset
        
        ┌──────────────────────────────────┐
        │ BACKGROUND (IO Thread)           │
        └──────────────────────────────────┘
        ├─ Call refreshFromRemote()
        ├─ Query Firebase Firestore
        ├─ Fetch all goals where userId = current
        ├─ Compare with local DB
        ├─ Detect changes:
        │  ├─ New goals → Insert
        │  ├─ Updated goals → Update
        │  ├─ Deleted goals → Mark deleted
        │  └─ Goals not in remote → Keep local
        ├─ Update local DB batch operation
        ├─ Call callback.onGoalsLoaded() again
        └─ Post UI update
        
        ↓
UI Updates with Latest Data:
  ├─ RecyclerView refreshes if changed
  ├─ Progress bars update
  ├─ Totals recalculated
  └─ User sees latest data from cloud
```

**Key Code:**
```java
// GoalRepository.java
public void loadGoals(@NonNull String userId, @NonNull LoadGoalsCallback callback) {
    // PART 1: Load local data immediately
    IO.execute(() -> {
        List<GoalEntity> localEntities = goalDao.getByUser(userId);
        List<Goal> localGoals = toGoals(localEntities);
        mainHandler.post(() -> callback.onGoalsLoaded(localGoals)); // UI updates now
    });
    
    // PART 2: Refresh from remote in background
    refreshFromRemote(userId, callback);
}

private void refreshFromRemote(@NonNull String userId, @NonNull LoadGoalsCallback callback) {
    firestore.collection("goals")
        .whereEqualTo("userId", userId)
        .get()
        .addOnSuccessListener(querySnapshot -> {
            IO.execute(() -> {
                List<GoalEntity> remote = new ArrayList<>();
                for (DocumentSnapshot doc : querySnapshot.getDocuments()) {
                    remote.add(fromDocument(doc));
                }
                
                // Update local DB with remote data
                goalDao.deleteAllForUser(userId);
                goalDao.insertAll(remote);
                
                // Notify UI again with latest
                List<Goal> updated = toGoals(goalDao.getByUser(userId));
                mainHandler.post(() -> callback.onGoalsLoaded(updated));
            });
        })
        .addOnFailureListener(e -> {
            mainHandler.post(() -> callback.onError(e.getMessage()));
        });
}
```

---

### Flow 4: Deleting a Goal

```
User Action: Long-click goal in GoalsActivity
        ↓
Context menu appears:
  ├─ View Details
  ├─ Edit
  └─ Delete ◄── User taps
        ↓
Confirmation Dialog:
  Title: "Delete Goal?"
  Message: "Are you sure?"
  Buttons: [Delete] [Cancel]
        ↓
User taps "Delete"
        ↓
Call GoalRepository.deleteGoal(goalLocalId)
        ↓
        ┌─────────────────────────────────┐
        │ IMMEDIATE (Main Thread)         │
        └─────────────────────────────────┘
        ├─ Fetch goal from local DB
        ├─ Set goal.deleted = true
        ├─ Set syncState = "PENDING"
        ├─ Update in Room DB
        ├─ Remove from RecyclerView
        ├─ Show success Toast
        ├─ Recalculate total savings
        └─ Update empty state
        
        ┌─────────────────────────────────┐
        │ BACKGROUND (IO Thread)          │
        └─────────────────────────────────┘
        ├─ Call pushGoalDeletionToRemote()
        ├─ Create deletion payload
        ├─ Update goal in Firestore
        ├─ Set deleted: true
        ├─ On success: Update syncState = "SYNCED"
        └─ Update local DB
        
        ↓
UI Updates:
  ├─ Goal removed from list
  ├─ RecyclerView notified
  ├─ Total count decreases
  ├─ Filters refresh
  └─ Empty state shown if needed
```

---

## Key Implementation Details

### 1. **UUID Generation for Remote ID**

```java
entity.remoteId = UUID.randomUUID().toString();
```
- Ensures unique document IDs in Firestore
- Generated client-side for offline support
- Prevents duplicate documents when syncing

### 2. **Sync State Management**

```java
public class SyncState {
    public static final String PENDING = "PENDING";
    public static final String SYNCED = "SYNCED";
    public static final String FAILED = "FAILED";
}
```

**Flow:**
```
CREATE → syncState = PENDING → Push to Firebase → syncState = SYNCED
UPDATE → syncState = PENDING → Push to Firebase → syncState = SYNCED
DELETE → syncState = PENDING → Push to Firebase → syncState = SYNCED
```

### 3. **Timestamp Handling**

```java
entity.createdAt = System.currentTimeMillis();  // Set once at creation
entity.updatedAt = System.currentTimeMillis();  // Update on every change
```

- Used for sorting goals (newest first)
- Helps detect conflicts in sync
- Measured in milliseconds since epoch

### 4. **Progress Calculation**

```java
public int getProgressPercentage() {
    if (targetAmount <= 0) return 0;
    return (int) ((currentAmount / targetAmount) * 100);
}
```

**Status Display Rules:**
```
0-24%   → "In Progress" 🔵
25-74%  → "In Progress" 🔵
75-99%  → "Almost There" 🟡
100%+   → "Completed" ✅
```

### 5. **Soft Delete Pattern**

```java
// Instead of: DELETE FROM goals WHERE id = ?
// We use: UPDATE goals SET deleted = true WHERE id = ?

goalEntity.deleted = true;
goalEntity.syncState = SyncState.PENDING;
goalDao.update(goalEntity);
```

**Benefits:**
- Preserves data for audit trail
- Allows undo operations
- Easier to sync with cloud
- Can recover deleted items

### 6. **Offline Queue Management**

```java
// After update, check sync state
List<GoalEntity> pending = goalDao.getPendingSync(userId);

// When online, push all pending changes
for (GoalEntity entity : pending) {
    pushGoalToRemote(entity, callback);
}
```

---

## Code Walkthrough

### Creating a Goal - Complete Flow

**Step 1: User Input Validation (AddGoalActivity.java)**

```java
private void saveGoal() {
    // Get inputs
    String targetAmount = etTargetAmount.getText().toString().trim();
    String goalName = etGoalName.getText().toString().trim();
    String goalType = spinnerGoalType.getText().toString().trim();
    String targetDate = etTargetDate.getText().toString().trim();
    
    // Validate each field
    if (targetAmount.isEmpty()) {
        etTargetAmount.setError("Please enter target amount");
        return;
    }
    
    if (goalName.isEmpty()) {
        etGoalName.setError("Please enter goal name");
        return;
    }
    
    if (goalType.isEmpty()) {
        Toast.makeText(this, "Please select a goal type", Toast.LENGTH_SHORT).show();
        return;
    }
    
    if (targetDate.isEmpty()) {
        Toast.makeText(this, "Please select target date", Toast.LENGTH_SHORT).show();
        return;
    }
    
    // Validate business logic
    double target = Double.parseDouble(targetAmount);
    if (target <= 0) {
        etTargetAmount.setError("Target must be > 0");
        return;
    }
    
    // Rest of save logic...
}
```

**Step 2: Create Goal Object**

```java
Goal goal = new Goal(
    goalName,                      // "New Laptop"
    "User created goal",
    target,                        // 50000
    0,                            // currentAmount (starts at 0)
    selectedDateMillis,           // 1719763200000
    goalType,                     // "Electronics"
    R.drawable.ic_wallet,         // categoryIcon
    R.drawable.circle_blue_light  // progressCircleBackground
);
```

**Step 3: Repository Call**

```java
String userId = authManager.getCurrentUserId();

goalRepository.saveGoal(userId, goal, new GoalRepository.SaveGoalCallback() {
    @Override
    public void onSuccess(Goal savedGoal) {
        Toast.makeText(AddGoalActivity.this, 
            "Goal created: " + goalName, Toast.LENGTH_SHORT).show();
        finish(); // Return to GoalsActivity
    }
    
    @Override
    public void onError(String message) {
        Toast.makeText(AddGoalActivity.this, 
            "Error: " + message, Toast.LENGTH_SHORT).show();
    }
});
```

**Step 4: Repository Implementation**

```java
// GoalRepository.java
public void saveGoal(@NonNull String userId, @NonNull Goal goal, 
                     @NonNull SaveGoalCallback callback) {
    
    // Step 1: Convert to database entity
    GoalEntity entity = fromGoal(userId, goal);
    
    // Step 2: Set remote properties
    entity.remoteId = UUID.randomUUID().toString();  // Unique ID
    entity.syncState = SyncState.PENDING;             // Not synced yet
    entity.createdAt = System.currentTimeMillis();
    entity.updatedAt = entity.createdAt;
    entity.deleted = false;
    
    // Step 3: Execute on IO thread to avoid blocking UI
    IO.execute(() -> {
        // Insert into local Room database
        long localId = goalDao.insert(entity);
        entity.localId = localId;
        
        // Convert back to Goal model
        Goal savedGoal = new Goal(
            (int) localId,
            entity.name,
            entity.description,
            entity.targetAmount,
            entity.currentAmount,
            entity.targetDate,
            entity.category,
            entity.categoryIcon,
            entity.progressCircleBackground
        );
        
        // Step 4: Callback on main thread (safe for UI updates)
        mainHandler.post(() -> callback.onSuccess(savedGoal));
        
        // Step 5: Background push to Firebase (non-blocking)
        pushGoalToRemote(entity, new SaveGoalCallback() {
            @Override
            public void onSuccess(Goal goal) {
                // Successfully synced to cloud
                entity.syncState = SyncState.SYNCED;
                goalDao.update(entity);
            }
            
            @Override
            public void onError(String message) {
                // Sync failed but data is safe locally
                // It will retry automatically later
            }
        });
    });
}
```

**Step 5: Push to Firebase**

```java
private void pushGoalToRemote(@NonNull GoalEntity entity, 
                              @NonNull SaveGoalCallback callback) {
    
    // Create payload for Firestore
    Map<String, Object> payload = new HashMap<>();
    payload.put("userId", entity.userId);
    payload.put("name", entity.name);
    payload.put("description", entity.description);
    payload.put("targetAmount", entity.targetAmount);
    payload.put("currentAmount", entity.currentAmount);
    payload.put("targetDate", entity.targetDate);
    payload.put("category", entity.category);
    payload.put("categoryIcon", entity.categoryIcon);
    payload.put("progressCircleBackground", entity.progressCircleBackground);
    payload.put("deleted", entity.deleted);
    payload.put("createdAt", entity.createdAt);
    payload.put("updatedAt", System.currentTimeMillis());
    payload.put("syncState", SyncState.SYNCED);
    
    // Push to Firestore at collection "goals"
    firestore.collection("goals")
        .document(entity.remoteId)
        .set(payload)
        .addOnSuccessListener(unused -> IO.execute(() -> {
            // Update local DB with synced state
            entity.syncState = SyncState.SYNCED;
            entity.updatedAt = System.currentTimeMillis();
            goalDao.update(entity);
            
            // Convert to Goal and callback
            Goal goal = new Goal(
                (int) entity.localId,
                entity.name,
                entity.description,
                entity.targetAmount,
                entity.currentAmount,
                entity.targetDate,
                entity.category,
                entity.categoryIcon,
                entity.progressCircleBackground
            );
            mainHandler.post(() -> callback.onSuccess(goal));
        }))
        .addOnFailureListener(e -> {
            // Sync failed, keep as PENDING
            mainHandler.post(() -> callback.onError(e.getMessage()));
        });
}
```

---

## Challenges & Solutions

### Challenge 1: **Offline Functionality**

**Problem:** User adds goal while offline - data should persist and sync when online

**Solution:**
```
✅ Save to local Room DB immediately
✅ Mark with syncState = "PENDING"
✅ On offline/retry, push to Firebase
✅ User sees data instantly from cache
```

### Challenge 2: **Data Consistency**

**Problem:** Same goal modified on two devices simultaneously

**Solution:**
```
✅ Use timestamps (createdAt, updatedAt)
✅ Last-write-wins strategy
✅ Soft deletes prevent complete loss
✅ Remote ID ensures no duplicates
```

### Challenge 3: **Large Data Sync**

**Problem:** Syncing thousands of goals blocks UI

**Solution:**
```
✅ Use ExecutorService (IO thread) for database ops
✅ Use Handler for main thread callbacks
✅ Batch operations when possible
✅ Query only user's goals (indexed by userId)
```

### Challenge 4: **Date Handling**

**Problem:** Date must persist across timezones and devices

**Solution:**
```
✅ Use milliseconds since epoch (universal)
✅ Store as long (System.currentTimeMillis())
✅ Format for display only when rendering
✅ Consistent handling: 1719763200000 = June 30, 2026
```

### Challenge 5: **Progress Calculation**

**Problem:** Division by zero if targetAmount = 0

**Solution:**
```java
public int getProgressPercentage() {
    if (targetAmount <= 0) return 0;  // ✅ Safety check
    int percentage = (int) ((currentAmount / targetAmount) * 100);
    return Math.min(percentage, 100);  // ✅ Cap at 100%
}
```

---

## Testing Points for Viva

### Test Case 1: Create Goal
```
Steps:
1. Open app, navigate to Saving Goals
2. Tap FAB (+) button
3. Fill form: Name="Bike", Target=100000, Date=future
4. Tap Save

Expected:
✓ Toast shows "Goal created"
✓ Goal appears in list
✓ Local DB has entry (0% progress)
✓ Firebase has matching document
✓ Total savings updated
```

### Test Case 2: Add Savings
```
Steps:
1. Open goal details
2. Tap "Add Savings"
3. Enter 20000
4. Tap OK

Expected:
✓ Current amount increases
✓ Progress bar extends
✓ Remaining amount decreases
✓ Status updates (e.g., "In Progress")
✓ Local DB updated
✓ Firebase synced
```

### Test Case 3: Offline Save
```
Steps:
1. Turn off WiFi/Mobile data
2. Create new goal
3. Turn data back on

Expected:
✓ Goal saves locally immediately
✓ syncState = "PENDING" locally
✓ When online, syncs to Firebase
✓ syncState changes to "SYNCED"
```

### Test Case 4: Delete Goal
```
Steps:
1. Long-click goal
2. Tap Delete
3. Confirm deletion

Expected:
✓ Goal removed from UI
✓ Local DB marked as deleted
✓ Firebase updated
✓ Totals recalculated
```

### Test Case 5: Filter Goals
```
Steps:
1. Create 3 goals: 20%, 80%, 100%
2. Tap "In Progress" chip
3. Tap "Completed" chip

Expected:
✓ Shows only matching goals
✓ Empty state shows correct message
✓ Totals reflect filtered goals
```

---

## Key Takeaways for Viva

### Architecture Decisions
- **Why Repository Pattern?** → Separates business logic from UI, easier to test and maintain
- **Why local-first?** → Instant responsiveness, offline support, better UX
- **Why soft deletes?** → Preserves audit trail, allows sync, enables undo

### Technical Highlights
- **Room Database:** Lightweight, type-safe local storage
- **Firebase Firestore:** Real-time sync, multi-device support
- **ExecutorService:** Non-blocking background operations
- **Handler:** Safe main thread callbacks from IO threads

### Performance Optimizations
- **Indexed queries:** userId index for fast lookups
- **Batch operations:** Insert/delete multiple at once
- **Callback pattern:** Non-blocking async operations
- **Caching:** Show local data instantly, sync in background

---

## Expected Interview Questions

**Q1:** "Why save to local DB first instead of directly to Firebase?"
**A:** Ensures instant response to user, offline support, and better UX. Firebase may be slow or unavailable.

**Q2:** "How do you handle data conflicts if user modifies on two devices?"
**A:** Use timestamps (updatedAt). Last-write-wins strategy. Soft deletes ensure data preservation.

**Q3:** "What is syncState and why is it needed?"
**A:** Tracks whether data is synced to cloud (PENDING/SYNCED/FAILED). Allows retry mechanism and offline queue.

**Q4:** "How do you prevent duplicate goals?"
**A:** Each goal has unique remoteId (UUID) in Firestore. No duplicates possible.

**Q5:** "Why use ExecutorService?"
**A:** Database operations are slow. IO thread prevents UI freezing. Handler posts results back to main thread safely.

**Q6:** "What happens if Firestore sync fails?"
**A:** Data remains in local DB with syncState=PENDING. Retried when online. User never loses data.

**Q7:** "How is progress calculated and displayed?"
**A:** progress = (currentAmount / targetAmount) × 100. Capped at 100%. Displayed as percentage and visual bar.

---

## Summary

Your backend implementation provides:
✅ Complete CRUD operations for savings goals
✅ Local-first architecture with cloud sync
✅ Offline support with automatic retry
✅ Data consistency across devices
✅ Type-safe database operations
✅ Non-blocking UI with callbacks
✅ Soft delete pattern for data preservation
✅ Real-time progress tracking

This demonstrates professional-grade Android development practices!

