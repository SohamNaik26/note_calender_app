# 📅 Note Calendar App

<p align="center">
  <img src="https://img.shields.io/badge/Platform-iOS%20%7C%20macOS-blue" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.9+-orange" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-3.0+-green" alt="SwiftUI">
  <img src="https://img.shields.io/badge/License-MIT-yellow" alt="License">
</p>

A beautiful, modern productivity app that combines a calendar, notes, and tasks into one seamless experience. Built with SwiftUI and Core Data, featuring a stunning glassmorphic dark UI with smooth animations.

## ✨ Features

### 📆 Calendar

- **Interactive Month View** - Beautiful 7-column grid with smooth navigation
- **Visual Event Indicators** - Color-coded circles show events at a glance
- **Task Integration** - See your tasks alongside calendar events
- **Quick Actions** - Tap any date to add events, tasks, or view details
- **Today Highlighting** - Instantly see the current date with glow effects

### 📝 Notes

- **Quick Note-Taking** - Capture thoughts instantly with minimal friction
- **Pin Important Notes** - Keep key notes at the top of your list
- **Date Association** - Link notes to specific dates for context
- **Tag Support** - Organize with comma-separated tags
- **Search** - Find notes instantly by searching title or content

### ✅ Tasks

- **Priority Levels** - Color-coded Low/Medium/High priorities
- **Due Date Management** - Optional due dates with calendar integration
- **Completion Tracking** - Check off tasks and see completion dates
- **Categories** - Organize tasks by work, personal, etc.
- **Smart Sorting** - Incomplete tasks appear first, sorted by priority

### 🔔 Notifications

- **Event Reminders** - Get notified 15 minutes before events
- **Task Reminders** - Receive alerts 30 minutes before due dates
- **Smart Actions** - Mark complete or snooze directly from notifications

### 🔁 Recurring Events

- **Multiple Patterns** - Daily, weekly, monthly, or yearly recurrence
- **End Date Control** - Set when recurrence should stop
- **Automatic Generation** - Future occurrences appear automatically

### 🎨 Modern Design

- **Glassmorphic UI** - Stunning glass-like transparency effects
- **Dark Theme** - Easy on the eyes with a beautiful dark aesthetic
- **Smooth Animations** - Spring animations and hover effects throughout
- **Color Customization** - 9 beautiful preset colors for events
- **Responsive Layout** - Works perfectly on iPhone, iPad, and Mac

## 🚀 Getting Started

### Requirements

- **iOS 14.0+** or **macOS 11.0+**
- **Xcode 15.0+**
- **Swift 5.9+**

### Installation

1. **Clone the repository**

   ```bash
   git clone https://github.com/yourusername/note-calendar-app.git
   cd note-calendar-app
   ```

2. **Open in Xcode**

   ```bash
   open Note_Calender_App.xcodeproj
   ```

3. **Build and Run**
   - Select your target device (iPhone, iPad, or Mac)
   - Press `⌘ + R` to build and run
   - The app will launch with sample data in preview mode

### First Launch

On first launch:

1. Grant notification permissions for event and task reminders
2. Explore the sample data to understand features
3. Tap the `+` button to create your first event or task
4. Navigate tabs at the bottom to switch between views

## 📱 Usage

### Creating an Event

1. Open the **Calendar** tab
2. Tap the `+` button or tap a date in the calendar grid
3. Select "Add Event" from the action sheet
4. Fill in event details:
   - Title (required)
   - Start and end dates
   - Location (optional)
   - Category (Personal, Work, Health, Other)
   - Color (9 preset colors)
   - Notes
   - Recurrence settings
5. Tap **Save**

### Creating a Note

1. Open the **Notes** tab
2. Tap the `+` button
3. Enter your note:
   - Title (optional)
   - Content (required)
   - Toggle "Pin Note" for important notes
   - Toggle "Associate with Date" to link to a calendar date
   - Add tags for organization
4. Tap **Save**

### Creating a Task

1. Open the **Tasks** tab
2. Tap the `+` button
3. Enter task details:
   - Title (required)
   - Due date (optional)
   - Priority (Low/Medium/High)
   - Category (optional)
   - Notes (optional)
4. Tap **Save**

### Managing Items

- **Edit**: Tap any event, note, or task to edit
- **Delete**: Swipe left on any item and tap Delete
- **Complete Task**: Tap the checkbox on a task
- **Search**: Use the search bar in list views to find items
- **Filter**: Use filter buttons in Tasks view (All/Active/Completed)

## 🏗️ Architecture

The app follows the **MVVM (Model-View-ViewModel)** architecture pattern:

```
┌─────────────────────────────────────────┐
│          Presentation Layer              │
│  (SwiftUI Views + ViewModels)           │
└──────────────┬──────────────────────────┘
               │
┌──────────────┴──────────────────────────┐
│         Business Logic Layer             │
│  (Helpers & Managers)                    │
└──────────────┬──────────────────────────┘
               │
┌──────────────┴──────────────────────────┐
│            Data Layer                    │
│  (Core Data + CloudKit)                  │
└─────────────────────────────────────────┘
```

### Key Components

- **CoreDataManager** - Centralized CRUD operations singleton
- **NotificationManager** - Local notification scheduling and management
- **CalendarHelper** - Calendar calculations and date formatting
- **RecurrenceHelper** - Recurring event logic
- **ModernDesignSystem** - Design tokens and reusable styles
- **ModernFormComponents** - Reusable form UI components

### Data Models

- **CalendarEvent** - Events with dates, locations, categories, and recurrence
- **Note** - Notes with optional titles, dates, tags, and pin status
- **TodoItem** - Tasks with due dates, priorities, and completion tracking

## 🎨 Design System

The app uses a comprehensive design system with:

- **Color Palette** - Carefully chosen colors for dark mode
- **Spacing** - Consistent spacing scale (8pt grid)
- **Typography** - SF Pro system font with semantic sizing
- **Components** - Reusable UI components with consistent styling
- **Animations** - Spring animations for delightful interactions

### Color Scheme

- Background: `#1a1a1a` → `#252525` gradient
- Accent Blue: `#4A9EFF`
- Accent Purple: `#8B5CF6`
- Accent Green: `#10B981`
- Accent Orange: `#FB923C`
- Accent Red: `#EF4444`

## 📂 Project Structure

```
Note_Calender_App/
├── App Entry
│   ├── Note_Calender_AppApp.swift
│   └── ContentView.swift
├── Views/
│   ├── MainTabView.swift
│   ├── CalendarView.swift
│   ├── EventsListView.swift
│   ├── NotesListView.swift
│   ├── TasksListView.swift
│   ├── EventCreationView.swift
│   ├── NoteCreationView.swift
│   ├── TaskCreationView.swift
│   ├── DayView.swift
│   ├── NoteDetailView.swift
│   └── SettingsView.swift
├── Data/
│   ├── Persistence.swift
│   ├── CoreDataManager.swift
│   └── Note_Calender_App.xcdatamodeld
├── Helpers/
│   ├── CalendarHelper.swift
│   ├── RecurrenceHelper.swift
│   └── NotificationManager.swift
├── UI Components/
│   ├── ModernDesignSystem.swift
│   ├── ModernFormComponents.swift
│   └── ModernNoteCard.swift
└── Utilities/
    ├── Extensions.swift
    └── ErrorHandling.swift
```

## 🛠️ Tech Stack

- **Language**: Swift 5.9+
- **Framework**: SwiftUI 3.0+
- **Persistence**: Core Data with CloudKit integration
- **Notifications**: UserNotifications framework
- **Platform**: iOS 14+ & macOS 11+

## 📖 Documentation

For detailed code documentation, architecture diagrams, and implementation details, see:

- [CODE_DOCUMENTATION.md](CODE_DOCUMENTATION.md) - Comprehensive technical documentation
- [MODERN_DESIGN_SUMMARY.md](MODERN_DESIGN_SUMMARY.md) - Design system details

## 🔮 Roadmap

### Version 1.1

- [ ] Light mode theme
- [ ] Custom color themes
- [ ] Export/import data (JSON/CSV)
- [ ] Event attachments (photos, files)

### Version 1.2

- [ ] Home screen widgets
- [ ] Apple Watch companion app
- [ ] Siri shortcuts integration
- [ ] Collaborative event sharing

### Version 2.0

- [ ] AI-powered smart scheduling
- [ ] Natural language input
- [ ] Advanced analytics and insights
- [ ] Cross-platform sync (web app)

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development Guidelines

- Follow Swift API Design Guidelines
- Maintain SwiftUI best practices
- Add unit tests for business logic
- Update documentation for new features
- Ensure backward compatibility

## 🐛 Bug Reports

Found a bug? Please open an issue with:

- Clear description of the bug
- Steps to reproduce
- Expected vs actual behavior
- Screenshots (if applicable)
- Device and iOS/macOS version

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Soham Mahesh Naik**

- GitHub: [@yourusername](https://github.com/yourusername)
- Email: your.email@example.com

## 🙏 Acknowledgments

- SwiftUI community for inspiration and guidance
- Apple's Human Interface Guidelines for design principles
- Open source contributors for various techniques and patterns

## 📊 Stats

- **Lines of Code**: ~5,000+
- **Files**: 25+
- **Views**: 15+
- **Helper Classes**: 5
- **Core Data Entities**: 3
- **Custom Components**: 10+

## 💡 Tips & Tricks

### Power User Features

- **Quick Add**: Long-press the `+` button to skip action sheet
- **Date Navigation**: Swipe left/right on month header for faster navigation
- **Bulk Selection**: Hold shift to select multiple items (future feature)
- **Keyboard Shortcuts**: Use `⌘ + N` for new items (macOS)

### Performance Tips

- The app caches calendar data for smooth scrolling
- Search is optimized with Core Data predicates
- Lazy loading prevents memory issues with large datasets

### Customization

- Change default notification times in Settings
- Customize event color associations by category
- Set default event duration and category

## 🔧 Troubleshooting

### Notifications Not Working

1. Check Settings > Notifications > Note Calendar App
2. Ensure notifications are enabled
3. Verify notification permissions in app

### Data Not Syncing

1. Ensure iCloud is enabled
2. Check iCloud storage availability
3. Sign out and back into iCloud

### Performance Issues

1. Restart the app
2. Clear old completed tasks
3. Archive old notes and events

## 📸 Screenshots

> Add screenshots here showcasing:
>
> - Calendar month view with events
> - Event creation screen
> - Notes list view
> - Task list with priorities
> - Dark theme glassmorphic UI

---

<p align="center">
  Made with ❤️ using SwiftUI
</p>

<p align="center">
  <b>If you like this project, please give it a ⭐️!</b>
</p>
