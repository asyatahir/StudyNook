# StudyNook — Study Room Booking App

> Find a room. Book a slot. Study with ease.

## 1. Project Information

| Information | Details |
|---|---|
| Application Name | StudyNook |
| Group Name | Thestrals |
| Course | CSCI 4311 Mobile Application Development |
| Section | 1 |
| Topic | Topic 2 — Room Booking |
| Institution | International Islamic University Malaysia (IIUM) |
| Framework | Flutter |
| Programming Language | Dart |
| Team Size | 4 |

## 2. About StudyNook

StudyNook is a Flutter-based study room booking application designed to help IIUM students manage study room reservations at KICT and the library.

The application provides a simple and user-friendly interface for viewing, searching, creating, editing and cancelling study room bookings.

The main feature of StudyNook is its double-booking prevention mechanism, which prevents users from reserving the same room for the same date and time slot.

## 3. Project Objectives

- To develop a user-friendly study room booking application using Flutter.
- To simplify the process of managing study room reservations.
- To allow students to create, view, update and cancel bookings.
- To provide search and filtering features for easier navigation.
- To prevent double-booking through form validation.
- To provide a consistent and organised mobile application interface.

## 4. Team Members and Contributions

| Member | Matric Number | Responsibilities |
|---|---|---|
| 'Aisyah Syazana Binti Mohd Tahir | 2312372 | List Screen, Booking model class, grouping bookings by room, search and filter, screen integration |
| Sundus | 2312638 | Add/Edit Booking Form, form validation and double-booking prevention |
| Aliya Nasuha Binti Shahrom Nizam | 2315326 | Detail Screen, booking information, cancellation confirmation and copy-to-clipboard feature |
| Nadia Erdeena Binti Roshaili | 2319226 | About/Profile Screen, application information, team information and week-by-week project plan |

## 5. Application Screens

### 5.1 List Screen

The List Screen is the main screen of StudyNook.

Features:

- Displays available booking records.
- Groups bookings according to study room.
- Displays the booking date, time slot, student name and matric number.
- Supports real-time search.
- Allows filtering by study room.
- Displays the number of matching bookings.
- Provides navigation to the Detail Screen.
- Provides a floating action button to create a new booking.
- Provides navigation to the About/Profile Screen.

### 5.2 Detail Screen

The Detail Screen displays the complete information of a selected booking.

Features:

- Displays the booking ID.
- Displays the room, date and time slot.
- Displays student information.
- Provides an Edit Booking option.
- Provides a Cancel Booking option.
- Displays a confirmation dialog before cancellation.
- Supports copying booking information to the clipboard.
- Uses the reusable `BookingInfoRow` widget (`lib/widgets/booking_info_row.dart`) for each piece of booking information, both on the screen and in the cancel confirmation dialog.

### 5.3 Add/Edit Booking Form

The Booking Form allows users to create a new reservation or update an existing reservation.

Features:

- Study room selection.
- Booking date selection.
- Time slot selection.
- Student name input.
- Matric number input.
- Required field validation.
- Seven-digit matric number validation.
- Double-booking prevention.
- Automatic population of existing details when editing.
- Returns valid booking information to the List Screen.

### 5.4 About/Profile Screen

The About/Profile Screen provides information about the application and its development team.

Features:

- Student profile information.
- Booking statistics: total bookings, upcoming bookings and completed bookings.
- Booking History screen with **Completed** and **Upcoming** tabs. Past bookings are shown newest first.
- E8 status badge (**Upcoming** / **Completed**) on every booking in the history.
- E10 About section with the app name, version, description and course information.
- Development team information with all four members' names, matric numbers and roles.
- Navigation back to the List Screen.

How the E8 status is decided:

- A booking is **Completed** once the end time of its time slot has passed (for example, `2:00–4:00 pm` on `9 Dec 2026` becomes Completed at 4:00 pm that day).
- Otherwise it is **Upcoming**.
- The logic lives in `lib/utils/booking_status.dart` and the badge is the reusable `StatusBadge` widget in `lib/widgets/status_badge.dart`.

## 6. Core Requirements Checklist

| No. | Core Requirement | Status |
|---|---|---|
| 1 | Four connected screens using Navigator or bottom navigation | Implemented |
| 2 | Model class with at least five fields and objects held in state | Implemented |
| 3 | Full CRUD with delete confirmation | Implemented |
| 4 | Data persistence after a full application restart | Planned |
| 5 | Search or filter functionality | Implemented |
| 6 | Form validation with at least two rules | Implemented |
| 7 | Custom widget reused in at least two places | Implemented |

- [x] Four connected application screens
- [x] Booking model with six fields
- [x] Create booking
- [x] Read booking
- [x] Update booking
- [x] Delete booking with confirmation
- [ ] Persistent data storage
- [x] Search and filter
- [x] Form validation
- [x] Reusable custom widget in at least two places

Implemented features are subject to final runtime testing.

## 7. Topic Twist — Double-Booking Prevention

StudyNook implements double-booking prevention as the compulsory requirement for Topic 2.

Before saving a booking, the application checks whether an existing booking has the same:

1. Study room
2. Booking date
3. Time slot

If all three values match an existing reservation, the application displays a conflict warning and prevents the user from saving the booking.

When editing a booking, the application excludes the current booking from the conflict check using its unique booking ID.

This prevents a booking from incorrectly conflicting with itself.

## 8. Selected Extensions

Required extensions:

Team size - 1 = 4 - 1 = 3 extensions.

The group has selected four extensions.

| Extension | Description | Status |
|---|---|---|
| E2 | Sort menu | Planned |
| E6 | Copy to clipboard | Implemented |
| E8 | Status / due-date badge | Implemented |
| E10 | About-this-app screen with team names | Implemented |

- [ ] E2 — Sort menu
- [x] E6 — Copy to clipboard
- [x] E8 — Status / due-date badge
- [x] E10 — About-this-app screen with team names

At least three selected extensions will be completed and tested before the final submission.

## 9. Booking Model

The Booking model represents an individual study room reservation.

File location:

`lib/models/booking.dart`

| Field | Data Type | Description |
|---|---|---|
| id | String | Unique booking identifier |
| room | String | Name of the study room |
| date | String | Reservation date |
| timeSlot | String | Reserved time slot |
| studentName | String | Name of the student |
| matricNo | String | Student matriculation number |

The model contains six fields, satisfying the requirement of at least five fields.

## 10. Application Architecture

StudyNook separates the data model, initial booking data and application screens into different files to improve readability and maintainability.

### Current Project Structure

```text
StudyNook/
├── android/
├── ios/
├── lib/
│   ├── data/
│   │   └── dummy_bookings.dart
│   ├── models/
│   │   └── booking.dart
│   ├── utils/
│   │   └── booking_status.dart
│   ├── widgets/
│   │   ├── booking_info_row.dart
│   │   └── status_badge.dart
│   ├── screens/
│   │   ├── list_screen.dart
│   │   ├── detail_screen.dart
│   │   ├── booking_form_screen.dart
│   │   └── about_screen.dart
│   └── main.dart
├── test/
├── web/
├── pubspec.yaml
├── .gitignore
└── README.md
```

### State Management

The application currently uses Flutter's StatefulWidget and setState() for state management.

Booking objects are stored in a mutable list within the List Screen.

Whenever a booking is created, updated or cancelled, setState() updates the application interface.

### Navigation

The application uses Navigator.push() and Navigator.pop() to navigate between screens and return booking results.

## 11. Application Flow

```mermaid
flowchart TD
    A[Launch StudyNook] --> B[List Screen]
    B --> C[Search or Filter Bookings]
    C --> B
    B --> D[Detail Screen]
    B --> E[Add Booking Form]
    B --> F[About / Profile Screen]
    D --> G[Edit Booking Form]
    D --> H[Cancel Booking]
    H --> I{Confirm Cancellation?}
    I -->|Yes| J[Remove Booking]
    I -->|No| D
    J --> B
    E --> K{Valid Input and No Conflict?}
    G --> K
    K -->|Yes| L[Save Booking]
    K -->|No| M[Display Validation Error]
    M --> N[Correct Form Input]
    N --> K
    L --> B
    F --> B
```

## 12. CRUD Operations

| Operation | Description |
|---|---|
| Create | Add a new booking through the Booking Form |
| Read | View booking records in the List and Detail Screens |
| Update | Edit an existing booking through the Booking Form |
| Delete | Cancel an existing booking after confirmation |

## 13. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Material Design | User interface components |
| StatefulWidget | Managing dynamic screen state |
| setState() | Updating the user interface |
| Navigator | Screen navigation |
| Git | Version control |
| GitHub | Repository hosting and team collaboration |
| Visual Studio Code | Code development |
| shared_preferences | Planned local data persistence |

## 14. Installation and Setup

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK
- Dart SDK
- Git
- Visual Studio Code or Android Studio
- Google Chrome, Android emulator or physical Android device

### Step 1: Clone the repository

```bash
git clone https://github.com/asyatahir/StudyNook.git
```

### Step 2: Open the project directory

```bash
cd StudyNook
```

### Step 3: Install dependencies

```bash
flutter pub get
```

### Step 4: Check available devices

```bash
flutter devices
```

### Step 5: Run the application

```bash
flutter run
```

To run using Google Chrome:

```bash
flutter run -d chrome
```

To check the application source code:

```bash
flutter analyze lib
```

## 15. How to Use StudyNook

### View Bookings

1. Launch the application.
2. Browse the bookings grouped by study room.
3. Select a booking to view its complete information.

### Search and Filter

1. Enter a room name, date, student name or matric number in the search bar.
2. Select the Filter button to filter bookings by room.
3. Select All Rooms to remove the room filter.

### Create a Booking

1. Press the floating Add button.
2. Select a study room.
3. Select a booking date.
4. Select a time slot.
5. Enter the student name and matric number.
6. Press Save.
7. The new booking appears in the List Screen.

### Edit a Booking

1. Select an existing booking.
2. Press Edit Booking.
3. Modify the required information.
4. Save the updated booking.
5. Return to the List Screen.

### Cancel a Booking

1. Select an existing booking.
2. Press Cancel Booking.
3. Confirm the cancellation.
4. The booking is removed from the List Screen.

### View About/Profile

1. Select About from the bottom navigation bar.
2. View the profile, application and development team information.

## 16. Testing Checklist

- [ ] Application launches successfully.
- [ ] Five initial dummy bookings are displayed.
- [ ] Bookings are grouped correctly by room.
- [ ] Search returns matching bookings.
- [ ] Room filtering works correctly.
- [ ] Detail Screen displays correct information.
- [ ] New bookings can be created.
- [ ] Existing bookings can be edited.
- [ ] Booking cancellation confirmation works.
- [ ] Required fields cannot be left empty.
- [ ] Invalid matric numbers are rejected.
- [ ] Duplicate room bookings are prevented.
- [ ] Copy-to-clipboard functionality works.
- [ ] About/Profile navigation works.
- [ ] Booking History shows past bookings under Completed, newest first.
- [ ] New future bookings appear under Upcoming with an Upcoming badge.
- [ ] About section shows app information and all four team members.
- [ ] Booking data survives a full application restart.
- [ ] At least three selected extensions work correctly.

## 17. Project Development Timeline

| Week | Planned Activities |
|---|---|
| Week 7 | Project proposal, topic selection, task distribution and screen sketches |
| Week 8 | Booking model, dummy data and individual screen development |
| Week 9 | Screen integration, navigation, CRUD, validation and persistent storage |
| Week 10 | Extensions, reusable widgets, UI improvements, testing, documentation and presentation preparation |

### Milestone 1

- [x] Four application screens
- [x] Screen navigation
- [x] List Screen with five dummy bookings
- [x] Booking model
- [x] Individual screen integration

### Milestone 2

- [x] Create booking
- [x] Edit booking
- [x] Cancel booking
- [x] Search and filter
- [x] Double-booking prevention
- [ ] Persistent storage after application restart

### Final Submission

- [ ] Complete all core requirements
- [ ] Complete at least three extensions
- [x] Complete reusable custom widget requirement
- [ ] Final application testing
- [ ] Final README documentation
- [ ] Two-minute demonstration recording
- [ ] Live demonstration and presentation preparation

## 18. GitHub Collaboration

The team uses Git and GitHub to manage source code and collaborate on individual application features.

| Branch | Purpose |
|---|---|
| main | Main project branch |
| member2-detail | Booking Detail Screen development |
| member3-form | Add/Edit Booking Form development |
| nadia-profile | About/Profile Screen, Booking History, E8 status badge and E10 About section |
| milestone2-aisyah | E2 sort menu and persistent storage |
| milestone2-aliya | BookingInfoRow reusable widget and Detail Screen improvements |
| milestone1-integration | Integration of the four application screens |

Each member develops their assigned features before integrating them into the complete application.

## 19. Current Limitations

- Booking data is currently stored in memory and resets when the application is fully restarted.
- Persistent local storage is planned for Milestone 2.
- The application currently uses predefined study rooms and time slots.
- The profile information uses a fixed sample student because there is no login yet.
- The booking statistics and history use the dummy bookings until they are connected to the saved booking list during integration.
- The application does not currently provide real user authentication.
- Booking conflicts are checked against the application's local booking list rather than a shared online database.
- Some selected extensions are still under development or awaiting verification.

## 20. Future Improvements

- Persistent local storage using shared_preferences.
- Additional booking sorting options.
- Real-time room availability.
- User authentication using student accounts.
- Online database integration for shared reservations.
- Booking reminders and notifications.

## 21. Screenshots

Application screenshots will be added after final UI testing.

Planned screenshots:

- List Screen
- Detail Screen
- Add/Edit Booking Form
- Double-booking validation
- About/Profile Screen
- Booking History with status badges

## 22. Demonstration Video

The final two-minute application demonstration video will be added before submission.

## 23. Acknowledgements

This application was developed as part of the CSCI 4311 Mobile Application Development course at the International Islamic University Malaysia (IIUM).

We would like to acknowledge our lecturer for the guidance, learning materials and feedback provided throughout the development of this project.

---

Developed by Team Thestrals.

StudyNook — Find a room. Book a slot. Study with ease.