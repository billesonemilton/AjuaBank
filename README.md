# AjuaBank - Banking Platform with AI Fraud Detection

A modern banking platform built with Blazor Server and microservices architecture featuring AI-powered fraud detection.

## Architecture
- **Blazor Server**: Admin UI running on server with real-time updates
- **API Gateway**: Central routing and authentication
- **Microservices**: Auth, Transactions, Fraud Detection
- **PostgreSQL**: Database for each service
- **RabbitMQ**: Message broker for async communication

## Prerequisites
- Docker & Docker Compose
- .NET 8 SDK
- Node.js (optional, for development)

## Quick Start

1. **Clone and Build**
   ```bash
   git clone <repository-url>
   cd AjuaBank
   docker-compose up --build