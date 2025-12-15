#!/bin/bash

echo "=========================================="
echo "Starting AjuaBank with Docker Compose"
echo "=========================================="

echo ""
echo "Step 1: Building Docker images..."
docker-compose build

echo ""
echo "Step 2: Starting infrastructure..."
docker-compose up -d postgres rabbitmq

echo ""
echo "Waiting for services to be ready..."
sleep 10

echo ""
echo "Step 3: Starting all services..."
docker-compose up -d

echo ""
echo "=========================================="
echo "Services are starting..."
echo "=========================================="
echo ""
echo "Access URLs:"
echo "  - Admin Dashboard: http://localhost:5005"
echo "  - API Gateway:     http://localhost:5000"
echo "  - RabbitMQ Admin:  http://localhost:15672"
echo ""
echo "Default Credentials:"
echo "  - RabbitMQ: admin / admin123"
echo "  - PostgreSQL: postgres / Password123!"
echo ""
echo "To view logs: docker-compose logs -f"
echo "To stop: docker-compose down"
echo "=========================================="