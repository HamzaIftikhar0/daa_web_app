#!/bin/bash

# Campus Scheduler - Development Startup Script
# Starts both backend API and Flutter frontend

PROJECT_ROOT="/home/hamza/devops/projects/DAA/project"
PYTHON="/home/hamza/devops/projects/Hamza/bin/python"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Campus Scheduler - Development       ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}\n"

# Check if running as background job
if [[ "$1" == "--daemon" ]]; then
    DAEMON=true
else
    DAEMON=false
fi

# Function to cleanup on exit
cleanup() {
    echo -e "\n${YELLOW}Shutting down...${NC}"
    kill $BACKEND_PID 2>/dev/null || true
    kill $FRONTEND_PID 2>/dev/null || true
    echo -e "${GREEN}✓ Cleaned up${NC}"
}

trap cleanup EXIT

# Start Backend
echo -e "${YELLOW}Starting Backend API...${NC}"
cd "$PROJECT_ROOT/backend"
$PYTHON app.py > /tmp/backend.log 2>&1 &
BACKEND_PID=$!
echo -e "${GREEN}✓ Backend started (PID: $BACKEND_PID)${NC}"
echo -e "  📍 API: http://localhost:5000${NC}\n"

# Wait for backend to be ready
sleep 3

# Start Frontend
echo -e "${YELLOW}Starting Flutter App...${NC}"
cd "$PROJECT_ROOT/flutter_app"

if command -v flutter &> /dev/null; then
    if [[ $DAEMON == true ]]; then
        flutter run -d linux > /tmp/frontend.log 2>&1 &
        FRONTEND_PID=$!
        echo -e "${GREEN}✓ Flutter app started (PID: $FRONTEND_PID)${NC}\n"
    else
        echo -e "${GREEN}Launching Flutter app...${NC}\n"
        flutter run -d linux &
        FRONTEND_PID=$!
    fi
else
    echo -e "${YELLOW}⚠ Flutter not found. Install Flutter to run the app.${NC}"
    echo -e "  Backend API is still running at http://localhost:5000\n"
fi

echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Development environment ready!${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}\n"

echo -e "${BLUE}Available Services:${NC}"
echo -e "  • Backend API: ${GREEN}http://localhost:5000${NC}"
echo -e "  • Health Check: ${GREEN}http://localhost:5000/health${NC}"
echo -e "  • API Docs: ${GREEN}http://localhost:5000${NC}\n"

echo -e "${YELLOW}Logs:${NC}"
echo -e "  • Backend: tail -f /tmp/backend.log"
echo -e "  • Frontend: tail -f /tmp/frontend.log\n"

echo -e "${YELLOW}Press Ctrl+C to stop all services${NC}\n"

# Keep script running
wait
