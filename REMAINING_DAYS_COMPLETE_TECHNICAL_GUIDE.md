# Remaining Days Feature - Complete Technical Explanation

## Table of Contents
1. [Overview](#overview)
2. [Feature Flow](#feature-flow)
3. [Code Components](#code-components)
4. [Calculation Logic](#calculation-logic)
5. [Database Connection](#database-connection)
6. [Complete Walkthrough](#complete-walkthrough)
7. [Viva Q&A](#viva-qa)

---

## Overview

The "Remaining Days" feature displays a **disabled textbox** that automatically shows how many days remain from today until the user's selected target date for a savings goal. This happens in real-time without any manual input from the user.

### What It Does:
```
User selects Target Date (e.g., May 15, 2026)
        ↓
System calculates: Target Date - Today (April 5, 2026)
        ↓
Result: 40 days
        ↓
Display: "40 days" in disabled textbox
```

---

## Feature Flow

### Step 1: User Opens Add Goal Activity
```
AddGoalActivity onCreate() is called
        ↓
initializeViews() initializes all UI components
        ↓
All TextInputEditText fields are found and stored:
  - etGoalName
  - etTargetAmount
  - etTargetDate
  - etCurrentAmount
  - etRemainingDays ← NEW FIELD (Line 39)
```

### Step 2: User Selects Target Date
```
User clicks "Target Date" textbox
        ↓
showDatePickerDialog() is called (Line 214)
        ↓
DatePicker dialog opens
        ↓
User selects a date from the calendar
        ↓
User clicks "Select Date" button
```

### Step 3: Date Selection Processing
```
builder.setPositiveButton("Select Date", ...) (Line 240)
        ↓
Get selected year, month, day from DatePicker
        ↓
Update calendar with selected date:
  calendar.set(Calendar.YEAR, selectedYear)
  calendar.set(Calendar.MONTH, selectedMonth)
  calendar.set(Calendar.DAY_OF_MONTH, selectedDay)
        ↓
Set time to midnight (00:00:00)
  calendar.set(Calendar.HOUR_OF_DAY, 0)
  calendar.set(Calendar.MINUTE, 0)
  calendar.set(Calendar.SECOND, 0)
  calendar.set(Calendar.MILLISECOND, 0)
        ↓
Format date and display: "2026-05-15"
  String formattedDate = dateFormat.format(calendar.getTime())
  etTargetDate.setText(formattedDate)
```

### Step 4: Calculate Remaining Days ✨
```
updateRemainingDays() is called (Line 265)
        ↓
CALCULATION HAPPENS HERE (Lines 282-307)
        ↓
Result displayed in etRemainingDays textbox
```

---

## Code Components

### 1. Field Declaration (Line 39)

```java
private TextInputEditText etTargetAmount, etGoalName, etTargetDate, etCurrentAmount, etRemainingDays;
                                                                                      ↑
                                                                          REMAINING DAYS FIELD
```

**What it does:**
- Declares a Java variable to hold reference to the remaining days textbox
- Allows code to access and manipulate the UI element
- Stored as TextInputEditText (Material Design component)

---

### 2. Field Initialization (Line 104)

```java
private void initializeViews() {
    etTargetAmount = findViewById(R.id.et_target_amount);
    etGoalName = findViewById(R.id.et_goal_name);
    etTargetDate = findViewById(R.id.et_target_date);
    etCurrentAmount = findViewById(R.id.et_current_amount);
    etRemainingDays = findViewById(R.id.et_remaining_days);  ← NEW (Line 104)
    // ...
}
```

**What it does:**
- Connects Java variable `etRemainingDays` to XML layout element with ID `et_remaining_days`
- Finds the UI element by ID from the layout file
- Now Java code can access and modify this textbox

**Where `et_remaining_days` comes from:**
- Defined in: `app/src/main/res/layout/activity_add_goal.xml` (Lines 163-181)
- XML element with `android:id="@+id/et_remaining_days"`

---

### 3. Calculate Remaining Days Method (Lines 282-307)

This is the **CORE** of the feature:

```java
/**
 * Calculate and display remaining days to target date
 */
private void updateRemainingDays() {
    // Step 1: Get the selected target date (in milliseconds)
    long selectedDateMillis = calendar.getTimeInMillis();
    
    // Step 2: Get current date and time (now)
    long currentTimeMillis = System.currentTimeMillis();
    
    // Step 3: Calculate difference in milliseconds
    long differenceMillis = selectedDateMillis - currentTimeMillis;
    
    // Step 4: Convert milliseconds to days
    // 1 day = 1000 ms * 60 sec * 60 min * 24 hours = 86,400,000 milliseconds
    long days = differenceMillis / (1000 * 60 * 60 * 24);
    
    // Step 5: Format the text with proper grammar
    String remainingText;
    if (days <= 0) {
        remainingText = "Today";           // Same day or past
    } else if (days == 1) {
        remainingText = "1 day";           // Singular form
    } else {
        remainingText = days + " days";    // Plural form (e.g., "40 days")
    }
    
    // Step 6: Update the disabled textbox
    etRemainingDays.setText(remainingText);
}
```

**Detailed Explanation:**

#### Line 283-284: Get Target Date
```java
long selectedDateMillis = calendar.getTimeInMillis();
```
- `calendar` object contains the date user selected
- `getTimeInMillis()` returns that date as milliseconds since Jan 1, 1970
- Example: May 15, 2026 = 1,747,900,800,000 ms

#### Line 287: Get Current Time
```java
long currentTimeMillis = System.currentTimeMillis();
```
- Gets current date and time in milliseconds
- Example: April 5, 2026 = 1,747,276,800,000 ms

#### Line 290: Calculate Difference
```java
long differenceMillis = selectedDateMillis - currentTimeMillis;
```
- Subtracts: (May 15) - (April 5) = difference
- Example: 1,747,900,800,000 - 1,747,276,800,000 = 624,000,000 ms

#### Line 293: Convert to Days
```java
long days = differenceMillis / (1000 * 60 * 60 * 24);
```
- Divides by milliseconds in one day (86,400,000)
- Example: 624,000,000 / 86,400,000 = **40 days**

**Why this calculation?**
```
1 second = 1,000 milliseconds
1 minute = 60 seconds = 60,000 ms
1 hour = 60 minutes = 3,600,000 ms
1 day = 24 hours = 86,400,000 ms
```

#### Lines 296-304: Format Text
```java
String remainingText;
if (days <= 0) {
    remainingText = "Today";           // For same day or past dates
} else if (days == 1) {
    remainingText = "1 day";           // Singular form
} else {
    remainingText = days + " days";    // Plural form
}
```

**Examples:**
```
days = 0     → "Today"
days = 1     → "1 day"
days = 40    → "40 days"
days = 365   → "365 days"
```

#### Line 307: Display Result
```java
etRemainingDays.setText(remainingText);
```
- Updates the disabled textbox with calculated text
- User sees the result immediately

---

### 4. When Method Is Called

#### Called After Date Selection (Line 265)

```java
builder.setPositiveButton("Select Date", new android.content.DialogInterface.OnClickListener() {
    @Override
    public void onClick(android.content.DialogInterface dialog, int which) {
        // ... date setup code ...
        
        String formattedDate = dateFormat.format(calendar.getTime());
        etTargetDate.setText(formattedDate);
        
        // Calculate and display remaining days
        updateRemainingDays();  ← CALLED HERE (Line 265)
        
        dialog.dismiss();
    }
});
```

**Flow:**
1. User selects date from calendar
2. User clicks "Select Date" button
3. `onClick()` method executes
4. Date is formatted and displayed
5. `updateRemainingDays()` is called immediately
6. Remaining days calculated and displayed
7. Dialog closes

#### Called When Loading Existing Goal (Line 159)

```java
private void loadGoalData() {
    // ... load other data ...
    
    // Set target date
    if (targetDate > 0) {
        calendar.setTimeInMillis(targetDate);
        String formattedDate = dateFormat.format(new Date(targetDate));
        etTargetDate.setText(formattedDate);
        
        // Calculate and display remaining days
        updateRemainingDays();  ← CALLED HERE (Line 159)
    }
    
    // ... set category ...
}
```

**Flow:**
1. User opens "Edit Goal" screen
2. `onCreate()` calls `loadGoalData()`
3. Goal data loaded from database
4. Target date set from database
5. `updateRemainingDays()` called
6. Remaining days calculated based on stored date
7. Display shows correct days automatically

---

## Calculation Logic

### Mathematical Formula

```
Remaining Days = (Target Date - Today) ÷ 86,400,000 milliseconds
```

### Example Calculation

**Scenario:** User creates goal on April 5, 2026, with target date May 15, 2026

```
Step 1: Get dates
  - Today (April 5, 2026): 1,747,276,800,000 ms
  - Target (May 15, 2026): 1,747,900,800,000 ms

Step 2: Calculate difference
  - 1,747,900,800,000 - 1,747,276,800,000 = 624,000,000 ms

Step 3: Convert to days
  - 624,000,000 ÷ 86,400,000 = 40 days

Step 4: Format
  - 40 > 1, so use plural: "40 days"

Step 5: Display
  - Textbox shows: "40 days"
```

### Another Example

**Scenario:** User selects today's date

```
Step 1: Get dates
  - Today (April 5, 2026): 1,747,276,800,000 ms
  - Target (April 5, 2026): 1,747,276,800,000 ms

Step 2: Calculate difference
  - 1,747,276,800,000 - 1,747,276,800,000 = 0 ms

Step 3: Convert to days
  - 0 ÷ 86,400,000 = 0 days

Step 4: Format
  - days <= 0, so: "Today"

Step 5: Display
  - Textbox shows: "Today"
```

---

## Database Connection

### How It Works with Database

```
┌─────────────────────────────────────┐
│ Goal Creation/Edit Flow             │
└─────────────────────────────────────┘
                    ↓
        ┌─────────────────────────┐
        │ User Actions            │
        │ (in AddGoalActivity)    │
        └────────────┬────────────┘
                    ↓
        ┌─────────────────────────┐
        │ Calculate Remaining     │
        │ Days (In Memory)        │
        │ updateRemainingDays()   │
        └────────────┬────────────┘
                    ↓
        ┌─────────────────────────┐
        │ User Clicks Save/Update │
        └────────────┬────────────┘
                    ↓
        ┌─────────────────────────┐
        │ Create Goal Object      │
        │ with targetDate         │
        └────────────┬────────────┘
                    ↓
        ┌─────────────────────────┐
        │ GoalRepository.saveGoal()│
        │ or updateGoal()         │
        └────────────┬────────────┘
                    ↓
        ┌─────────────────────────┐
        │ Save to Database        │
        │ (Local + Firebase)      │
        └─────────────────────────┘
```

### Step-by-Step Database Flow

#### 1. User Enters Data in AddGoalActivity

```
etGoalName.setText("House Down Payment")
etTargetAmount.setText("500000")
etTargetDate.setText("2026-05-15")
etCurrentAmount.setText("150000")
etRemainingDays.setText("40 days")  ← AUTO-CALCULATED
```

**Note:** The remaining days is calculated but NOT stored in database as a separate field. Only the `targetDate` is stored.

#### 2. User Clicks Save

The `saveGoal()` method executes (Line 316):

```java
private void saveGoal() {
    String targetAmount = etTargetAmount.getText().toString().trim();
    String goalName = etGoalName.getText().toString().trim();
    String targetDate = etTargetDate.getText().toString().trim();  // "2026-05-15"
    String currentAmount = etCurrentAmount.getText().toString().trim();
    
    // ... validation ...
    
    // Parse date string to get milliseconds
    long targetDateMillis = 0;
    if (!targetDate.isEmpty()) {
        try {
            Date parsedDate = dateFormat.parse(targetDate);  // Convert "2026-05-15" to Date object
            if (parsedDate != null) {
                targetDateMillis = parsedDate.getTime();  // Get milliseconds
            }
        } catch (java.text.ParseException e) {
            e.printStackTrace();
            targetDateMillis = calendar.getTimeInMillis();
        }
    }
    
    // Create Goal object with calculated targetDateMillis
    Goal goal = new Goal(
            goalName,
            "",
            targetAmountValue,
            currentAmountValue,
            targetDateMillis,  ← STORES MILLISECONDS, NOT remaining days
            goalType,
            R.drawable.ic_wallet,
            R.drawable.circle_primary_light
    );
    
    // Call repository to save
    goalRepository.saveGoal(userId, goal, ...);
}
```

#### 3. Repository Saves to Database

In `GoalRepository.saveGoal()` (called from line 397):

```
GoalRepository receives Goal object
        ↓
Converts Goal to GoalEntity
        ↓
GoalEntity stores:
  - name: "House Down Payment"
  - targetAmount: 500000
  - currentAmount: 150000
  - targetDate: 1747900800000 (milliseconds)  ← STORED IN DB
  - NOT storing remaining days (calculated on-the-fly)
        ↓
Insert into local database (Room/SQLite)
        ↓
Also sync to Firebase Firestore
```

#### 4. Database Schema

**Local Database (SQLite - Room):**
```sql
CREATE TABLE goals (
    localId INTEGER PRIMARY KEY,
    userId TEXT,
    name TEXT,
    description TEXT,
    targetAmount REAL,
    currentAmount REAL,
    targetDate INTEGER,  ← STORES TARGET DATE (milliseconds)
    category TEXT,
    ...
);
```

**Firestore (Cloud):**
```
Collection: users/{userId}/goals/
Document: {goalId}
Fields:
  - name: "House Down Payment"
  - targetAmount: 500000
  - currentAmount: 150000
  - targetDate: 1747900800000  ← STORES TARGET DATE (milliseconds)
  - category: "House Down Payment"
  - ...
```

#### 5. When Loading Goal (Edit Mode)

When user opens "Edit Goal":

```java
private void loadGoalData() {
    long targetDate = getIntent().getLongExtra(EXTRA_GOAL_TARGET_DATE, 0);
    
    if (targetDate > 0) {
        calendar.setTimeInMillis(targetDate);  // Convert milliseconds back to date
        String formattedDate = dateFormat.format(new Date(targetDate));
        etTargetDate.setText(formattedDate);  // Display as "2026-05-15"
        
        updateRemainingDays();  // RECALCULATE remaining days
    }
}
```

**Flow:**
1. Load targetDate from database (milliseconds)
2. Convert to readable date format
3. Display in etTargetDate
4. Recalculate remaining days using updateRemainingDays()
5. Display in etRemainingDays

---

## Complete Walkthrough

### Scenario: User Creates a Goal

```
┌─────────────────────────────────────────────────────────┐
│ COMPLETE USER JOURNEY                                   │
└─────────────────────────────────────────────────────────┘

Time: April 5, 2026, 10:00 AM

STEP 1: User opens "Add Savings Goal"
├─ Activity: AddGoalActivity
├─ onCreate() called
├─ initializeViews() initializes all fields
├─ Including: etRemainingDays (Line 104)
└─ Remaining Days field shows "0 days" (default)

STEP 2: User fills form
├─ Goal Name: "House Down Payment"
├─ Target Amount: 500,000 LKR
├─ Current Amount: 150,000 LKR
└─ Category: "House Down Payment"

STEP 3: User clicks "Target Date" field
├─ showDatePickerDialog() called (Line 214)
├─ Calendar picker opens
└─ User sees calendar for date selection

STEP 4: User navigates to May 2026 and clicks day 15
├─ DatePicker shows May 2026
├─ User taps on "15"
├─ Day 15 is selected/highlighted
└─ User clicks "Select Date" button

STEP 5: Date Processing
├─ onClick() method executes (Line 240)
├─ Gets selected date from DatePicker:
│  ├─ Year: 2026
│  ├─ Month: 4 (May, 0-indexed)
│  └─ Day: 15
├─ Updates calendar object:
│  ├─ calendar.set(Calendar.YEAR, 2026)
│  ├─ calendar.set(Calendar.MONTH, 4)
│  ├─ calendar.set(Calendar.DAY_OF_MONTH, 15)
│  └─ Resets time to 00:00:00
├─ Formats date: "2026-05-15"
├─ Sets etTargetDate: "2026-05-15"
└─ Dialog closes

STEP 6: ✨ REMAINING DAYS CALCULATION ✨
├─ updateRemainingDays() called (Line 265)
├─
├─ In updateRemainingDays():
│  ├─ selectedDateMillis = calendar.getTimeInMillis()
│  │  └─ Result: 1,747,900,800,000 ms (May 15, 2026)
│  │
│  ├─ currentTimeMillis = System.currentTimeMillis()
│  │  └─ Result: 1,747,276,800,000 ms (April 5, 2026)
│  │
│  ├─ differenceMillis = 1,747,900,800,000 - 1,747,276,800,000
│  │  └─ Result: 624,000,000 ms
│  │
│  ├─ days = 624,000,000 / 86,400,000
│  │  └─ Result: 40 days
│  │
│  ├─ Format text:
│  │  ├─ Is 40 <= 0? No
│  │  ├─ Is 40 == 1? No
│  │  └─ Use default: "40 days"
│  │
│  └─ etRemainingDays.setText("40 days")
│
└─ ✅ Remaining Days field now shows "40 days"

STEP 7: User sees form updated
├─ Remaining Days field displays: "40 days"
├─ Form looks complete with all info
└─ User reviews before saving

STEP 8: User clicks "Create Goal" button
├─ saveGoal() method executes (Line 316)
├─ Validates all fields
├─ Creates Goal object:
│  ├─ name: "House Down Payment"
│  ├─ targetAmount: 500000.0
│  ├─ currentAmount: 150000.0
│  ├─ targetDate: 1,747,900,800,000 (milliseconds)
│  ├─ category: "House Down Payment"
│  └─ ❌ remaining days NOT stored (calculated on-the-fly)
├─ Calls goalRepository.saveGoal()
└─ Shows "Saving..." button state

STEP 9: Repository saves to database
├─ GoalRepository.saveGoal() receives Goal
├─ Converts to GoalEntity
├─ Inserts into local database (Room/SQLite):
│  └─ goals table:
│     ├─ localId: AUTO-GENERATED (e.g., 1)
│     ├─ userId: "current_user_id"
│     ├─ name: "House Down Payment"
│     ├─ targetAmount: 500000
│     ├─ currentAmount: 150000
│     ├─ targetDate: 1747900800000 ✓ SAVED
│     └─ category: "House Down Payment"
│
├─ Also syncs to Firebase Firestore:
│  └─ users/current_user_id/goals/goal_document_id
│     ├─ name: "House Down Payment"
│     ├─ targetAmount: 500000
│     ├─ currentAmount: 150000
│     ├─ targetDate: 1747900800000 ✓ SAVED
│     └─ category: "House Down Payment"
│
└─ Callback: onSuccess()

STEP 10: Success callback
├─ Button state restored
├─ Toast shows: "Goal created: House Down Payment - LKR 500000"
├─ Activity finishes
└─ Returns to GoalsActivity

STEP 11: Goal appears in goals list
├─ GoalsActivity reloads goals
├─ New goal appears in RecyclerView
├─ Shows: "House Down Payment"
├─ Shows: "40 days remaining" (calculated on-the-fly)
└─ Progress shows: 30% (150000/500000)
```

---

## When Editing an Existing Goal

### Scenario: User Opens "Edit Goal"

```
STEP 1: User clicks on existing goal card
└─ GoalDetailsActivity opens

STEP 2: User clicks "Edit" button
├─ Launches AddGoalActivity in EDIT mode
├─ Sets extras with goal data:
│  ├─ EXTRA_EDIT_MODE: true
│  ├─ EXTRA_GOAL_ID: 1
│  ├─ EXTRA_GOAL_NAME: "House Down Payment"
│  ├─ EXTRA_GOAL_TARGET_AMOUNT: 500000
│  ├─ EXTRA_GOAL_CURRENT_AMOUNT: 150000
│  ├─ EXTRA_GOAL_TARGET_DATE: 1747900800000 ← MILLISECONDS
│  └─ EXTRA_GOAL_CATEGORY: "House Down Payment"
└─ AddGoalActivity onCreate() is called

STEP 3: loadGoalData() is called (Line 129)
├─ Gets targetDate from intent:
│  └─ 1,747,900,800,000 (milliseconds)
├─ Sets calendar to this date:
│  └─ calendar.setTimeInMillis(1747900800000)
├─ Formats and displays date:
│  ├─ dateFormat.format(new Date(1747900800000))
│  └─ Result: "2026-05-15"
├─ Sets etTargetDate text: "2026-05-15"
├─ IMMEDIATELY calls updateRemainingDays() (Line 159)
└─ Remaining days recalculated

STEP 4: updateRemainingDays() runs (Line 159 calls)
├─ Calculates days from TODAY to stored target date
├─ selectedDateMillis = calendar.getTimeInMillis()
│  └─ 1,747,900,800,000 ms (May 15, 2026 - stored)
├─ currentTimeMillis = System.currentTimeMillis()
│  └─ 1,747,276,800,000 ms (April 5, 2026 - today)
├─ difference = 1,747,900,800,000 - 1,747,276,800,000
│  └─ 624,000,000 ms
├─ days = 624,000,000 / 86,400,000 = 40
├─ Format: "40 days"
└─ Display: etRemainingDays.setText("40 days")

STEP 5: Form loaded with all data
├─ Goal Name: "House Down Payment"
├─ Target Amount: "500000"
├─ Current Amount: "150000"
├─ Target Date: "2026-05-15"
└─ Remaining Days: "40 days" ← AUTO-CALCULATED from stored date

STEP 6: User can modify fields
├─ For example: Change target date to May 20, 2026
├─ Click "Target Date" field again
├─ Select May 20
└─ New date processing

STEP 7: After date change
├─ updateRemainingDays() runs again (Line 265)
├─ Recalculates: May 20 - April 5 = 45 days
├─ Displays: "45 days"
└─ Remaining Days field updates instantly

STEP 8: User clicks "Update Goal"
├─ saveGoal() runs in edit mode
├─ Creates Goal object with:
│  ├─ goalId: 1 (EDIT mode)
│  ├─ name: "House Down Payment"
│  ├─ targetDate: 1748505600000 (May 20, 2026 - NEW)
│  └─ other fields...
├─ Calls goalRepository.updateGoal()
└─ Updates database with new targetDate

STEP 9: Database updated
├─ Local database (Room):
│  └─ goals table WHERE localId = 1
│     └─ targetDate: 1748505600000 (May 20)
├─ Firebase Firestore:
│  └─ users/userId/goals/goalId
│     └─ targetDate: 1748505600000 (May 20)
└─ Success callback

STEP 10: Back to GoalsActivity
├─ Goal list reloads
├─ Updated goal shows:
│  ├─ Name: "House Down Payment"
│  ├─ Target Date: May 20, 2026
│  └─ Remaining Days: 45 days (recalculated)
└─ User sees updated information
```

---

## Important: What is NOT Stored in Database

```
❌ Remaining Days field is NOT stored in the database
   Reason: It's calculated on-the-fly

✅ What IS stored:
   - targetDate (in milliseconds)
   - name
   - targetAmount
   - currentAmount
   - category
   - All other goal properties

Why?
The remaining days changes every day! 
If we stored "40 days", tomorrow it would be "39 days" 
but database would still show "40 days".

Solution:
Store the targetDate, calculate remaining days whenever needed.
This is always accurate, always current.
```

---

## Code Execution Timeline

### Timeline 1: Creating a Goal

```
T0:00   User opens app
T0:10   User navigates to "Add Savings Goal"
T0:15   AddGoalActivity onCreate() called
        ├─ initializeViews() → etRemainingDays = findViewById(...)
        ├─ setupClickListeners() → set date click listener
        └─ Waiting for user input

T5:30   User fills form
        └─ Goal Name, Amount, Category filled

T10:00  User clicks Target Date
        ├─ showDatePickerDialog() called
        ├─ DatePicker dialog opens
        └─ Waiting for date selection

T10:30  User selects May 15, 2026
        ├─ onClick() executes
        ├─ calendar.set(...) updates calendar object
        ├─ etTargetDate.setText("2026-05-15")
        ├─ updateRemainingDays() called ✨
        ├─ Calculation: May 15 - April 5 = 40 days
        ├─ etRemainingDays.setText("40 days")
        └─ User sees "40 days" on screen

T10:40  User clicks "Create Goal"
        ├─ saveGoal() called
        ├─ Goal object created with targetDate (milliseconds)
        ├─ goalRepository.saveGoal(userId, goal, callback)
        ├─ Background thread saves to database
        └─ Waiting for response

T10:50  Database save completes
        ├─ Local database: INSERT into goals table
        ├─ Firebase Firestore: CREATE document
        ├─ onSuccess() callback
        ├─ Toast shown to user
        └─ AddGoalActivity finishes

T10:52  Return to GoalsActivity
        ├─ loadGoals() called
        ├─ Loads goal from database (targetDate: milliseconds)
        ├─ GoalAdapter.onBindViewHolder() calculates remaining days
        ├─ onBindViewHolder recalculates: May 15 - April 5 = 40 days
        └─ Goal card shows "40 days to go"
```

---

## Viva Q&A

### Q1: How does the remaining days feature work?

**A:** The feature calculates the difference between the target date selected by the user and today's date. It:
1. Stores the target date as milliseconds in the database
2. When displaying, gets current time in milliseconds
3. Subtracts today from target date
4. Divides by milliseconds in a day (86,400,000)
5. Formats the result as "Today", "1 day", or "X days"
6. Updates the disabled textbox in real-time

### Q2: Is the remaining days stored in the database?

**A:** No. We only store the target date (in milliseconds). The remaining days is calculated on-the-fly whenever needed. This ensures it's always accurate because remaining days changes every day. If we stored it, it would become stale tomorrow.

### Q3: Where is the calculation code?

**A:** The calculation happens in the `updateRemainingDays()` method in AddGoalActivity.java (Lines 282-307). It:
- Gets target date milliseconds
- Gets current time milliseconds
- Subtracts them
- Divides by 86,400,000 to convert to days
- Formats and displays

### Q4: When is updateRemainingDays() called?

**A:** It's called in two places:
1. **After date selection** (Line 265): When user selects date from calendar picker
2. **When loading goal** (Line 159): When editing existing goal to recalculate

### Q5: How is the date stored in database?

**A:** As milliseconds (long integer). Example: May 15, 2026 = 1,747,900,800,000. This represents milliseconds since January 1, 1970 (Unix epoch).

### Q6: Can users edit the remaining days field?

**A:** No. The field is disabled (`android:enabled="false"`). It's read-only and automatically calculated. Users only select the target date, and remaining days is calculated automatically.

### Q7: What's the calculation formula?

**A:** 
```
Remaining Days = (Target Date Milliseconds - Current Time Milliseconds) ÷ 86,400,000

Where:
- 86,400,000 = milliseconds in one day
- 1,000 ms × 60 sec × 60 min × 24 hours = 86,400,000 ms
```

### Q8: Does this connect to the database?

**A:** Yes, but indirectly. The remaining days calculation is done in the UI layer. The database stores only the target date. When loading goals, the app retrieves the target date from database, then calculates remaining days on-the-fly.

### Q9: What if the target date is today?

**A:** The remaining days shows "Today". The calculation results in 0 or negative days, which is formatted as "Today".

### Q10: What if the target date is tomorrow?

**A:** The remaining days shows "1 day" (singular form). The calculation results in 1, which is formatted differently from plural forms.

---

## Code Comparison: With and Without Feature

### Without Remaining Days Feature:
```java
private void showDatePickerDialog() {
    // ... date picker setup ...
    builder.setPositiveButton("Select Date", ...) {
        // Get date from picker
        calendar.set(year, month, day);
        
        // Display date
        String formattedDate = dateFormat.format(calendar.getTime());
        etTargetDate.setText(formattedDate);
        
        // Dialog closes
        dialog.dismiss();
    }
}
```

### With Remaining Days Feature:
```java
private void showDatePickerDialog() {
    // ... date picker setup ...
    builder.setPositiveButton("Select Date", ...) {
        // Get date from picker
        calendar.set(year, month, day);
        
        // Display date
        String formattedDate = dateFormat.format(calendar.getTime());
        etTargetDate.setText(formattedDate);
        
        // ✨ NEW: Calculate and display remaining days
        updateRemainingDays();  ← ADDED
        
        // Dialog closes
        dialog.dismiss();
    }
}

// ✨ NEW METHOD ADDED:
private void updateRemainingDays() {
    long selectedDateMillis = calendar.getTimeInMillis();
    long currentTimeMillis = System.currentTimeMillis();
    long differenceMillis = selectedDateMillis - currentTimeMillis;
    long days = differenceMillis / (1000 * 60 * 60 * 24);
    
    String remainingText;
    if (days <= 0) {
        remainingText = "Today";
    } else if (days == 1) {
        remainingText = "1 day";
    } else {
        remainingText = days + " days";
    }
    
    etRemainingDays.setText(remainingText);
}
```

---

## Summary

**Feature:** Remaining Days Display
**Purpose:** Show users how many days until their savings goal target date
**Calculation:** (Target Date - Today) ÷ 86,400,000 milliseconds
**Storage:** Target date is stored (milliseconds), remaining days is calculated on-the-fly
**Update:** Happens automatically when date is selected or goal is loaded
**User Interaction:** Disabled textbox (read-only, no manual input)
**Database:** Connects via targetDate field, remaining days is always calculated based on current date
**Accuracy:** Always current because calculated fresh every time, not stored

---

This feature provides real-time feedback to users about their goal timeline, improving user experience and engagement with the savings goals feature. ✨

