# ClinicQ & Appointment System

A Flutter app for managing clinic OPD queues, built as a Software
Construction & Development group project at The Islamia University of
Bahawalpur. Patients take a token and follow their live position in the
queue instead of waiting without knowing their turn.

## Features

- **Patient token without an account** — take a token for a doctor and
  track live position, the number now being served, and estimated wait
  time, with a warning when the turn is near. Taking a second token for
  the same doctor with the same mobile number is blocked.
- **My Visits** — a patient enters their mobile number to see past
  tokens with doctor, room, date, and status. Emergency visits are
  shown in red.
- **Phone notifications** — a notification arrives when the patient's
  turn is near and again when the doctor calls their token. The alert
  distance (3, 5, or 10 tokens before) and on/off are set in Settings.
- **Staff queue** — walk-in tokens, red emergency tokens placed at the
  front of the queue, Call Next, Complete, No Show, and Re-queue for
  missed patients.
- **Permanent doctor list** — doctors are added once, not every day.
  Each doctor can be set to Available, Break, Leave, or Off Duty, with
  a weekly timetable. Patients cannot take a token for a doctor who is
  on break, on leave, or off duty; the reason and return time are shown.
- **Public Display** — a waiting-hall screen showing each doctor's
  current and next token, waiting count, status, and today's timing,
  with smooth animations and search. Patient names are not shown.
- **Reports** — daily totals, completed / waiting / called / no-show /
  emergency / cancelled counts, average wait, peak hour, walk-in vs
  remote tokens, and a doctor-wise report.
- **Three separate staff dashboards** — Receptionist gets a Token Desk
  for walk-in and emergency tokens across all doctors; each Doctor sees
  only their own queue with Call Next, Complete, and Break/Available
  controls; Admin gets a management panel with a live clinic summary,
  doctor management, reports, and the public display. Patients need no
  account.
- **Manage Staff** — Admin can view all staff, change a staff member's
  name or role, and link or change a Doctor login's doctor profile
  inside the app.
- **Modern Grid home** — live available-doctor and waiting-patient
  counts, a large Take a Token card, and a grid for the other options.
  Settings also offers a Classic List home, theme colors, and text size.
- **English / Urdu** — the whole app switches between English and Urdu
  (RTL) from Settings, and the choice is remembered after restart.
  Default language is English.

## Tech

- Flutter (Dart)
- Firebase Authentication (Email/Password)
- Cloud Firestore (live queue updates, duplicate-safe token numbering)
- flutter_local_notifications (turn-near and called alerts)
- shared_preferences (language, home style, theme, and settings)

## Project structure

- `lib/main.dart` — app start, Firebase and notification setup
- `lib/app_strings.dart` — English and Urdu text
- `lib/app_settings.dart` — home style, theme color, text size, alerts
- `lib/clinic_helpers.dart` — shared queue and doctor-duty logic
- `lib/notification_service.dart` — phone notifications
- `lib/screens/` — one file per screen (home, take token, track token,
  my visits, staff dashboards, public display, reports, manage
  doctors, manage staff, settings)

## Status

Version 1.0, Phase 11 complete and tested on a real device: patient
tokens with duplicate protection, live queue tracking, emergency
priority, three role-based dashboards, doctor timetables, public
display, reports, visit history, phone notifications, and staff
management.
