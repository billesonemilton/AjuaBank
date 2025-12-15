#!/bin/bash

echo "Starting AjuaBank with clean setup..."
echo "====================================="

# Stop and remove everything
echo "1. Cleaning up..."
docker-compose down
docker volume rm ajuabank_postgres_data 2>/dev/null || true

# Wait a bit
sleep 2

# Start infrastructure first
echo "2. Starting PostgreSQL and RabbitMQ..."
docker-compose up -d postgres rabbitmq

# Wait for them to be ready
echo "3. Waiting for services to be ready..."
sleep 10

# Build and start services one by one
echo "4. Building and starting services..."

echo "   - Building AuthService..."
docker-compose build authservice
docker-compose up -d authservice
sleep 5

echo "   - Building TransactionService..."
docker-compose build transactionservice
docker-compose up -d transactionservice
sleep 5

echo "   - Building FraudDetectionService..."
docker-compose build frauddetectionservice
docker-compose up -d frauddetectionservice
sleep 5

echo ""
echo "5. Checking services..."
echo "======================="

docker-compose ps

echo ""
echo "6. Testing endpoints..."
echo "======================"

echo "Waiting a bit more for services to stabilize..."
sleep 10

echo ""
echo "Testing services:"
echo "-----------------"

# Test each service
for port in 5002 5003 5004; do
  echo -n "Port $port: "
  if curl -s http://localhost:$port/health > /dev/null 2>&1; then
    echo "✓ Healthy"
  else
    echo "✗ Not responding"
  fi
done

echo ""
echo "7. URLs:"
echo "========"
echo "RabbitMQ Management: http://localhost:15672 (admin/admin123)"
echo "PostgreSQL: localhost:5432 (postgres/Password123!)"
echo ""
echo "Services:"
echo "  AuthService: http://localhost:5002"
echo "  TransactionService: http://localhost:5003"
echo "  FraudDetectionService: http://localhost:5004"
echo ""
echo "To view logs: docker-compose logs -f"
echo "To stop: docker-compose down"
echo "====================================="