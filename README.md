# PlaceMe 🎓

A Flutter-based campus placement management application that connects **students** with **companies** for seamless recruitment.

## Features

### For Students
- 🔍 **Job Search** — Browse and filter available job postings
- 📄 **Applications** — Apply to jobs and track application status
- 👤 **Profile Management** — Build and manage your student profile
- 💬 **Messaging** — Communicate with recruiters

### For Companies
- 📝 **Job Posting** — Create and manage job listings
- 👥 **Candidate Management** — Review and manage applicants
- 📊 **Analytics** — Track recruitment metrics
- 🏢 **Company Profile** — Manage company information

## Tech Stack

- **Framework:** Flutter (Dart)
- **Backend:** Supabase (Auth, Database, Storage)
- **State Management:** Provider
- **Routing:** GoRouter
- **UI:** Material Design 3 with Google Fonts

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App-wide constants
│   ├── services/        # Core services (Supabase, student, etc.)
│   └── theme/           # App theming
├── features/
│   ├── authentication/  # Login & registration
│   ├── company/         # Company-specific features
│   │   ├── analytics/
│   │   ├── candidates/
│   │   ├── jobposting/
│   │   └── profile/
│   ├── shared/          # Shared screens (messaging, etc.)
│   └── student/         # Student-specific features
│       ├── applications/
│       ├── jobsearch/
│       └── profile/
├── models/              # Data models
├── router/              # App routing
└── widgets/             # Reusable widgets
```

## Getting Started

### Prerequisites
- Flutter SDK (^3.11.0)
- A Supabase project

### Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/placeme.git
   cd placeme
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase:**
   Update your Supabase URL and anon key in `lib/core/constants/`.

4. **Run the app:**
   ```bash
   flutter run
   ```

## Database

The Supabase database schema is included in `supabase_schema.sql` for reference.

## License

This project is private and not licensed for public distribution.
