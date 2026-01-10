#!/bin/bash

# JARRO QA Deployment Script
# This script builds and deploys the Flutter web app to QA environment
# run ./deploy-prod.sh to deploy to production
set -e  # Exit on error

echo "🚀 JARRO QA Deployment Script"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Clean previous build
echo -e "${BLUE}📦 Step 1: Cleaning previous build...${NC}"
flutter clean
echo -e "${GREEN}✓ Clean completed${NC}"
echo ""

# Step 2: Get dependencies
echo -e "${BLUE}📥 Step 2: Getting dependencies...${NC}"
flutter pub get
echo -e "${GREEN}✓ Dependencies installed${NC}"
echo ""

# Step 3: Build for QA
echo -e "${BLUE}🔨 Step 3: Building for QA...${NC}"
echo -e "${YELLOW}Using QA API: https://qa-api.jarro.in${NC}"
flutter build web --dart-define=BASE_URL=https://qa-api.jarro.in --release
echo -e "${GREEN}✓ Build completed successfully${NC}"
echo ""

# Step 4: Deploy to Firebase Hosting (QA)
echo -e "${BLUE}🌐 Step 4: Deploying to Firebase Hosting (QA)...${NC}"
firebase deploy --only hosting:qa
echo -e "${GREEN}✓ Deployment completed successfully${NC}"
echo ""

echo -e "${GREEN}🎉 SUCCESS! JARRO QA deployment completed!${NC}"
echo -e "${BLUE}🔗 Your app should be live at: https://qa.jarro.in${NC}"
echo ""
