# Project Blueprint

## Overview

This is a Flutter application for managing student attendance. It allows users to create subjects, schedule classes, and track attendance. The app uses Hive for local data storage.

## Features

*   **Subject Management:**
    *   Create, edit, and delete subjects.
    *   Assign a name and select days of the week for each subject.
    *   Specify start and end times for classes on each selected day.

*   **Attendance Tracking:**
    *   Mark attendance as "Present" or "Absent" for each scheduled class.
    *   The dashboard displays a list of subjects with buttons to mark attendance for today or tomorrow.
    *   The app prevents duplicate attendance marking for the same class on the same day.

*   **Dashboard:**
    *   Shows the overall attendance percentage for all subjects combined.
    *   Displays the attendance percentage for each individual subject.
    *   Provides a quick-glance view of upcoming classes for today and tomorrow.

*   **Attendance Calendar:**
    *   A full month calendar view that visualizes attendance data.
    *   Dates are color-coded based on attendance status:
        *   **Green:** All classes on that day were marked "Present."
        *   **Red:** All classes on that day were marked "Absent."
        *   **Orange:** A mix of "Present" and "Absent" classes on that day.
    *   Tapping on a date opens a bottom sheet showing a detailed breakdown of present and absent classes for that day.
    *   A legend explains the meaning of the color codes.

## Project Structure

*   `lib/main.dart`: The main entry point of the application. It sets up the Hive database, defines the main screen with a bottom navigation bar, and includes the `SubjectScreen`, `DashboardScreen`, and `AttendanceCalendarPage`.
*   `lib/subject_model.dart`: Defines the `Subject` data model for Hive.
*   `lib/attendance_model.dart`: Defines the `Attendance` data model for Hive.
*   `lib/attendance_calendar_page.dart`: Contains the UI and logic for the attendance calendar view.
*   `pubspec.yaml`: Manages the project's dependencies, including `flutter`, `hive`, `hive_flutter`, `table_calendar`, `intl`, and more.

## Current Task: Create Attendance Calendar Page

**Plan:**

1.  **Add Dependencies:** Add the `table_calendar` package to `pubspec.yaml` for creating the calendar view.
2.  **Create `attendance_calendar_page.dart`:**
    *   Create a new stateful widget named `AttendanceCalendarPage`.
    *   Use `table_calendar` to display a month-view calendar.
    *   Load attendance data from the `attendance` Hive box.
    *   Implement the logic to color-code the calendar dates based on the attendance status (present, absent, or mixed).
    *   Create a legend to explain the color-coding.
    *   Add a function to show a bottom sheet when a date is tapped, displaying the count of present and absent classes for that day.
3.  **Integrate into Main Screen:**
    *   Add `AttendanceCalendarPage` to the list of screens in `lib/main.dart`.
    *   Add a new item to the bottom navigation bar for "Calendar" with a `calendar_today` icon.

