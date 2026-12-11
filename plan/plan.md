---
marp: true
size: 4:3
---

# Project 2 Plan

**Submission Deadline:** Dec 11th

---

## Course Deadlines (from Canvas)

| Item | Due date |
|---|---|
| HW4 | Oct 16th |
| HW5 | Nov 27th |
| Midterm 2 | Dec 2nd |
| Project 2 | Dec 11th |

---

## Your Project 2 Submission Date

1. **When (Plan):** Dec 5th
2. **When (Actual):** Dec 11th
3. **Comment:** Procrastinated significantly more than I should have compared to project 1 and had to spend lots of time at the end of the semester working on it.

---

## Planned API Endpoints

| # | Project 1 endpoint | Laravel endpoint (`/api/...`) | Bearer | Implemented On |
|---|---|---|:---:|---|
| 1 | GET /events | GET /api/events | | Dec 3nd |
| 2 | GET /events/{id} | GET /api/events/1 | | Dec 3nd |
| 3 | POST /events | POST /api/events | | Dec 3nd |
| 4 | PUT /events/{id} | PUT /api/events/1 | | Dec 3rd |
| 5 | DELETE /events/{id} | DELETE /api/events/1 | * | Dec 3rd |
| 6 | GET /venues | GET /api/venues | | Dec 6th |
| 7 | GET /venues/{id} | GET /api/venues/1 | | Dec 6th |
| 8 | POST /venues | POST /api/venues | | Dec 6th |
| 9 | PUT /venues/{id} | PUT /api/venues/1 | | Dec 6th |
| 10 | DELETE /venues/{id} | DELETE /api/venues/1 | * | Dec 6th |

---

## Planned Work

| # | Work | Module | Planned | Actual |
|---|---|---|---|---|
| 1 | Rebuild the 10 endpoints in Laravel with Eloquent | 2 | Oct 25th | Dec 6th |
| 2 | Sanctum login, logout, and 2 protected endpoints | 2 | Nov 1st | Dec 7th |
| 3 | cURL tests and HTML test client | 2 | Nov 8th | Dec 9th |
| 4 | Docker Compose with nginx, php, mysql | 3 | Nov 22nd | Dec 6th |
| 5 | `setup.sh` tested in a fresh copy | 3 | Nov 29th | Dec 10th |
| 6 | Hugo pages converted from Project 1 | 3 | Dec 2nd | Dec 11th |
| 7 | GitHub Actions publication and a second update | 3 | Dec 5th | Dec 11th |

---

## Project 2 Milestones

### Milestone 1: Laravel API and Tests (Module 2)

1. **What:** All endpoints, Eloquent models, migrations, seeders, Sanctum, and both test files work on my computer.
2. **When (Plan):** Oct 25th
3. **When (Actual):** Dec 6th
4. **Comment:** I rebuilt the Project 1 endpoints using Laravel and Eloquent and adapted the existing test files

---

### Milestone 2: Docker and One-Command Deployment (Module 3)

1. **What:** `bash setup.sh` builds and deploys nginx, php, and mysql from a fresh copy and ends with a passing smoke test.
2. **When (Plan):** Nov 1st
3. **When (Actual):** Dec 10th
4. **Comment:** Repeatedly ran into Docker and WSL issues causing lots of stress this close to submission

---

### Milestone 3: Hugo Site and GitHub Actions (Module 3)

1. **What:** Documentation converted to Hugo pages, built with `hugo --minify`, published through GitHub Actions, and updated a second time.
2. **When (Plan):** Nov 8th
3. **When (Actual):** Dec 11th
4. **Comment:** Worked all day long on the project to get it done on time. Hopefully learned my lesson about procrastinating
