# Flaschey API — Setup Guide

## Requirements
- PHP 8.2+
- Composer
- MySQL 8.0+
- Laravel 11

---

## 1. Install dependencies

```bash
cd flaschey-api
composer install
```

## 2. Environment

```bash
cp .env.example .env
php artisan key:generate
```

Edit `.env` — set your DB credentials:
```
DB_DATABASE=flaschey
DB_USERNAME=root
DB_PASSWORD=your_password
```

## 3. Database

```bash
# Create the database first in MySQL
mysql -u root -p -e "CREATE DATABASE flaschey CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# Run migrations
php artisan migrate
```

## 4. Storage link (for photo uploads)

```bash
php artisan storage:link
```

## 5. Run the server

```bash
php artisan serve
# API available at http://localhost:8000/api
```

---

## API Overview

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register |
| POST | `/api/auth/login` | Login (email or username) |
| POST | `/api/auth/logout` | Logout |
| GET  | `/api/auth/me` | Current user |

### Feed & Trinks
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET  | `/api/feed` | Today's feed from friends |
| POST | `/api/trinks` | Post a trink (multipart: photo, ml_amount, tumbler_id) |
| GET  | `/api/trinks/{id}` | Get single trink |
| DELETE | `/api/trinks/{id}` | Delete trink |
| POST | `/api/trinks/{id}/pin` | Toggle pin |
| POST | `/api/trinks/{id}/like` | Toggle like |
| POST | `/api/trinks/{id}/comments` | Add comment |

### Leaderboard
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/leaderboard/daily` | Today's ranking |
| GET | `/api/leaderboard/weekly` | This week's ranking |

### Profile
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET   | `/api/users/{username}` | View profile |
| PATCH | `/api/profile` | Update name/username |
| POST  | `/api/profile/avatar` | Upload avatar |
| GET   | `/api/profile/trinks` | My trinks (paginated) |

### Tumblers
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET    | `/api/tumblers` | List my tumblers |
| POST   | `/api/tumblers` | Add tumbler |
| DELETE | `/api/tumblers/{id}` | Delete tumbler |

### Friends
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET    | `/api/friends` | My friends |
| GET    | `/api/friends/followers` | Followers |
| GET    | `/api/friends/following` | Following |
| GET    | `/api/friends/suggestions` | Friend suggestions |
| GET    | `/api/friends/search?q=` | Search users |
| GET    | `/api/friends/requests` | Pending requests |
| POST   | `/api/friends/request/{id}` | Send request |
| POST   | `/api/friends/accept/{id}` | Accept request |
| DELETE | `/api/friends/{id}` | Remove friend |

### Memories
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/memories` | Monthly summary list |
| GET | `/api/memories/2024-06` | Detail + heatmap for a month |

### Inbox / DM
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET  | `/api/inbox` | List conversations |
| POST | `/api/inbox/start` | Start or find DM (`user_id`) |
| GET  | `/api/inbox/{id}` | Get messages (marks as read) |
| POST | `/api/inbox/{id}/messages` | Send message |

---

## Authentication

All protected endpoints require:
```
Authorization: Bearer {token}
```

Token is returned from `/api/auth/login` and `/api/auth/register`.
