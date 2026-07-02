#!/bin/bash

echo "Stopping old containers..."

docker rm -f vote result worker redis db 2>/dev/null || true

echo "Creating network..."

docker network create voting-network 2>/dev/null || true

echo "Pulling latest images..."

docker pull priyanshu907/vote-app:v1
docker pull priyanshu907/result-app:v1
docker pull priyanshu907/worker-app:v1

echo "Starting Redis..."

docker run -d \
  --name redis \
  --network voting-network \
  redis:alpine

echo "Starting PostgreSQL..."

docker run -d \
  --name db \
  --network voting-network \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  postgres:15-alpine

sleep 10

echo "Starting Vote App..."

docker run -d \
  --name vote \
  --network voting-network \
  -p 9080:80 \
  priyanshu907/vote-app:v1

echo "Starting Result App..."

docker run -d \
  --name result \
  --network voting-network \
  -p 8081:80 \
  priyanshu907/result-app:v1

echo "Starting Worker..."

docker run -d \
  --name worker \
  --network voting-network \
  priyanshu907/worker-app:v1

echo "Deployment Completed!"

docker ps
