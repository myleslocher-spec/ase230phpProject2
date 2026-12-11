# Events and Venues REST API

This project rebuilds my Events and Venues REST API from Project 1 using Laravel, deploys it using Docker and NGINX, and publishes its documentation using Hugo and GitHub Actions.

## Structure

```
project2/
├── code/
│   ├── setup.sh
│   ├── docker-compose.yml
│   ├── env.example
│   ├── docker/
│   │   ├── nginx/
│   │   ├── php/
│   │   └── mysql/
│   ├── api-src/
│   │   ├── app/
│   │   ├── database/
│   │   ├── routes/api.php
│   │   └── public/test_client.html
│   └── test_curl.sh
├── presentation/
│   ├── hugo.toml
│   ├── archetypes/
│   ├── layouts/
│   ├── static/
│   ├── gitignore
│   ├── github/workflows/hugo.yml
│   └── content/
│       ├── _index.md
│       ├── about.md
│       └── projects/
│           ├── _index.md
│           ├── api-tutorial.md
│           └── docker-deployment.md
├── plan/
│   └── plan.md
├── README.md
└── project2_rubric.md
```

## Endpoints

All resource endpoints are under `/api`. Login and logout are extra endpoints required for Sanctum.

| # | Method | Endpoint | Auth |
|---|---|---|---|
| 1 | GET | /api/events | public |
| 2 | GET | /api/events/{id} | public |
| 3 | POST | /api/events | public |
| 4 | PUT | /api/events/{id} | public |
| 5 | DELETE | /api/events/{id} | Bearer token |
| 6 | GET | /api/venues | public |
| 7 | GET | /api/venues/{id} | public |
| 8 | POST | /api/venues | public |
| 9 | PUT | /api/venues/{id} | public |
| 10 | DELETE | /api/venues/{id} | Bearer token |
| - | POST | /api/login | public (returns a token) |
| - | POST | /api/logout | Bearer token |


## How to Run

Prerequisites: Docker Desktop (Windows: use WSL2/Ubuntu), and cURL. Ensure Docker Desktop is running before starting. PHP, Composer, and MySQL are not needed on your computer.

Tested using Docker Desktop 4.95.0, Docker 29.8.2, and Docker Compose 5.6.0.

### Step 1: Build and Deploy with One Command

From the **`project2/`** directory:

```bash
cd code

bash setup.sh
```

`setup.sh` copies `env.example` to `code/.env` if needed, builds the images, creates and configures the Laravel project, copies the files from `api-src/`, starts nginx, php, and mysql, and runs the migrations and seeders.

During development, create Laravel files in `code/laravel/` if you use `php artisan make:...`, then copy each completed file to the matching path in `code/api-src/`. `api-src/` is the submitted source of truth; files left only in generated `laravel/` disappear from a fresh setup.

This project uses Laravel `^13.0`, PHP `8.4-fpm`, and MySQL `8.0`.

The API is now running at `http://localhost:8000/`.

### Step 2: Run Tests

From the **`code/`** directory:

- **Automated cURL Tests**:
  ```bash
  bash test_curl.sh
  ```
- **Browser Test Client**:
  Open the following address in your browser:
  ```text
  http://localhost:8000/test_client.html
  ```
  > [!WARNING]
  > **Never** open `test_client.html` directly from your file manager (`file:///...`). Always access it through `http://localhost:8000/test_client.html` while the stack is running.

Demo account for the login endpoint: `demo@example.com` / `demo1234` 

### Step 3: Stop and Reset

From the **`code/`** directory:

```bash
docker compose down        # stop; the database is kept
docker compose down -v     # stop and DELETE the database
```

## Documentation Site

The documentation is a Hugo site in `presentation/`, published through GitHub Actions.

- Code repository: https://github.com/myleslocher-spec/ase230phpProject2
- Hugo repository: `https://github.com/myleslocher-spec/myleslocher-spec.github.io`
- Published site: `https://myleslocher-spec.github.io/`

Tested locally using Hugo 0.154.5.

Local preview and build (from `presentation/`):

```bash
hugo server -D      # preview, including drafts
hugo --minify       # build exactly what is published (no drafts)
```


## Sources and Adaptations

### Course Materials

| Section | PDF | Page/Pages |
|---|---|---|
| Laravel | 3. Routes and Controllers.pdf | 6, 10, 12-14 |
| Laravel | 4-1. Models and Database.pdf | 9, 14, 21-22, 26-30 |
| Laravel | 4-2. run1-4.sh.pdf | 4-7, 16, 29-30 |
| Laravel | 5-1. Bearer Token APIs.pdf | 13-15, 18, 21 |
| Laravel | 5-2. run1-5.sh.pdf | 11 |
| Laravel | 5-3. Testing Bearer Tokens.pdf | 3-7, 9-12 |
| Eloquent | 2. Eloquent Basics.pdf | 3-8 |
| Docker | 4-1. Containerizing Laravel with Docker.pdf | 8-12, 18, 21-25, 27-33, 36-41 |
| Docker | 4-2. run1-5-docker.sh.pdf | 5-10, 13-15, 20 |
| Docker | 4-3. Testing Laravel in Docker.pdf | 2-7, 15, 17-18 |
| Hugo | 2. Getting Started with Hugo.pdf | 4-5, 7-12 |
| GitHub IO | 4. Github_io_Hugo_Deployment.pdf | 3-5 |



| Source | What I adapted | What I changed |
|---|---|---|
| Module 2 `1_Laravel/4. Models and Database` | Models, migrations, controllers, and seeders | Own tables, fields, validation, and sample data |
| Module 2 `1_Laravel/5. Bearer Token APIs` | Setup, authentication, routes, and tests | Own endpoints and demo account; protected DELETE endpoints |
| Module 3 `1_Docker/4. Containerizing Laravel with Docker` | Setup script, Compose, Dockerfiles, and tests | Own application files, database settings, and paths; simplified configuration |
| Module 3 `2_Hugo/my-portfolio` | Hugo configuration, layouts, CSS, and archetype | Own pages and content; removed Blog link |
| Module 3 `3_Github_io/3_Github_io_Hugo_Deployment` | `hugo.yml` and `gitignore` | Retained without modification |
| Project 2 `submission_example/` | Project structure and documentation | Adapted to my own project |
| Project 1 `code/`, `presentation/`, `README.md` | API, database, tests, and documentation | Updated for Laravel, Sanctum, Docker, and Hugo |


### Other Sources

| Source | Use |
|---|---|
| [Laravel 13 Blueprint API](https://api.laravel.com/docs/13.x/Illuminate/Database/Schema/Blueprint.html) | Unsigned integer, text, and datetime migration columns |
| [Laravel 13 Validation](https://laravel.com/docs/13.x/validation) | `date_format` and `exists` validation rules |


### AI Assistance

ChatGPT was used to explain concepts, debug errors in code, and troubleshoot WSL issues and Laravel/Docker configuration. For example issues with Docker Desktop not connecting to my WSL2 and setup.sh script failures.





