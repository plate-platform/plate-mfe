#!/bin/bash
echo "🛑 Stopping all Plate Platform services..."

# Kill all processes on ports 3000-3005
lsof -ti:3000,3001,3002,3003,3004,3005 | xargs kill -9 2>/dev/null

if [ $? -eq 0 ]; then
  echo "✅ All services stopped"
else
  echo "ℹ️  No services were running on ports 3000-3005"
fi

# Clean up PID file
rm -f /tmp/plate-mfe-pids.txt
