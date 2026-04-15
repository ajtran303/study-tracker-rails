# Study Tracker

A fullstack Rails app for managing courses, tracking study time, reviewing flashcards with spaced repetition, and visualizing study habits.

## Stack

- Ruby 3.4 / Rails 8.1
- PostgreSQL
- Hotwire (Turbo + Stimulus)
- Tailwind CSS v4
- RSpec + FactoryBot + Shoulda Matchers

## Setup

```bash
bundle install
bin/rails db:create db:migrate
bin/rails db:seed          # creates test user + sample data
bin/rails tailwindcss:build
bin/rails server
```

Login: `sevn@study.local` / `devpassword123`

## Tests

```bash
bundle exec rspec
```

235 examples covering models, services, and all API endpoints.

## Features

### Browser (Hotwire)

| Page | Path | Description |
|------|------|-------------|
| Dashboard | `/` | Daily stats, streak, SRS banner, deadlines, study queue |
| Courses | `/courses` | Course list with active/archived toggle |
| Course Detail | `/courses/:id` | Tabs for topics, assignments, exams with inline edit |
| Timer | `/timer` | Live study timer with localStorage persistence, manual entry, recent sessions |
| Flashcards | `/flashcards` | SRS review (shuffled) + browse mode with multi-topic deck building |
| Deadlines | `/deadlines` | Grouped by timeframe (overdue/this week/next week/later) |
| Calendar | `/calendar` | Month grid with event dots and day detail panel |
| Analytics | `/analytics` | Stats, time by course, day-of-week averages, 90-day heatmap |

### JSON API (`/api/v1/`)

Auth via `Authorization: Bearer <JWT>` header. All responses use `{ data, error }` envelope.

| Endpoint | Description |
|----------|-------------|
| `POST /auth/register` | Single-user registration (locks after first user) |
| `POST /auth/login` | Returns JWT token |
| `GET/POST/PATCH/DELETE /courses` | Full CRUD with nested entities |
| `GET/POST /courses/:id/topics` | Topics nested under courses |
| `GET/POST /courses/:id/assignments` | Assignments nested under courses |
| `GET/POST /courses/:id/exams` | Exams nested under courses |
| `GET/PATCH/DELETE /topics/:id` | Standalone topic operations |
| `GET/PATCH/DELETE /assignments/:id` | Standalone assignment operations |
| `GET/PATCH/DELETE /exams/:id` | Standalone exam operations (supports `topic_ids` for linking) |
| `GET /flashcards` | List by topic or course |
| `POST /flashcards/upload` | Bulk create with optional replace |
| `GET /flashcards/review` | SRS review queue (upcoming exams only) |
| `POST /flashcards/:id/review` | Submit review rating (SM-2 algorithm) |
| `GET/POST/PATCH/DELETE /study-sessions` | Study session CRUD |
| `GET /study-sessions/stats` | Aggregated stats by course |
| `POST /import` | Bulk syllabus import (atomic transaction) |
| `GET /deadlines` | Unified assignment + exam feed |
| `GET /calendar` | Date-range events |
| `GET /daily` | Dashboard summary with streak |
| `GET /analytics` | Heatmap, day-of-week, course breakdown |

### AI Agent Integration

The API is designed for AI agents to import syllabi and generate flashcards:

1. `POST /api/v1/auth/login` to get a JWT
2. `POST /api/v1/import` with structured syllabus JSON
3. `GET /api/v1/courses/:id/topics` to discover topic IDs
4. `POST /api/v1/flashcards/upload` with cards for each topic

See `docs/` templates in the original study-tracker repo for payload formats.

## Models

```
User
 ├── Course (active/archived)
 │    ├── Topic (not_started/started/done)
 │    │    ├── Flashcard (SM-2 spaced repetition)
 │    │    └── ExamTopic ──┐
 │    ├── Assignment (pending/done, type: lab/project/discussion/homework)
 │    └── Exam (upcoming/completed, type: quiz/midterm/final)
 │         └── ExamTopic ──┘
 └── StudySession (optional course, auto-computed duration)
```

## Key Design Decisions

- **No `sortOrder` column** — lists sort by date (nulls last) then `created_at`
- **Noon UTC storage** — all dates normalized to 12:00 UTC to avoid timezone day-shift bugs
- **Single-user system** — registration closes after the first signup
- **SM-2 algorithm** — pure Ruby implementation in `SrsService`
- **Dual auth** — JWT for API consumers, session cookies for browser
