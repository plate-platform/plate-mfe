#!/bin/bash
echo "🚀 Starting all Plate Platform MFE services..."

# Create logs directory if it doesn't exist
mkdir -p logs

# Start all services in background
cd shell && npm run dev > ../logs/shell.log 2>&1 & P1=$!
echo "   ✓ Started Shell (PID: $P1) - http://localhost:3000"

cd ../origin-mfe && npm run dev > ../logs/origin.log 2>&1 & P2=$!
echo "   ✓ Started Origin MFE (PID: $P2) - http://localhost:3001"

cd ../workloads-mfe && npm run dev > ../logs/workloads.log 2>&1 & P3=$!
echo "   ✓ Started Workloads MFE (PID: $P3) - http://localhost:3002"

cd ../assure-mfe && npm run dev > ../logs/assure.log 2>&1 & P4=$!
echo "   ✓ Started Assure MFE (PID: $P4) - http://localhost:3003"

cd ../flows-mfe && npm run dev > ../logs/flows.log 2>&1 & P5=$!
echo "   ✓ Started Flows MFE (PID: $P5) - http://localhost:3004"

cd ../plateai-mfe && npm run dev > ../logs/plateai.log 2>&1 & P6=$!
echo "   ✓ Started PlateAI MFE (PID: $P6) - http://localhost:3005"

echo ""
echo "✅ All services started!"
echo "   Shell:          http://localhost:3000"
echo "   Origin:         http://localhost:3001"
echo "   Workloads:      http://localhost:3002"
echo "   Assure:         http://localhost:3003"
echo "   Flows:          http://localhost:3004"
echo "   PlateAI:        http://localhost:3005"
echo ""
echo "📋 Logs are in ./logs/"
echo "🛑 To stop all services, run: ./scripts/stop-all.sh"

# Save PIDs to file for stop script
echo "$P1 $P2 $P3 $P4 $P5 $P6" > /tmp/plate-mfe-pids.txt

# Wait for all background processes
wait $P1 $P2 $P3 $P4 $P5 $P6
