# ClinicQ & Appointment System

A Flutter app for managing clinic OPD queues, built as a Software
Construction & Development group project at The Islamia University of
Bahawalpur. Patients take a token and follow their live position in the
queue instead of waiting without knowing their turn.

## Features (up to Phase 7)

- **Patient token without an account** — take a token for a doctor and
  track live position, the number now being served, and estimated wait
  time, with a warning when the turn is near.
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
- **English / Urdu** — the whole app switches between English and Urdu
  (RTL) from Settings. Default language is English.

## Tech

- Flutter (Dart)
- Firebase Authentication (Email/Password)
- Cloud Firestore (live queue updates, duplicate-safe token numbering)

## Project structure

- `lib/main.dart` — app start and Firebase setup
- `lib/app_strings.dart` — English and Urdu text
- `lib/clinic_helpers.dart` — shared queue and doctor-duty logic
- `lib/screens/` — one file per screen (home, take token, track token,
  staff dashboard, public display, reports, manage doctors, settings)

## Status

Phase 7 complete: separate Token Desk, Doctor My Queue, and Admin Panel
dashboards, tested on a real device. Next: patient visit history, app
icon, and final polish.
