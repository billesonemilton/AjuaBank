#!/bin/bash

echo "=== Starting AjuaBank Admin Portal ==="

# Kill any existing processes on port 5007
echo "Checking port 5007..."
PID=$(lsof -ti:5007 2>/dev/null)
if [ ! -z "$PID" ]; then
    echo "Port 5007 is in use (PID: $PID). Trying port 5008..."
    PORT=5008
else
    PORT=5007
fi

# Check if port 5008 is also in use
if [ "$PORT" = "5008" ]; then
    PID2=$(lsof -ti:5008 2>/dev/null)
    if [ ! -z "$PID2" ]; then
        echo "Port 5008 is also in use. Killing process..."
        kill -9 $PID2 2>/dev/null
        sleep 2
    fi
fi

echo "Starting Admin Portal on port $PORT..."

cd ~/Documents/SONE_FILES/AjuaBank/src/BlazorAdmin
dotnet run --urls=http://0.0.0.0:$PORT

