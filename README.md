## Features

Patient
- Self registration and login, password reset by email
- Search doctors by name or specialty, filter by specialty
- Doctor profile with qualification, experience, fee and weekly availability
- Book an appointment: choose a date within the next 14 days and a free time slot
- Upcoming and past appointments, cancellation, consultation summary and prescription after the visit
- Profile management

Doctor
- Account created by the administrator
- Dashboard with today's appointments and counts
- Confirm or reject requests, cancel confirmed visits, mark visits as completed with diagnosis and prescription
- Weekly schedule editor: working days, start and end time, slot length (15 to 60 minutes), pause bookings
- Profile editing and photo upload

Admin
- Dashboard statistics
- Add, edit, activate and deactivate doctors
- View and activate or deactivate patients
- View all appointments, filter by status, cancel with a reason
- Manage the list of specialties


## 5. Create the first admin

Administrators cannot be created from inside the app.

1. Run the app and register a normal patient account
2. Firebase console, Firestore, collection `users`, open that user's document and change the field
   `role` from `patient` to `admin`
3. Log out and log in again. The Admin panel opens

Then, as admin:
1. Open Specialties and add a few (for example Cardiology, Dermatology, Pediatrics)
2. Open Doctors, tap Add doctor, fill in the form. This creates the doctor's login (email and a
   temporary password) and the doctor's profile
3. Give the email and password to the doctor. The doctor logs in and sets working hours under Schedule
4. Patients can now see the doctor and book appointments
