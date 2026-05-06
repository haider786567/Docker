# Docker Setup Guide

This guide provides instructions on how to set up Docker, build an image, and run the app with either Docker directly or Docker Compose.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop) installed and running on your system.

## 1. Build the Docker Image

Navigate to the directory containing your `Dockerfile` (e.g., the `Backend` folder) and run the build command.

```bash
cd Backend
docker build . -t express_server
```

- `.` tells Docker to look for the `Dockerfile` in the current directory.
- `-t express_server` tags (names) your new Docker image as `express_server`.

## 2. Run the Docker Container

Once the image is built, you can run a container from it.

```bash
docker run -p 8080:3000 -d --name my_app_container express_server
```

*Note: The mapping `8080:3000` means your application will be mapped to port 8080 locally (`<host-port>:<container-port>`). This assumes your server listens on port 3000.*

- `-p 8080:3000` maps port 8080 on your local machine to port 3000 inside the Docker container.
- `-d` runs the container in "detached" mode (in the background).
- `--name my_app_container` gives a custom name to your container.

## 3. Useful Docker Commands

Here are some common commands to manage your images and containers:

- **List existing images:**
  ```bash
  docker images
  ```

- **List currently running containers:**
  ```bash
  docker ps
  ```

- **List all containers (running and stopped):**
  ```bash
  docker ps -a
  ```

- **View container logs:**
  ```bash
  docker logs my_app_container
  ```

- **Stop a running container:**
  ```bash
  docker stop my_app_container
  ```

- **Remove a stopped container:**
  ```bash
  docker rm my_app_container
  ```

- **Remove an image:**
  ```bash
  docker rmi express_server
  ```

## 4. Docker Compose for Local Development

Use Docker Compose from the project root to build and run both services together. The current compose file starts the `backend` on port `3000` and the `frontend` on port `5173`, and it mounts both folders for local code sync.

### Current `docker-compose.yml`

```yaml
services:
  backend:
    build:
      context: ./Backend
      dockerfile: dockerfile
    ports:
      - "3000:3000"
    volumes:
      - ./Backend:/app
      - backend_node_modules:/app/node_modules
    command: sh -c "npm ci && node server.js"
  frontend:
    build:
      context: ./Frontend
      dockerfile: dockerfile
    ports:
      - "5173:5173"
    volumes:
      - ./Frontend:/app
      - frontend_node_modules:/app/node_modules
    command: sh -c "npm ci && npm run dev -- --host 0.0.0.0"

volumes:
  backend_node_modules:
  frontend_node_modules:
```

### Docker Compose Commands

- **Build and start both services:**
  ```bash
  docker compose up --build
  ```

- **Start both services in the background:**
  ```bash
  docker compose up -d --build
  ```

- **Start without rebuilding:**
  ```bash
  docker compose up
  ```

- **View logs:**
  ```bash
  docker compose logs -f
  ```

- **List running services:**
  ```bash
  docker compose ps
  ```

- **Stop the stack:**
  ```bash
  docker compose down
  ```

- **Remove containers, networks, and volumes:**
  ```bash
  docker compose down -v
  ```

### When To Rebuild

Use `docker compose up --build` after changing a Dockerfile, adding npm dependencies, or updating the compose configuration. For ordinary code changes in `Backend/` or `Frontend/`, `docker compose up` is usually enough because the folders are mounted into the containers.