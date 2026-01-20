#!/bin/bash
echo "🚀 Starting all Plate Platform services..."

# Create logs directory if it doesn't exist
mkdir -p logs

# Start all services in background
cd shell && npm run dev > ../logs/shell.log 2>&1 & P1=$!
echo "   Started Shell (PID: $P1) - http://localhost:3000"

# Uncomment when MFEs are created
# cd ../infrastructure-mfe && npm run dev > ../logs/infra.log 2>&1 & P2=$!
# echo "   Started Infrastructure MFE (PID: $P2) - http://localhost:3001"

# cd ../flows-mfe && npm run dev > ../logs/flows.log 2>&1 & P3=$!
# echo "   Started Flows MFE (PID: $P3) - http://localhost:3002"

# cd ../assure-mfe && npm run dev > ../logs/assure.log 2>&1 & P4=$!
# echo "   Started Assure MFE (PID: $P4) - http://localhost:3003"

# cd ../workloads-mfe && npm run dev > ../logs/workloads.log 2>&1 & P5=$!
# echo "   Started Workloads MFE (PID: $P5) - http://localhost:3004"

echo ""
echo "✅ Services started!"
echo "   Shell:          http://localhost:3000"
echo "   Infrastructure: http://localhost:3001 (not created yet)"
echo "   Flows:          http://localhost:3002 (not created yet)"
echo "   Assure:         http://localhost:3003 (not created yet)"
echo "   Workloads:      http://localhost:3004 (not created yet)"
echo ""
echo "📋 Logs are in ./logs/"
echo "🛑 To stop all services, run: ./scripts/stop-all.sh"

# Wait for all background processes
wait $P1 # $P2 $P3 $P4 $P5
