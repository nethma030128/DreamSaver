# EXACT CODE CHANGES - Before & After

## File 1: activity_add_goal.xml

### BEFORE
```xml
                <!-- Target Date Input -->
                <com.google.android.material.textfield.TextInputLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:hint="Target Date"
                    app:startIconDrawable="@drawable/ic_calendar"
                    app:startIconTint="#6366F1"
                    style="@style/Widget.Material3.TextInputLayout.OutlinedBox">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/et_target_date"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="none"
                        android:focusableInTouchMode="false"
                        android:clickable="true"
                        android:cursorVisible="false"
                        android:editable="false"
                        android:textColorHint="#94A3B8"
                     />
                </com.google.android.material.textfield.TextInputLayout>

            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
```

### AFTER
```xml
                <!-- Target Date Input -->
                <com.google.android.material.textfield.TextInputLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:hint="Target Date"
                    app:startIconDrawable="@drawable/ic_calendar"
                    app:startIconTint="#6366F1"
                    style="@style/Widget.Material3.TextInputLayout.OutlinedBox">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/et_target_date"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="none"
                        android:focusableInTouchMode="false"
                        android:clickable="true"
                        android:cursorVisible="false"
                        android:editable="false"
                        android:textColorHint="#94A3B8"
                     />
                </com.google.android.material.textfield.TextInputLayout>

                <!-- Remaining Days Display (Disabled) -->  ← NEW
                <com.google.android.material.textfield.TextInputLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:hint="Remaining Days"
                    app:startIconDrawable="@drawable/ic_calendar"
                    app:startIconTint="#6366F1"
                    style="@style/Widget.Material3.TextInputLayout.OutlinedBox">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/et_remaining_days"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="none"
                        android:enabled="false"
                        android:focusable="false"
                        android:clickable="false"
                        android:cursorVisible="false"
                        android:editable="false"
                        android:textColor="#666666"
                        android:textColorHint="#94A3B8"
                        android:text="0 days" />
                </com.google.android.material.textfield.TextInputLayout>

            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>
```

**Lines Added:** 19 lines
**New Elements:** 1 TextInputLayout + 1 TextInputEditText

---

## File 2: AddGoalActivity.java

### Change 1: Field Declaration

#### BEFORE
```java
private TextInputEditText etTargetAmount, etGoalName, etTargetDate, etCurrentAmount;
```

#### AFTER
```java
private TextInputEditText etTargetAmount, etGoalName, etTargetDate, etCurrentAmount, etRemainingDays;
                                                                                     ↑ NEW
```

---

### Change 2: Field Initialization in initializeViews()

#### BEFORE
```java
private void initializeViews() {
    etTargetAmount = findViewById(R.id.et_target_amount);
    etGoalName = findViewById(R.id.et_goal_name);
    etTargetDate = findViewById(R.id.et_target_date);
    etCurrentAmount = findViewById(R.id.et_current_amount);
    spinnerGoalType = findViewById(R.id.spinner_goal_type);
    btnSave = findViewById(R.id.btn_save);
    btnCancel = findViewById(R.id.btn_cancel);
    // ... rest of initialization
}
```

#### AFTER
```java
private void initializeViews() {
    etTargetAmount = findViewById(R.id.et_target_amount);
    etGoalName = findViewById(R.id.et_goal_name);
    etTargetDate = findViewById(R.id.et_target_date);
    etCurrentAmount = findViewById(R.id.et_current_amount);
    etRemainingDays = findViewById(R.id.et_remaining_days);  ← NEW
    spinnerGoalType = findViewById(R.id.spinner_goal_type);
    btnSave = findViewById(R.id.btn_save);
    btnCancel = findViewById(R.id.btn_cancel);
    // ... rest of initialization
}
```

---

### Change 3: New Method - updateRemainingDays()

#### ADDED (Lines 282-307)
```java
/**
 * Calculate and display remaining days to target date
 */
private void updateRemainingDays() {
    long selectedDateMillis = calendar.getTimeInMillis();
    long currentTimeMillis = System.currentTimeMillis();
    
    // Calculate difference in milliseconds
    long differenceMillis = selectedDateMillis - currentTimeMillis;
    
    // Convert to days
    long days = differenceMillis / (1000 * 60 * 60 * 24);
    
    // Format the text
    String remainingText;
    if (days <= 0) {
        remainingText = "Today";
    } else if (days == 1) {
        remainingText = "1 day";
    } else {
        remainingText = days + " days";
    }
    
    // Set the text to the disabled textbox
    etRemainingDays.setText(remainingText);
}
```

**Lines Added:** 26 lines

---

### Change 4: Method Call in showDatePickerDialog()

#### BEFORE
```java
builder.setPositiveButton("Select Date", new android.content.DialogInterface.OnClickListener() {
    @Override
    public void onClick(android.content.DialogInterface dialog, int which) {
        // ... existing code ...
        
        // Format and display the date
        String formattedDate = dateFormat.format(calendar.getTime());
        etTargetDate.setText(formattedDate);

        // Log for debugging
        android.util.Log.d("DatePicker", "Selected date: " + formattedDate + " | Millis: " + calendar.getTimeInMillis());

        dialog.dismiss();
    }
});
```

#### AFTER
```java
builder.setPositiveButton("Select Date", new android.content.DialogInterface.OnClickListener() {
    @Override
    public void onClick(android.content.DialogInterface dialog, int which) {
        // ... existing code ...
        
        // Format and display the date
        String formattedDate = dateFormat.format(calendar.getTime());
        etTargetDate.setText(formattedDate);

        // Calculate and display remaining days
        updateRemainingDays();  ← NEW

        // Log for debugging
        android.util.Log.d("DatePicker", "Selected date: " + formattedDate + " | Millis: " + calendar.getTimeInMillis());

        dialog.dismiss();
    }
});
```

**Lines Added:** 1 line

---

### Change 5: Method Call in loadGoalData()

#### BEFORE
```java
private void loadGoalData() {
    String goalName = getIntent().getStringExtra(EXTRA_GOAL_NAME);
    // ... other code ...
    
    // Set target date
    if (targetDate > 0) {
        calendar.setTimeInMillis(targetDate);
        String formattedDate = dateFormat.format(new Date(targetDate));
        etTargetDate.setText(formattedDate);
    }

    // Set category/goal type
    if (category != null && !category.isEmpty()) {
        spinnerGoalType.setText(category, false);
    }
}
```

#### AFTER
```java
private void loadGoalData() {
    String goalName = getIntent().getStringExtra(EXTRA_GOAL_NAME);
    // ... other code ...
    
    // Set target date
    if (targetDate > 0) {
        calendar.setTimeInMillis(targetDate);
        String formattedDate = dateFormat.format(new Date(targetDate));
        etTargetDate.setText(formattedDate);
        
        // Calculate and display remaining days
        updateRemainingDays();  ← NEW
    }

    // Set category/goal type
    if (category != null && !category.isEmpty()) {
        spinnerGoalType.setText(category, false);
    }
}
```

**Lines Added:** 2 lines

---

## Summary of Changes

| Change | Type | Location | Lines |
|--------|------|----------|-------|
| Layout Addition | XML | activity_add_goal.xml | +19 |
| Field Declaration | Java | AddGoalActivity.java | +1 |
| Field Init | Java | initializeViews() | +1 |
| New Method | Java | updateRemainingDays() | +26 |
| Method Call 1 | Java | showDatePickerDialog() | +1 |
| Method Call 2 | Java | loadGoalData() | +2 |
| **TOTAL** | **Mixed** | **2 Files** | **~50** |

---

## What Each Change Does

### XML Addition
- Adds UI element for remaining days display
- Textbox is disabled (cannot edit)
- Shows gray text (disabled appearance)

### Field Declaration
- Adds Java variable to reference the XML element
- Allows Java code to manipulate the textbox

### Field Initialization
- Connects Java variable to XML layout
- Maps `et_remaining_days` ID to Java variable

### New Method
- Calculates days between target date and today
- Formats result as "Today", "1 day", or "X days"
- Updates the textbox with formatted text

### Method Call 1
- Executes updateRemainingDays() when user selects date
- Updates display instantly after date selection

### Method Call 2
- Executes updateRemainingDays() when loading existing goal
- Shows correct days when editing a goal

---

## Total Impact

- **Files Modified:** 2
- **Lines Added:** ~50
- **New Methods:** 1
- **New Fields:** 1
- **Breaking Changes:** 0
- **Backward Compatibility:** 100% ✅

---

## Build Instructions

After these changes:

```bash
# Clean and build
./gradlew clean build

# If successful:
# BUILD SUCCESSFUL ✅

# If errors:
# Check XML syntax
# Check Java imports
# Verify ID matches between XML and Java
```

---

## Testing Checklist

- [ ] Build completes without errors
- [ ] Open Add Savings Goal screen
- [ ] Select target date 30 days away
- [ ] Verify "Remaining Days" shows "30 days"
- [ ] Try different dates
- [ ] Verify calculations are correct
- [ ] Verify field is disabled (cannot click/edit)

---

**Code Changes Complete! ✅**

