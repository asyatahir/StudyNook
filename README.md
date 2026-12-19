# StudyNook — CSCI 4311 Group Project

**Section 1 · Team Thestrals · Topic 2 — Room Booking**

StudyNook is a Flutter-based room booking application designed for IIUM students to view, create, edit and cancel study room reservations while preventing double bookings within locally stored booking records.

## Members

1. 'Aisyah Syazana Binti Mohd Tahir (2312372) — List Screen, Booking model, search and filter, sorting, persistent storage and final integration.

2. Sundus (2312638) — Add/Edit Booking Form, form validation and double-booking prevention.

3. Aliya Nasuha Binti Shahrom Nizam (2315326) — Detail Screen, cancellation confirmation, copy-to-clipboard and reusable custom widget.

4. Nadia Erdeena Binti Roshaili (2319226) — About/Profile Screen, Booking History, status badges and application information.

## How to Run It

Make sure Flutter SDK, Git and a supported device or emulator are available.

Clone the repository:

```bash
git clone https://github.com/asyatahir/StudyNook.git
cd StudyNook
```

Install dependencies and run the application:

```bash
flutter pub get
flutter run
```

To run using Google Chrome:

```bash
flutter run -d chrome
```

To run using an Android emulator, start the emulator before running the application.

## Demo Videos

### Individual Demonstrations

Each team member demonstrates their individual contributions and implemented features in the following videos.

| Member | Matric Number | Features Demonstrated | Video Link |
|---|---|---|---|
| 'Aisyah Syazana Binti Mohd Tahir | 2312372 | List Screen, Booking model, search and filter, E2 sorting, persistent storage and integration | [Watch Video](https://youtu.be/2IsoeO95VfY) |
| Sundus | 2312638 | Add/Edit Booking Form, form validation and double-booking prevention | [Watch Video](https://youtu.be/omTR2qcSwXc) |
| Aliya Nasuha Binti Shahrom Nizam | 2315326 | Detail Screen, cancellation confirmation, E6 copy-to-clipboard and reusable custom widget | [Watch Video](https://youtu.be/z45t8uw5Bws) |
| Nadia Erdeena Binti Roshaili | 2319226 | About/Profile Screen, Booking History, E8 status badges and E10 application and team information | [Watch Video](https://youtu.be/_3z-mzKhVmU) |

### Combined Group Demonstration

The combined demonstration presents the completed StudyNook application and the contributions of all four members of Team Thestrals.

[![StudyNook Final Group Demonstration](https://img.youtube.com/vi/852tgltkiCw/hqdefault.jpg)](https://youtu.be/852tgltkiCw)

**YouTube:** [Watch StudyNook Final Group Demonstration](https://youtu.be/852tgltkiCw)



## Features Checklist

### Core Requirements

- [x] 1. Four connected screens — List, Detail, Add/Edit Form and About.
- [x] 2. One model class with at least five fields — Booking model contains six fields.
- [x] 3. Full CRUD — create, read, update and delete with confirmation dialog.
- [x] 4. Data survives an application restart using shared_preferences.
- [x] 5. Search and filter functionality on the List Screen.
- [x] 6. Form validation — required fields and seven-digit matric number validation.
- [x] 7. One custom widget reused in at least two places — BookingInfoRow is used in the Detail Screen and cancellation confirmation dialog.

### Topic Twist — Double-Booking Prevention

- [x] Prevent duplicate bookings for the same room, date and time slot.
- [x] Display a conflict warning when a duplicate booking is detected.
- [x] Prevent saving a conflicting booking.
- [x] Exclude the current booking when checking conflicts during editing.

Booking conflicts are checked against the current locally stored booking records.

### Extensions

Required extensions: Team size - 1 = 4 - 1 = 3.

Our team implemented four extensions:

- [x] E2 — Sort menu by date or room.
- [x] E6 — Copy item details to clipboard.
- [x] E8 — Upcoming/Completed status badges on list tiles.
- [x] E10 — About screen with application information and team names.

## Contribution Table

| Member | Screens / Files | Contributions |
|---|---|---|
| 'Aisyah Syazana Binti Mohd Tahir | list_screen.dart, booking.dart, booking_storage.dart | List Screen, Booking model, room grouping, search and filter, E2 sorting, persistent storage and final integration |
| Sundus | booking_form_screen.dart | Add/Edit Booking Form, required field validation, matric number validation and double-booking prevention |
| Aliya Nasuha Binti Shahrom Nizam | detail_screen.dart, booking_info_row.dart | Detail Screen, cancellation confirmation, E6 copy-to-clipboard and reusable custom widget |
| Nadia Erdeena Binti Roshaili | about_screen.dart, booking_status.dart, status_badge.dart | About/Profile Screen, Booking History, E8 status badges and E10 application and team information |

---

**Developed by Team Thestrals.**

StudyNook — Find a room. Book a slot. Study with ease.
