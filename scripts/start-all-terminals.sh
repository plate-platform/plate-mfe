#!/bin/bash
cd "$(dirname "$0")/.."

echo "🚀 Starting all Plate Platform MFE services..."
echo ""

# Start shell in terminal 1
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/shell && npm run dev"'
echo "✓ Started Shell on http://localhost:3000"

sleep 1

# Start origin-mfe in terminal 2
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/origin-mfe && npm run dev"'
echo "✓ Started Origin MFE on http://localhost:3001"

sleep 1

# Start workloads-mfe in terminal 3
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/workloads-mfe && npm run dev"'
echo "✓ Started Workloads MFE on http://localhost:3002"

sleep 1

# Start assure-mfe in terminal 4
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/assure-mfe && npm run dev"'
echo "✓ Started Assure MFE on http://localhost:3003"

sleep 1

# Start flows-mfe in terminal 5
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/flows-mfe && npm run dev"'
echo "✓ Started Flows MFE on http://localhost:3004"

sleep 1

# Start plateai-mfe in terminal 6
osascript -e 'tell app "Terminal" to do script "cd /Users/bramha/development/workspace/plate-platform/plate-mfe/plateai-mfe && npm run dev"'
echo "✓ Started PlateAI MFE on http://localhost:3005"

echo ""
echo "✅ All services started in separate terminal windows!"
echo ""
echo "   Shell:      http://localhost:3000"
echo "   Origin:     http://localhost:3001"
echo "   Workloads:  http://localhost:3002"  
echo "   Assure:     http://localhost:3003"
echo "   Flows:      http://localhost:3004"
echo "   PlateAI:    http://localhost:3005"
echo ""
echo "🛑 To stop all: ./scripts/stop-all.sh"
