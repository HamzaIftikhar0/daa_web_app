#!/bin/bash

# Campus Scheduler - Development Setup Script
set -e

echo "🚀 Campus Scheduler - Workbench Setup"
echo "======================================"

PROJECT_ROOT="/home/hamza/devops/projects/DAA/project"
PYTHON="/home/hamza/devops/projects/Hamza/bin/python"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}[1/4] Checking Python environment...${NC}"
$PYTHON --version
echo -e "${GREEN}✓ Python environment OK${NC}\n"

echo -e "${YELLOW}[2/4] Installing backend dependencies...${NC}"
cd "$PROJECT_ROOT/backend"
$PYTHON -m pip install -q -r requirements.txt
echo -e "${GREEN}✓ Backend dependencies installed${NC}\n"

echo -e "${YELLOW}[3/4] Setting up Flutter...${NC}"
cd "$PROJECT_ROOT/flutter_app"
if command -v flutter &> /dev/null; then
    flutter pub get > /dev/null 2>&1
    echo -e "${GREEN}✓ Flutter dependencies installed${NC}\n"
else
    echo -e "${RED}⚠ Flutter not found. Install Flutter first.${NC}\n"
fi

echo -e "${YELLOW}[4/4] Configuration status${NC}"
if [ -f "$PROJECT_ROOT/backend/.env" ]; then
    echo -e "${GREEN}✓ Backend .env configured${NC}"
else
    echo -e "${RED}✗ Backend .env missing${NC}"
fi

echo -e "\n${GREEN}======================================"
echo "Setup Complete! 🎉"
echo "======================================${NC}\n"

echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Start Backend:  cd $PROJECT_ROOT/backend && python app.py"
echo "2. Start Frontend: cd $PROJECT_ROOT/flutter_app && flutter run -d linux"
echo ""
echo -e "${YELLOW}API Base URL: http://localhost:5000${NC}"
echo -e "${YELLOW}Flutter App connects to: http://localhost:5000${NC}\n"
