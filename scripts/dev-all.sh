#!/bin/bash
echo "🚀 Starting all Plate Platform MFE services..."

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

sh $SCRIPT_DIR/stop-all.sh

# Create logs directory if it doesn't exist
mkdir -p "$BASE_DIR/logs"

# Start all services in background
cd "$BASE_DIR/shell" && PORT=3000 npm run dev > "$BASE_DIR/logs/shell.log" 2>&1 & P1=$!
echo "   ✓ Started Shell (PID: $P1) - http://localhost:3000"

cd "$BASE_DIR/origin-mfe" && PORT=3001 npm run dev > "$BASE_DIR/logs/origin.log" 2>&1 & P2=$!
echo "   ✓ Started Origin MFE (PID: $P2) - http://localhost:3001"

cd "$BASE_DIR/workloads-mfe" && PORT=3002 npm run dev > "$BASE_DIR/logs/workloads.log" 2>&1 & P3=$!
echo "   ✓ Started Workloads MFE (PID: $P3) - http://localhost:3002"

cd "$BASE_DIR/assure-mfe" && PORT=3003 npm run dev > "$BASE_DIR/logs/assure.log" 2>&1 & P4=$!
echo "   ✓ Started Assure MFE (PID: $P4) - http://localhost:3003"

cd "$BASE_DIR/flows-mfe" && PORT=3004 npm run dev > "$BASE_DIR/logs/flows.log" 2>&1 & P5=$!
echo "   ✓ Started Flows MFE (PID: $P5) - http://localhost:3004"

cd "$BASE_DIR/plateai-mfe" && PORT=3005 npm run dev > "$BASE_DIR/logs/plateai.log" 2>&1 & P6=$!
echo "   ✓ Started PlateAI MFE (PID: $P6) - http://localhost:3005"

cd "$BASE_DIR/../apis/ai-chat-api" && npm run dev > "$BASE_DIR/logs/ai-chat-api.log" 2>&1 & P7=$!
echo "   ✓ Started AI Chat API (PID: $P7) - http://localhost:3010"

echo ""
echo "✅ All services started!"
echo "   Shell:          http://localhost:3000"
echo "   Origin:         http://localhost:3001"
echo "   Workloads:      http://localhost:3002"
echo "   Assure:         http://localhost:3003"
echo "   Flows:          http://localhost:3004"
echo "   PlateAI:        http://localhost:3005"
echo "   AI Chat API:    http://localhost:3010"
echo ""
echo "📋 Logs are in $BASE_DIR/logs/"
echo "🛑 To stop all services, run: $SCRIPT_DIR/stop-all.sh"

# Save PIDs to file for stop script
echo "$P1 $P2 $P3 $P4 $P5 $P6 $P7" > /tmp/plate-mfe-pids.txt

# Wait for all background processes
wait $P1 $P2 $P3 $P4 $P5 $P6 $P7
