# Docker Setup Guide

This guide provides instructions on how to set up Docker, build an image, and run a container based on the `Backend` directory of this project.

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

## 4. Docker Compose for Local Development (Code Sync)

To automatically sync your local codebase with the running Docker container without needing to rebuild the image every time you make a change, you can use **Docker Compose** with **Volumes**.

### The `docker-compose.yml` File

Ensure you have a `docker-compose.yml` file in the root of your project. Here is how we configured it to enable local code syncing:

```yaml
services:
  backend:
    build: ./Backend
    ports:
      - "8080:3000"
    volumes:
      # Syncs your local ./Backend folder to the working directory in the container (e.g. /app)
      - ./Backend:/app
      # Uses a named volume for node_modules so local files don't overwrite container modules
      - backend_node_modules:/app/node_modules
    # Starts nodemon in legacy watch mode to detect file changes inside the container
    command: npx nodemon -L /app/server.js

volumes: 
  backend_node_modules:
```
*(Note: Change `/app` to whatever `WORKDIR` is set to in your `Backend/Dockerfile`)*

### Docker Compose Commands

- **Start the setup and sync code:**
  Navigate to the directory containing your `docker-compose.yml` and run:
  ```bash
  docker compose up
  ```
  *(Any changes you make in the `Backend` folder will now immediately reflect inside the container).*

- **Run in the background (detached mode):**
  ```bash
  docker compose up -d
  ```

- **Rebuild the image:**
  If you install new npm packages or change the `Dockerfile`, you need to rebuild:
  ```bash
  docker compose up --build
  ```

- **Stop the containers:**
  ```bash
  docker compose down
  ```