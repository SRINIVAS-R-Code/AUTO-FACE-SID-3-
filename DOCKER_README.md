# Docker PostgreSQL Setup for Face Recognition System

This guide explains how to use Docker to run PostgreSQL instead of SQLite for your face recognition system.

## 🚀 Quick Start

### Prerequisites
- **Docker Desktop** installed and running
- **Docker Compose** available
- **VSCode PostgreSQL extensions** installed (optional but recommended)

### Step 1: Start PostgreSQL with Docker
```bash
# Run the automated setup script
./start-docker-db.bat
```

Or manually:
```bash
# Start PostgreSQL and pgAdmin
docker-compose up -d

# Wait for database to be ready (about 10 seconds)
# Then run Django migrations
cd face-recognition-dashboard/backend
python manage.py makemigrations
python manage.py migrate
python manage.py populate_sample_data
```

### Step 2: Access Services

| Service | URL | Credentials |
|---------|-----|-------------|
| **PostgreSQL Database** | `localhost:5432` | `face_user` / `face_password_2024` |
| **pgAdmin Web Interface** | `http://localhost:5050` | `admin@facecontrol.com` / `admin123` |
| **Django Backend API** | `http://127.0.0.1:8000` | - |
| **FaceCam Control Hub** | `http://localhost:8081` | `user` / `user123` |
| **Admin Dashboard** | `http://localhost:8082` | `admin` / `admin123` |

## 📋 Docker Services

### PostgreSQL Container
- **Image:** `postgres:16-alpine`
- **Database:** `face_recognition_db`
- **User:** `face_user`
- **Password:** `face_password_2024`
- **Port:** `5432`
- **Volume:** `postgres_data` (persistent storage)

### pgAdmin Container
- **Image:** `dpage/pgadmin4:latest`
- **Web Interface:** `http://localhost:5050`
- **Email:** `admin@facecontrol.com`
- **Password:** `admin123`
- **Volume:** `pgadmin_data` (persistent settings)

## 🔧 Docker Commands

### Basic Operations
```bash
# Start services
docker-compose up -d

# View running containers
docker ps

# View logs
docker-compose logs

# Stop services
docker-compose down

# Restart services
docker-compose restart

# Remove containers and volumes (CAUTION: deletes data)
docker-compose down -v
```

### Database Management
```bash
# Connect to PostgreSQL container
docker exec -it face_recognition_postgres psql -U face_user -d face_recognition_db

# Backup database
docker exec face_recognition_postgres pg_dump -U face_user face_recognition_db > backup.sql

# Restore database
docker exec -i face_recognition_postgres psql -U face_user face_recognition_db < backup.sql
```

## 🔍 VSCode Integration

### PostgreSQL Extension
1. Open PostgreSQL sidebar in VSCode
2. Add connection:
   - **Host:** localhost
   - **Port:** 5432
   - **Username:** face_user
   - **Password:** face_password_2024
   - **Database:** face_recognition_db

### Database Client Extension
1. Open Database sidebar in VSCode
2. Add PostgreSQL connection with same credentials
3. Browse tables, run queries, export data

## 📊 Database Schema

The Docker PostgreSQL database contains the same tables as SQLite:

- `django_admin_log` - Admin action logs
- `auth_user` - User authentication
- `auth_group` - User groups
- `auth_permission` - User permissions
- `django_session` - Session management
- `attendance_employee` - Employee records
- `attendance_attendancerecord` - Attendance logs
- `attendance_facedetection` - Face detection records
- `attendance_systemlog` - System activity logs
- `attendance_camera` - Camera configurations
- `attendance_notification` - System notifications

## 🚨 Troubleshooting

### Connection Issues
```bash
# Check if containers are running
docker ps

# Check container logs
docker-compose logs postgres
docker-compose logs pgadmin

# Test database connection
python -c "
import psycopg2
conn = psycopg2.connect('host=localhost port=5432 user=face_user password=face_password_2024 dbname=face_recognition_db')
print('Connection successful!')
conn.close()
"
```

### Port Conflicts
If ports 5432 or 5050 are in use:
```bash
# Check what's using the ports
netstat -ano | findstr :5432
netstat -ano | findstr :5050

# Modify docker-compose.yml to use different ports
ports:
  - "5433:5432"  # Change host port to 5433
```

### Permission Issues
```bash
# Reset container permissions
docker-compose down
docker-compose up -d --force-recreate
```

## 🔄 Switching Between Databases

### From SQLite to PostgreSQL (Docker)
1. Stop Django server
2. Update `settings.py` to PostgreSQL config
3. Run `./start-docker-db.bat`
4. Run migrations: `python manage.py migrate`

### From PostgreSQL to SQLite
1. Stop Django server
2. Update `settings.py` DATABASES to SQLite
3. Run migrations: `python manage.py migrate`
4. Stop Docker: `docker-compose down`

## 📈 Benefits of Docker PostgreSQL

- ✅ **No installation required** - Just Docker
- ✅ **Isolated environment** - Doesn't affect host system
- ✅ **Easy backup/restore** - Volume management
- ✅ **Consistent setup** - Same config across machines
- ✅ **Web interface** - pgAdmin for database management
- ✅ **Production ready** - Same PostgreSQL as production

## 🎯 Next Steps

1. ✅ Install Docker Desktop
2. ✅ Run `./start-docker-db.bat`
3. ✅ Access pgAdmin at http://localhost:5050
4. ✅ Start Django: `python manage.py runserver`
5. ✅ Use your face recognition system!

Your face recognition system now uses PostgreSQL in Docker for better performance and scalability! 🚀