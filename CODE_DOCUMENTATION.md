# Code Documentation - Note Calendar App

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture Design](#architecture-design)
3. [Technology Stack](#technology-stack)
4. [Project Structure](#project-structure)
5. [Core Components](#core-components)
6. [Data Layer](#data-layer)
7. [View Layer](#view-layer)
8. [Helpers & Utilities](#helpers--utilities)
9. [Design System](#design-system)
10. [Features Deep Dive](#features-deep-dive)
11. [Code Walkthrough](#code-walkthrough)
12. [Best Practices](#best-practices)

---

## Project Overview

The Note Calendar App is a comprehensive productivity application built for iOS and macOS using SwiftUI. It combines three essential productivity tools:

- **Calendar**: Visual month view with event management
- **Notes**: Quick note-taking with optional date associations
- **Tasks**: Todo list with priorities and due dates

The app features a modern, glassmorphic dark UI with smooth animations, Core Data persistence, and local notification support.

---

## Architecture Design

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        App Layer                            │
│  (Note_Calender_AppApp.swift, ContentView.swift)            │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────────────────┐
│                    Presentation Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  CalendarView│  │  NotesView   │  │  TasksView   │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │EventCreation │  │ NoteCreation │  │ TaskCreation │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────────────────┐
│                   Business Logic Layer                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │CalendarHelper│  │RecurrenceHelp│  │Notification  │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────┴────────────────────────────────────────┐
│                      Data Layer                             │
│  ┌──────────────────────────────────────────────────┐       │
│  │          CoreDataManager (Singleton)             │       │
│  │  - CRUD Operations                               │       │
│  │  - Search Functions                              │       │
│  │  - Context Management                            │       │
│  └───────────────────┬──────────────────────────────┘       │
│                      │                                      │
│  ┌───────────────────┴──────────────────────────────┐       │
│  │     Persistence Controller (Core Data Stack)     │       │
│  │  - NSPersistentCloudKitContainer                 │       │
│  │  - ViewContext                                   │       │
│  │  - Preview Data                                  │       │
│  └──────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

### Design Patterns

1. **MVVM (Model-View-ViewModel)**

   - Views: SwiftUI views (`CalendarView`, `NoteCreationView`, etc.)
   - ViewModels: `@StateObject` and `@ObservedObject` properties
   - Models: Core Data entities (`CalendarEvent`, `Note`, `TodoItem`)

2. **Singleton Pattern**

   - `CoreDataManager.shared`
   - `CalendarHelper.shared`
   - `RecurrenceHelper.shared`
   - `NotificationManager.shared`
   - `PersistenceController.shared`

3. **Repository Pattern**

   - `CoreDataManager` acts as a repository for all data operations

4. **Observer Pattern**

   - Using Combine's `@Published` and `PassthroughSubject`
   - SwiftUI's built-in observation with `@StateObject` and `@ObservedObject`

5. **Factory Pattern**
   - `RecurrenceHelper` creates virtual event instances for recurring events

---

## Technology Stack

### Core Technologies

- **Language**: Swift 5.9+
- **Framework**: SwiftUI (iOS 14+, macOS 11+)
- **Persistence**: Core Data with CloudKit sync
- **Notifications**: UserNotifications framework
- **Architecture**: MVVM

### Key SwiftUI Features Used

- `@State`, `@StateObject`, `@ObservedObject`
- `@Environment` for dependency injection
- `@AppStorage` for user preferences
- Custom ViewModifiers
- ViewBuilders for reusable components
- Sheet, Alert, ConfirmationDialog presentations

### Core Data Features

- NSPersistentCloudKitContainer
- Fetch requests with predicates
- Batch fetching for performance
- Automatic change merging

---

## Project Structure

```
Note_Calender_App/
├── App Entry
│   ├── Note_Calender_AppApp.swift       # Main app entry point
│   └── ContentView.swift                 # Root view with theme support
│
├── Main Views
│   ├── MainTabView.swift                 # Tab navigation container
│   ├── CalendarView.swift                # Calendar grid view
│   ├── EventsListView.swift              # Events list view
│   ├── NotesListView.swift               # Notes list view
│   ├── TasksListView.swift               # Tasks list view
│   └── SettingsView.swift                # App settings
│
├── Creation/Edit Views
│   ├── EventCreationView.swift           # Create/edit events
│   ├── NoteCreationView.swift            # Create/edit notes
│   ├── TaskCreationView.swift            # Create/edit tasks
│   ├── DayView.swift                     # Day detail view
│   └── NoteDetailView.swift              # Note detail view
│
├── Data Layer
│   ├── Persistence.swift                 # Core Data stack
│   ├── CoreDataManager.swift             # CRUD operations manager
│   └── Note_Calender_App.xcdatamodeld    # Core Data model
│
├── Business Logic
│   ├── CalendarHelper.swift              # Calendar utilities
│   ├── RecurrenceHelper.swift            # Recurring events logic
│   └── NotificationManager.swift         # Local notifications
│
├── UI Components
│   ├── ModernDesignSystem.swift          # Design tokens & styles
│   ├── ModernFormComponents.swift        # Reusable form components
│   └── ModernNoteCard.swift              # Note card component
│
└── Utilities
    ├── Extensions.swift                  # Color, Date, String, View extensions
    └── ErrorHandling.swift               # Error types & handling
```

---

## Core Components

### 1. App Entry Point

#### `Note_Calender_AppApp.swift`

The main entry point of the application.

```swift
@main
struct Note_Calender_AppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext,
                            persistenceController.container.viewContext)
        }
    }
}
```

**Key Points:**

- Uses `@main` attribute to mark app entry
- Initializes persistence controller
- Injects Core Data context into SwiftUI environment

#### `ContentView.swift`

Root view that wraps the main tab view with theme support.

```swift
struct ContentView: View {
    @AppStorage("colorSchemePreference") private var colorSchemePreference = 0

    var body: some View {
        MainTabView()
            .preferredColorScheme(colorScheme)
    }
}
```

**Key Points:**

- Manages app-wide theme preference
- Uses `@AppStorage` for persistent user preferences
- Wraps `MainTabView` with theme settings

---

## Data Layer

### 1. Core Data Stack (`Persistence.swift`)

Manages the Core Data persistent store using `NSPersistentCloudKitContainer`.

**Key Features:**

- CloudKit integration for data sync across devices
- In-memory store for previews/testing
- Automatic merge of changes from parent context
- Preview data generation with sample entities

**Structure:**

```swift
struct PersistenceController {
    static let shared = PersistenceController()
    static let preview: PersistenceController // For SwiftUI previews

    let container: NSPersistentCloudKitContainer

    init(inMemory: Bool = false)
}
```

**Usage:**

```swift
// Access shared instance
let context = PersistenceController.shared.container.viewContext

// Use preview instance in SwiftUI previews
#Preview {
    CalendarView()
        .environment(\.managedObjectContext,
                    PersistenceController.preview.container.viewContext)
}
```

### 2. CoreDataManager (`CoreDataManager.swift`)

Singleton manager providing a unified interface for all CRUD operations.

**Architecture:**

- Singleton pattern for global access
- ObservableObject for SwiftUI integration
- Centralized error handling
- Batch fetching for performance

**Key Methods:**

#### Calendar Events

```swift
// Create
func createCalendarEvent(title: String, startDate: Date, endDate: Date, ...) -> CalendarEvent

// Read
func fetchAllCalendarEvents() -> [CalendarEvent]
func fetchCalendarEvents(from: Date, to: Date) -> [CalendarEvent]
func fetchCalendarEvents(for date: Date) -> [CalendarEvent]

// Update
func updateCalendarEvent(_ event: CalendarEvent, title: String, ...)

// Delete (inherited)
func deleteObject(_ object: NSManagedObject)

// Search
func searchCalendarEvents(query: String) -> [CalendarEvent]
```

#### Notes

```swift
// Create
func createNote(title: String?, content: String, ...) -> Note

// Read
func fetchAllNotes() -> [Note]

// Update
func updateNote(_ note: Note, title: String?, content: String, ...)

// Search
func searchNotes(query: String) -> [Note]
```

#### Todo Items

```swift
// Create
func createTodoItem(title: String, dueDate: Date?, ...) -> TodoItem

// Read
func fetchAllTodoItems() -> [TodoItem]
func fetchTodoItems(for date: Date) -> [TodoItem]
func fetchTodoItems(from: Date, to: Date) -> [TodoItem]

// Update
func updateTodoItem(_ todo: TodoItem, title: String, ...)
func updateTodoCompletion(_ todo: TodoItem, isCompleted: Bool)

// Search
func searchTodoItems(query: String) -> [TodoItem]
```

**Error Handling:**

- Uses custom `AppError` enum
- Publishes errors via `@Published var lastError`
- Views display errors using `.errorAlert()` modifier

**Performance Optimizations:**

- Batch fetching with `fetchBatchSize = 20`
- Efficient predicates for date range queries
- Sorted fetch requests to minimize sorting in views

### 3. Data Models

#### CalendarEvent

- `id: String` - UUID identifier
- `title: String` - Event title
- `startDate: Date` - Event start time
- `endDate: Date` - Event end time
- `location: String?` - Optional location
- `category: String?` - Category (Work, Personal, Health, Other)
- `colorCode: String?` - Hex color code
- `notes: String?` - Additional notes
- `createdDate: Date` - Creation timestamp
- `modifiedDate: Date` - Last modified timestamp
- `isRecurring: Bool` - Whether event repeats
- `recurrencePattern: String?` - Pattern (Daily, Weekly, Monthly, Yearly)
- `recurrenceEndDate: Date?` - When recurrence ends

#### Note

- `id: String` - UUID identifier
- `title: String?` - Optional title
- `content: String` - Note content
- `associatedDate: Date?` - Optional date association
- `isPinned: Bool` - Pin status
- `tags: String?` - Comma-separated tags
- `createdDate: Date` - Creation timestamp
- `modifiedDate: Date` - Last modified timestamp

#### TodoItem

- `id: String` - UUID identifier
- `title: String` - Task title
- `dueDate: Date?` - Optional due date
- `priority: Int16` - Priority (1=Low, 2=Medium, 3=High)
- `category: String?` - Optional category
- `notes: String?` - Additional notes
- `isCompleted: Bool` - Completion status
- `completedDate: Date?` - Completion timestamp
- `isRecurring: Bool` - Whether task repeats
- `recurrencePattern: String?` - Recurrence pattern
- `createdDate: Date` - Creation timestamp

---

## View Layer

### 1. MainTabView

Tab-based navigation container with 5 tabs:

1. **Calendar** - Month view with events and tasks
2. **Events** - List of all events
3. **Notes** - List of all notes
4. **Tasks** - List of all tasks
5. **Settings** - App configuration

**Features:**

- Custom tab bar appearance with dark theme
- Smooth tab transitions with animations
- Selected tab state management
- Custom icon styling for selected/unselected states

### 2. CalendarView

Month-grid calendar with interactive day cells.

**Key Features:**

- 7-column grid layout (Sunday to Saturday)
- Navigation between months
- Visual indicators for events (circles) and tasks (squares)
- Today highlighting
- Selected date highlighting
- Hover effects on desktop
- Press animations
- Action sheet for date selection (Add Event, Add Task, View Day)
- Batch loading of month data for performance

**Architecture:**

```swift
struct CalendarView: View {
    @StateObject private var coreDataManager = CoreDataManager.shared
    @StateObject private var calendarHelper = CalendarHelper.shared

    @State private var currentDate = Date()
    @State private var selectedDate: Date?
    @State private var monthEvents: [CalendarEvent] = []
    @State private var monthTodos: [TodoItem] = []

    // Grid layout with 42 cells (6 rows × 7 days)
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
}
```

**Performance Optimization:**

- Batch fetches events/todos for entire visible range (including adjacent months)
- Filters in memory rather than multiple Core Data queries
- LazyVGrid for efficient rendering

### 3. Creation Views

#### EventCreationView

Form for creating/editing calendar events.

**Sections:**

1. Event Details (title, dates, location, category)
2. Color Selection (9 preset colors)
3. Notes (additional details)
4. Recurrence (pattern and end date)

**Validation:**

- Title required
- End date must be after start date
- Save button disabled until valid

**Features:**

- Color picker with visual selection feedback
- Date/time pickers with validation
- Category dropdown
- Recurrence options with end date management
- Auto-schedules notifications 15 minutes before event

#### NoteCreationView

Form for creating/editing notes.

**Sections:**

1. Note Details (title, pin status, date association)
2. Content (main text editor)
3. Tags (comma-separated)

**Features:**

- Optional title
- Pin toggle for important notes
- Optional date association
- Large text editor with placeholder
- Tag support for organization
- Save disabled until content is provided

#### TaskCreationView

Form for creating/editing tasks.

**Sections:**

1. Task Details (title, due date)
2. Priority (Low/Medium/High with visual indicators)
3. Category
4. Notes

**Features:**

- Priority selection with color coding (Green/Orange/Red)
- Optional due date
- Category text field
- Notes text editor
- Auto-schedules notifications 30 minutes before due date

### 4. List Views

#### EventsListView

Displays all events sorted by date.

**Features:**

- Search functionality
- Filter by upcoming/past
- Swipe-to-delete
- Tap to edit
- Visual indicators (color, time, location)

#### NotesListView

Displays all notes with pinned notes at top.

**Features:**

- Search across title and content
- Pinned notes always on top
- Preview of content
- Date badges
- Swipe-to-delete
- Tap to view/edit

#### TasksListView

Displays tasks sorted by completion, priority, and due date.

**Features:**

- Search functionality
- Filter (All/Active/Completed)
- Priority indicators
- Checkbox for completion
- Overdue highlighting
- Swipe-to-delete
- Tap to edit

---

## Helpers & Utilities

### 1. CalendarHelper

Provides calendar calculation and date formatting utilities.

**Date Calculations:**

- `numberOfDaysInMonth(for:)` - Days in month
- `firstDayOfMonthWeekday(for:)` - First weekday of month
- `dateForGridPosition(_:firstDayWeekday:in:)` - Date for calendar grid position
- `previousMonth(for:)`, `nextMonth(for:)` - Month navigation
- `datesInWeek(containing:)` - All dates in week
- `datesInMonth(containing:)` - All dates in month

**Date Comparison:**

- `isToday(_:)`, `isYesterday(_:)`, `isTomorrow(_:)`
- `isSameDay(_:_:)`, `isSameMonth(_:_:)`

**Date Components:**

- `day(from:)`, `month(from:)`, `year(from:)`, `weekday(from:)`

**Formatting:**

- `monthYearString(for:)` - "January 2024"
- `dateString(for:)` - "Jan 15, 2024"
- `timeString(for:)` - "2:30 PM"
- `dateTimeString(for:)` - "Jan 15, 2024 at 2:30 PM"

**Time Calculations:**

- `startOfDay(for:)`, `endOfDay(for:)`
- `durationInMinutes(from:to:)`, `durationInHours(from:to:)`

### 2. RecurrenceHelper

Handles recurring event logic and instance generation.

**Recurrence Patterns:**

```swift
enum RecurrencePattern: String, CaseIterable {
    case daily, weekly, monthly, yearly
}
```

**Key Functions:**

- `generateOccurrences(for:from:to:)` - Generate all occurrences in date range
- `nextOccurrence(after:pattern:)` - Calculate next occurrence
- `isOccurrence(date:of:)` - Check if date matches recurrence pattern
- `recurrenceDescription(pattern:endDate:)` - Human-readable description

**Algorithm:**

```swift
// Generates recurring dates based on pattern
func generateOccurrences(for event: CalendarEvent,
                        from startDate: Date,
                        to endDate: Date) -> [Date] {
    var occurrences: [Date] = []
    var currentDate = event.startDate

    while currentDate <= min(recurrenceEnd, endDate) {
        if currentDate >= startDate && currentDate <= endDate {
            occurrences.append(currentDate)
        }
        currentDate = nextOccurrence(after: currentDate, pattern: pattern)
    }

    return occurrences
}
```

### 3. NotificationManager

Manages local notifications for events and tasks.

**Authorization:**

- `requestPermission(completion:)` - Request notification permissions
- `checkAuthorizationStatus()` - Check current status

**Scheduling:**

- `scheduleNotification(for event:minutesBefore:)` - Schedule event notification
- `scheduleNotification(for todo:minutesBefore:)` - Schedule task notification

**Cancellation:**

- `cancelNotification(for eventId:)` - Cancel event notification
- `cancelTodoNotification(for todoId:)` - Cancel task notification
- `cancelAllNotifications()` - Cancel all pending

**Notification Content:**

- Events: "Upcoming Event" with title and location
- Tasks: "Task Due Soon" with priority indicator
- Both include user info for deep linking

**Notification Categories:**

- `EVENT_NOTIFICATION` - View Event, Snooze actions
- `TODO_NOTIFICATION` - Mark Complete, Snooze actions

### 4. ErrorHandling

Centralized error management system.

**Error Types:**

```swift
enum AppError: LocalizedError {
    case saveFailure(String)
    case fetchFailure(String)
    case deleteFailure(String)
    case invalidData(String)
    case importFailure(String)
    case exportFailure(String)
    case notificationPermissionDenied
    case unknown(Error)
}
```

**ErrorAlertItem:**

- Identifiable wrapper for errors
- Provides title, message, recovery suggestions

**Usage:**

```swift
// In CoreDataManager
@Published var lastError: ErrorAlertItem?

// In view
.errorAlert(errorItem: $coreDataManager.lastError)
```

---

## Design System

### ModernDesignSystem.swift

Comprehensive design token system ensuring visual consistency.

**Color Palette:**

```swift
struct ModernColors {
    // Backgrounds
    static let backgroundDark = Color(hex: "#1a1a1a")
    static let backgroundDarkSecondary = Color(hex: "#252525")

    // Accent Colors
    static let primaryBlue = Color(hex: "#4A9EFF")
    static let primaryPurple = Color(hex: "#8B5CF6")
    static let primaryGreen = Color(hex: "#10B981")
    static let primaryOrange = Color(hex: "#FB923C")
    static let primaryRed = Color(hex: "#EF4444")
    static let primaryYellow = Color(hex: "#F59E0B")

    // Glassmorphism
    static let glassDark = Color.white.opacity(0.05)
    static let glassLight = Color.white.opacity(0.1)
    static let glassBorder = Color.white.opacity(0.15)
}
```

**Design Constants:**

```swift
struct DesignConstants {
    // Corner Radius
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 16

    // Spacing
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 12
    static let spacingL: CGFloat = 16

    // Animation
    static let animationDuration: Double = 0.3
    static let springAnimation = Animation.spring(response: 0.3, dampingFraction: 0.7)
}
```

**Gradients:**

- `backgroundGradient` - Main background
- `cardGradient` - Glassmorphic cards
- `blueGradient`, `purpleGradient`, `greenGradient` - Accent gradients

**Custom View Modifiers:**

- `GlassmorphicCard` - Glassmorphism effect
- `ModernButton` - Gradient button style
- `ScaleButtonStyle` - Press animation
- `HoverScaleEffect` - Hover animation (macOS)

**View Extensions:**

```swift
.glassmorphicCard() // Apply glassmorphism
.modernButton() // Apply button style
.hoverScale() // Add hover effect
.cardShadow() // Add shadow
```

### ModernFormComponents.swift

Reusable form components with consistent styling.

**Components:**

1. **ModernFormSection**

   - Section container with icon and title
   - Gradient icon background
   - Glassmorphic card styling

2. **ModernTextField**

   - Styled text input
   - Glassmorphic background
   - Placeholder support

3. **ModernTextEditor**

   - Multi-line text input
   - Placeholder overlay
   - Minimum height constraint

4. **ModernToggle**

   - Switch with icon
   - Custom tint color
   - Glassmorphic background

5. **ModernDatePicker**

   - Date/time picker with icon
   - Compact style
   - Custom tint color

6. **ModernCategoryPicker**

   - Dropdown menu for categories
   - Custom tint color

7. **ModernRecurrencePicker**

   - Recurrence pattern selector
   - All patterns available

8. **ModernRecurrenceEndDate**
   - Optional end date selector
   - Set/Change/Clear actions
   - Compact date picker

**Usage Example:**

```swift
ModernFormSection(title: "Event Details",
                 icon: "calendar",
                 gradientColors: [.purple, .blue]) {
    VStack(spacing: 20) {
        ModernTextField(title: "Title", text: $title, placeholder: "Enter title...")
        ModernDatePicker(title: "Date", selection: $date, icon: "calendar")
        ModernToggle(title: "All Day", isOn: $isAllDay, icon: "sun.max")
    }
}
```

---

## Features Deep Dive

### 1. Calendar Grid Rendering

The calendar uses a 7×6 grid (42 cells) to display a month with adjacent dates.

**Algorithm:**

```swift
// Calculate first day of month's weekday (1=Sunday, 7=Saturday)
let firstDayWeekday = calendarHelper.firstDayOfMonthWeekday(for: currentDate)

// For each grid position (0-41)
for index in 0..<42 {
    // Calculate day of month
    let dayOfMonth = index - (firstDayWeekday - 1) + 1

    // Check if valid date in current month
    if dayOfMonth >= 1 && dayOfMonth <= numberOfDaysInMonth {
        // Render date with events/todos
    } else {
        // Empty cell or adjacent month date
    }
}
```

**Event/Todo Indicators:**

- Events: Circles with event color
- Tasks: Rounded squares (gray if completed, orange if active)
- Shows up to 3 indicators
- "+N" label if more than 3 items

### 2. Recurring Events

Events can repeat daily, weekly, monthly, or yearly.

**Implementation:**

- Base event stored in Core Data
- Virtual instances generated on-demand
- `RecurrenceHelper` calculates occurrences
- Respects recurrence end date

**Pattern Matching:**

```swift
// Daily: Every day
// Weekly: Same weekday each week
// Monthly: Same day of month
// Yearly: Same month and day
```

**Editing Recurring Events:**

- Currently edits the template event
- Future enhancement: Edit single occurrence vs. all occurrences

### 3. Local Notifications

**Event Notifications:**

- Scheduled 15 minutes before start time
- Title: "Upcoming Event"
- Body: Event title
- Subtitle: Location (if set)

**Task Notifications:**

- Scheduled 30 minutes before due date
- Title: "Task Due Soon"
- Body: Task title
- Subtitle: Priority level

**Notification Actions:**

- Events: View Event, Snooze (10 min)
- Tasks: Mark Complete, Snooze (30 min)

**Lifecycle:**

- Created when event/task is created
- Cancelled when event/task is deleted
- Updated when event/task is edited (future enhancement)

### 4. Search Functionality

**Implementation:**

- Core Data predicates with case-insensitive contains
- Searches across multiple fields
- Real-time results

**Search Fields:**

- Events: title, location, notes
- Notes: title, content
- Tasks: title, notes

**Example:**

```swift
let predicate = NSPredicate(
    format: "title CONTAINS[cd] %@ OR content CONTAINS[cd] %@",
    query, query
)
```

### 5. Glassmorphism UI

Modern design technique using transparency, blur, and gradients.

**Implementation:**

```swift
RoundedRectangle(cornerRadius: 16)
    .fill(LinearGradient(
        colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    ))
    .overlay(
        RoundedRectangle(cornerRadius: 16)
            .stroke(Color.white.opacity(0.15), lineWidth: 1)
    )
    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
```

**Effects:**

- Semi-transparent backgrounds
- Subtle gradients
- Border highlights
- Soft shadows
- Backdrop blur (implicit in SwiftUI)

---

## Code Walkthrough

### Creating an Event: Step-by-Step

1. **User opens calendar and taps a date**

   ```swift
   // CalendarView.swift
   CalendarDayCell(...) {
       selectedDate = date
       showingDateActionSheet = true
   }
   ```

2. **User selects "Add Event" from action sheet**

   ```swift
   .confirmationDialog(...) { date in
       Button {
           showingEventCreation = true
       } label: {
           Label("Add Event", systemImage: "calendar.badge.plus")
       }
   }
   ```

3. **EventCreationView sheet appears**

   ```swift
   .sheet(isPresented: $showingEventCreation) {
       EventCreationView(selectedDate: selectedDate ?? currentDate)
   }
   ```

4. **User fills in event details**

   ```swift
   // State variables updated via bindings
   @State private var title = ""
   @State private var startDate = Date()
   @State private var endDate = Date().addingTimeInterval(3600)
   // ... etc
   ```

5. **User taps Save button**

   ```swift
   Button("Save") { saveEvent() }
       .disabled(!isSaveEnabled)

   private var isSaveEnabled: Bool {
       !title.isEmpty && isDateRangeValid
   }
   ```

6. **Event is created in Core Data**

   ```swift
   private func saveEvent() {
       _ = coreDataManager.createCalendarEvent(
           title: title,
           startDate: startDate,
           endDate: endDate,
           location: location.isEmpty ? nil : location,
           category: category,
           colorCode: selectedColorHex,
           notes: notes.isEmpty ? nil : notes,
           isRecurring: isRecurring,
           recurrencePattern: isRecurring ? recurrencePattern.rawValue : nil,
           recurrenceEndDate: isRecurring ? recurrenceEndDate : nil
       )
       dismiss()
   }
   ```

7. **CoreDataManager creates entity and saves**

   ```swift
   func createCalendarEvent(...) -> CalendarEvent {
       let event = CalendarEvent(context: viewContext)
       event.id = UUID().uuidString
       event.title = title
       // ... set all properties

       saveContext() // Persists to Core Data

       // Schedule notification
       NotificationManager.shared.scheduleNotification(for: event, minutesBefore: 15)

       return event
   }
   ```

8. **Context save triggers UI update**

   ```swift
   func saveContext() {
       if viewContext.hasChanges {
           try viewContext.save()
           objectWillChange.send() // Notifies observers
       }
   }
   ```

9. **Calendar view automatically updates**
   - SwiftUI observes Core Data context changes
   - View re-renders with new event
   - Event appears in calendar grid

### Loading Calendar Data: Performance Optimization

1. **User navigates to calendar view**

   ```swift
   var body: some View {
       ...
       .onAppear { loadMonthData() }
       .onChange(of: currentDate) { _, _ in loadMonthData() }
   }
   ```

2. **Calculate visible date range**

   ```swift
   private func loadMonthData() {
       isLoading = true

       // Get month boundaries
       let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentDate))
       let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)

       // Extend range for visible adjacent dates
       let firstDayWeekday = calendarHelper.firstDayOfMonthWeekday(for: currentDate)
       let daysInMonth = calendarHelper.numberOfDaysInMonth(for: currentDate)

       let daysBefore = firstDayWeekday - 1
       let daysAfter = 42 - daysBefore - daysInMonth

       let rangeStart = calendar.date(byAdding: .day, value: -daysBefore, to: startOfMonth)
       let rangeEnd = calendar.date(byAdding: .day, value: daysAfter, to: endOfMonth)
   ```

3. **Single batch fetch for all data**

   ```swift
       // One fetch for all events in range
       monthEvents = coreDataManager.fetchCalendarEvents(from: rangeStart, to: rangeEnd)

       // One fetch for all todos in range
       monthTodos = coreDataManager.fetchTodoItems(from: rangeStart, to: rangeEnd)

       isLoading = false
   }
   ```

4. **Filter in memory during rendering**
   ```swift
   private func eventsForDate(_ date: Date) -> [CalendarEvent] {
       let calendar = Calendar.current
       return monthEvents.filter { event in
           guard let eventDate = event.startDate else { return false }
           return calendar.isDate(eventDate, inSameDayAs: date)
       }
   }
   ```

**Why This is Efficient:**

- Only 2 Core Data queries per month (vs. 42 queries for each day)
- Predicates are simple date range checks
- Filtering in memory is fast for small datasets
- Lazy grid rendering only creates visible cells

---

## Best Practices

### 1. State Management

**Use appropriate property wrappers:**

```swift
@State // View-local state
@StateObject // View-owned ObservableObject
@ObservedObject // Passed-in ObservableObject
@Environment // Injected dependencies
@AppStorage // Persisted user defaults
```

**Avoid:**

- Making every variable `@State`
- Creating multiple sources of truth
- Unnecessary `@Published` properties

### 2. Core Data

**Best practices used:**

- Batch size limits for fetch requests
- Predicates for filtering at database level
- Centralized context management
- Automatic change merging
- Error handling for all operations

**Avoid:**

- Fetching all data and filtering in code
- Multiple contexts without proper merging
- Force unwrapping fetch results
- Saving context on every change

### 3. SwiftUI Views

**Keep views small and focused:**

```swift
// Good: Extracted subviews
var body: some View {
    VStack {
        headerView
        contentView
        footerView
    }
}

private var headerView: some View { ... }
private var contentView: some View { ... }
private var footerView: some View { ... }
```

**Use ViewBuilders for reusable components:**

```swift
struct ModernFormSection<Content: View>: View {
    let content: () -> Content

    init(..., @ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }
}
```

### 4. Performance

**Optimization techniques used:**

- Lazy loading with `LazyVGrid`, `LazyVStack`
- Batch fetching from Core Data
- In-memory filtering for small datasets
- Debouncing search input
- Conditional view updates with `Equatable`

### 5. Error Handling

**Comprehensive error handling:**

```swift
do {
    try viewContext.save()
} catch {
    let appError = AppError.saveFailure(error.localizedDescription)
    lastError = ErrorAlertItem(error: appError)
}
```

**User-friendly error messages:**

- Clear description of what went wrong
- Recovery suggestions
- No technical jargon

### 6. Accessibility

**Practices to add:**

- VoiceOver labels
- Dynamic Type support
- High contrast mode support
- Keyboard navigation

### 7. Testing

**Testable architecture:**

- Dependency injection via `@Environment`
- Protocol-based abstractions
- Preview data generators
- In-memory Core Data for tests

---

## Future Enhancements

### Planned Features

1. **Widgets** - Home screen widgets for quick glance
2. **Export/Import** - JSON/CSV export and import
3. **Cloud Sync** - Full iCloud sync implementation
4. **Attachments** - Add photos/files to events and notes
5. **Themes** - Light mode and custom themes
6. **Collaboration** - Share events with other users
7. **Siri Integration** - Voice commands
8. **Apple Watch App** - Companion watchOS app
9. **Recurring Task Completion** - Smart handling of recurring tasks
10. **Advanced Search** - Filters, saved searches

### Code Improvements

1. **Unit Tests** - Comprehensive test coverage
2. **UI Tests** - Automated UI testing
3. **Performance Profiling** - Instruments analysis
4. **Accessibility Audit** - Full VoiceOver support
5. **Localization** - Multi-language support
6. **Documentation** - Inline documentation for all public APIs
7. **Modularization** - Swift Packages for reusable components

---

## Troubleshooting

### Common Issues

**Events not appearing in calendar:**

- Check Core Data fetch predicate
- Verify date components calculation
- Ensure `startDate` is set correctly

**Notifications not firing:**

- Check notification permissions
- Verify notification is scheduled for future date
- Check system notification settings

**Performance issues:**

- Profile with Instruments
- Check fetch batch sizes
- Verify lazy loading is working
- Reduce expensive view computations

**Core Data errors:**

- Check model schema matches code
- Verify migrations if model changed
- Reset simulator data if corrupted

---

## Conclusion

The Note Calendar App demonstrates modern iOS/macOS development practices with SwiftUI and Core Data. The architecture is scalable, maintainable, and follows Apple's recommended patterns. The design system ensures visual consistency, and the modular structure makes adding features straightforward.

Key strengths:

- Clean separation of concerns (MVVM)
- Centralized data management
- Reusable UI components
- Performance-optimized data loading
- Modern glassmorphic design
- Comprehensive error handling

This codebase serves as a solid foundation for a production-ready productivity application.

---

**Last Updated**: October 19, 2025
**Version**: 1.0
**Author**: Soham Mahesh Naik
