#!/bin/bash

echo "=== Starting AjuaBank System ==="
echo ""

# Function to check and kill process on port
kill_on_port() {
    PORT=$1
    PID=$(lsof -ti:$PORT 2>/dev/null)
    if [ ! -z "$PID" ]; then
        echo "Killing process on port $PORT (PID: $PID)"
        kill -9 $PID 2>/dev/null
        sleep 2
    fi
}

# Kill any existing processes
echo "Cleaning up ports..."
kill_on_port 5007
kill_on_port 5008
kill_on_port 5010
kill_on_port 5011

echo ""
echo "1. Starting Admin Portal on port 5007..."
cd ~/Documents/SONE_FILES/AjuaBank/src/BlazorAdmin
dotnet build > /dev/null 2>&1
if [ $? -eq 0 ]; then
    nohup dotnet run --urls=http://0.0.0.0:5007 > admin.log 2>&1 &
    ADMIN_PID=$!
    echo "   Admin Portal started (PID: $ADMIN_PID)"
    echo "   Log: ~/Documents/SONE_FILES/AjuaBank/src/BlazorAdmin/admin.log"
else
    echo "   ❌ Admin Portal build failed!"
    exit 1
fi

echo ""
echo "2. Starting Customer Portal on port 5011..."
cd ~/Documents/SONE_FILES/AjuaBank/src/CustomerPortal
dotnet build > /dev/null 2>&1
if [ $? -eq 0 ]; then
    nohup dotnet run --urls=http://0.0.0.0:5011 > customer.log 2>&1 &
    CUSTOMER_PID=$!
    echo "   Customer Portal started (PID: $CUSTOMER_PID)"
    echo "   Log: ~/Documents/SONE_FILES/AjuaBank/src/CustomerPortal/customer.log"
else
    echo "   ❌ Customer Portal build failed!"
    exit 1
fi

echo ""
echo "3. Waiting for applications to start..."
sleep 8

echo ""
echo "================================================"
echo "🎉 AjuaBank System Started Successfully!"
echo "================================================"
echo ""
echo "🌐 ADMIN PORTAL:    http://localhost:5007"
echo "   - Username: admin"
echo "   - Password: admin123"
echo ""
echo "🌐 CUSTOMER PORTAL: http://localhost:5011"
echo "   - Username: customer"
echo "   - Password: customer123"
echo ""
echo "================================================"
echo "To stop both applications, run:"
echo "  kill $ADMIN_PID $CUSTOMER_PID"
echo "or"
echo "  pkill -f dotnet"
echo "================================================"

# Keep script running
wait
