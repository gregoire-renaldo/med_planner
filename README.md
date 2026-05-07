# Med Planner

Med Planner is a Rails web app for managing medical appointments from booking to follow-up. Patients can discover professionals, request appointments, and download calendar invites, while professionals and admins can manage availability, validate requests, and monitor activity from a dedicated dashboard.

![Med Planner preview](public/hero-generic.png)

## Why Med Planner

Booking a medical appointment should feel simple for patients and structured for care teams. Med Planner brings both sides together in one workflow:

- Patients search professionals by name, specialty, or city.
- Live availability helps users choose open time slots instead of back-and-forth messaging.
- Professionals control working hours, appointment duration, validation rules, and blocked periods.
- Admin and professional dashboards make it easy to confirm, cancel, and follow appointments over time.

## Core Features

- Professional directory with search and profile pages
- Patient, professional, and admin authentication with Devise
- Appointment creation with overlap protection and availability rules
- Configurable schedule settings per professional
- Holiday and blocked-slot management
- Pending, confirmed, and canceled appointment states
- Automatic email notifications for patients and professionals
- Calendar export in `.ics` format
- PDF invoice generation for liberal appointments
- Admin calendar dashboard with monthly and weekly navigation

## Product Flow

### Patient experience

1. Create an account or sign in
2. Browse the professional directory
3. Open a profile and choose an available slot
4. Submit an appointment request
5. Receive email updates and export the event to a personal calendar

### Professional and admin experience

1. Access the dashboard
2. Review upcoming requests in the calendar
3. Confirm or cancel pending appointments
4. Define opening hours, appointment duration, and available weekdays
5. Block unavailable periods and manage scheduling rules

## Tech Stack

- Ruby on Rails 8
- PostgreSQL
- Hotwire: Turbo + Stimulus
- Tailwind CSS
- Devise for authentication
- Prawn for PDF invoice generation
- Solid Queue / Solid Cache / Solid Cable
- Kamal for containerized deployment

## Local Development

### Prerequisites

- Ruby `3.4.2`
- PostgreSQL
- Bundler

### Setup

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/dev
```

The app will then be available at `http://localhost:3000`.

`bin/setup` is also available if you want the standard Rails bootstrap flow.

### Useful local routes

- `/` for the landing page
- `/professionals` for the directory
- `/appointments` for a patient's appointment list
- `/admin` for the admin/professional dashboard
- `/letter_opener` for email previews in development

## Local Demo Accounts

After running `bin/rails db:seed` in development, you can explore the app with:

- Admin: `admin@example.com` / `password`
- Professional: `professional@example.com` / `password`
- Patient: `patient@example.com` / `password`

These demo accounts are intended for local development only and are not seeded outside development.

## Project Structure

```text
app/
  controllers/    Request handling and dashboard flows
  models/         Users, appointments, settings, holidays, invoices
  services/       Availability calculation
  views/          Landing page, booking, profiles, admin interface
config/           Rails, deployment, and environment configuration
db/               Schema, migrations, and seeds
scripts/          Deployment and maintenance helpers
spec/             RSpec coverage
```

## Deployment

Production deployment is set up with Kamal and Docker.

Quick deploy:

```bash
./scripts/one_click_deploy.sh
```

Deployment details live in:

- [DEPLOY_GUIDE.md](DEPLOY_GUIDE.md)
- [README-deploy.md](README-deploy.md)
- [KAMAL_COMMANDS.md](KAMAL_COMMANDS.md)

## Notes

- Appointment availability is computed from working hours, weekdays, holidays, blocked slots, and existing bookings.
- Email notifications are implemented; in development, they can be previewed through Letter Opener.
- The app currently supports both in-practice and video appointment types.
