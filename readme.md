# Docker Setup Guide

This guide explains what the Docker setup does, how it works, why it helps, and which problems it solves for this project.

## What This Setup Does

This repository contains a backend app and a frontend app. Docker lets you run them in isolated containers so both services start the same way on every machine.

The setup supports two workflows:

- Run the backend as a single container.
- Run the backend and frontend together with Docker Compose for local development.

## Why It Helps

Using Docker here removes a lot of manual setup from the local workflow:

- You do not need to install every runtime and dependency on your host machine.
- The backend and frontend use the same environment every time.
- New developers can start the project with fewer steps.
- Local changes still work because the source folders are mounted into the containers.

## Problems It Solves

This setup is mainly useful for these cases:

- “It works on my machine” issues caused by different Node.js or dependency versions.
- Repeating the same setup steps on every laptop or fresh environment.
- Needing a quick way to run both apps together without manual process management.
- Keeping the container environment close to the project configuration.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop) installed and running on your system.

## 1. Build the Docker Image

Navigate to the directory containing your `Dockerfile` (e.g., the `Backend` folder) and run the build command.

```bash
cd Backend
docker build . -t express_server
```

- `.` tells Docker to look for the `Dockerfile` in the current directory.
- `-t express_server` gives the image a readable name so it is easier to run and manage later.

What this step does:

- Packages the backend app and its runtime into a reusable Docker image.
- Freezes the environment so the same image can be run again later.

## 2. Run the Docker Container

Once the image is built, you can run a container from it.

```bash
docker run -p 8080:3000 -d --name my_app_container express_server
```

*Note: The mapping `8080:3000` means your application will be mapped to port 8080 locally (`<host-port>:<container-port>`). This assumes your server listens on port 3000.*

- `-p 8080:3000` maps port 8080 on your local machine to port 3000 inside the Docker container.
- `-d` runs the container in "detached" mode (in the background).
- `--name my_app_container` gives a custom name to your container.

What this step does:

- Starts the backend inside a container.
- Makes the app reachable through your browser or API client on the host port.
- Keeps the container process separate from your local shell.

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

## How Docker Compose Works Here

Docker Compose is the recommended way to run this repository during development because it starts both services together.

The compose file builds two containers:

- `backend` from `./Backend`
- `frontend` from `./Frontend`

Important project-specific details:

- The repo folders are capitalized, so the compose paths must use `./Backend` and `./Frontend` exactly.
- The Dockerfiles are named `dockerfile` in lowercase, so each service needs an explicit `dockerfile:` field.
- The containers mount the source folders into `/app` so code changes appear immediately.
- The `node_modules` folders are kept in Docker volumes so host files do not overwrite dependencies inside the container.
- Each service runs `npm ci` at startup so the mounted volume still has installed dependencies.

## 4. Docker Compose for Local Development

Use Docker Compose from the project root to build and run both services together. The current compose file starts the `backend` on port `3000` and the `frontend` on port `5173`, and it mounts both folders for local code sync.

This is useful when you want a single command to bring up the full app stack instead of starting the backend and frontend separately.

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