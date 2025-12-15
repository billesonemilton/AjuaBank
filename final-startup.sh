#!/bin/bash

echo "=== FINAL AJUABANK STARTUP ==="
echo "==============================="

# 1. Clean everything
echo "1. Cleaning up..."
docker-compose down 2>/dev/null
docker rm -f $(docker ps -aq) 2>/dev/null 2>/dev/null
docker volume prune -f
docker system prune -f

# 2. Update docker-compose.yml to remove volumes causing issues
echo "2. Updating docker-compose.yml..."
cat > docker-compose.yml << 'DOCKEREOF'
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_PASSWORD: Password123!
    ports:
      - "5432:5432"
    # Remove volume for now to avoid version conflicts
    # volumes:
    #   - postgres_data:/var/lib/postgresql/data

  rabbitmq:
    image: rabbitmq:3-management-alpine
    ports:
      - "5672:5672"
      - "15672:15672"
    environment:
      RABBITMQ_DEFAULT_USER: admin
      RABBITMQ_DEFAULT_PASS: admin123

  authservice:
    build:
      context: ./src
      dockerfile: AuthService/Dockerfile
    ports:
      - "5002:80"
    environment:
      ASPNETCORE_ENVIRONMENT: Development
      ASPNETCORE_URLS: "http://+:80"

  transactionservice:
    build:
      context: ./src
      dockerfile: TransactionService/Dockerfile
    ports:
      - "5003:80"
    environment:
      ASPNETCORE_ENVIRONMENT: Development
      ASPNETCORE_URLS: "http://+:80"

  frauddetectionservice:
    build:
      context: ./src
      dockerfile: FraudDetectionService/Dockerfile
    ports:
      - "5004:80"
    environment:
      ASPNETCORE_ENVIRONMENT: Development
      ASPNETCORE_URLS: "http://+:80"
DOCKEREOF

# 3. Start infrastructure
echo "3. Starting infrastructure..."
docker-compose up -d postgres rabbitmq
sleep 10

# 4. Build and start services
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

# 5. Check results
echo "5. Checking results..."
sleep 10

echo ""
echo "=== DOCKER STATUS ==="
docker-compose ps

echo ""
echo "=== SERVICE TESTS ==="
echo ""

# Test AuthService
echo "1. AuthService (http://localhost:5002):"
curl -s http://localhost:5002/ || echo "   Not responding"
curl -s http://localhost:5002/api/test || echo "   API not responding"
echo ""

# Test TransactionService
echo "2. TransactionService (http://localhost:5003):"
curl -s http://localhost:5003/ || echo "   Not responding"
curl -s http://localhost:5003/api/test || echo "   API not responding"
echo ""

# Test FraudDetectionService
echo "3. FraudDetectionService (http://localhost:5004):"
curl -s http://localhost:5004/ || echo "   Not responding"
echo ""

# Test RabbitMQ
echo "4. RabbitMQ Management: http://localhost:15672"
echo "   Username: admin"
echo "   Password: admin123"
echo ""

# Test PostgreSQL
echo "5. PostgreSQL: localhost:5432"
echo "   Username: postgres"
echo "   Password: Password123!"
echo ""

echo "=== AJUABANK READY ==="
echo "======================"
echo ""
echo "ACCESS URLs:"
echo "------------"
echo "AuthService:         http://localhost:5002"
echo "TransactionService:  http://localhost:5003"
echo "FraudDetectionService: http://localhost:5004"
echo "RabbitMQ Management: http://localhost:15672"
echo "PostgreSQL:          localhost:5432"
echo ""
echo "To view logs: docker-compose logs -f"
echo "To stop: docker-compose down"
echo "==============================="
