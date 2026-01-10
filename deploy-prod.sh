#!/bin/bash

# JARRO Production Deployment Script
# This script builds and deploys the Flutter web app to production

set -e  # Exit on error

echo "🚀 JARRO Production Deployment Script"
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

# Step 3: Build for production
echo -e "${BLUE}🔨 Step 3: Building for production...${NC}"
echo -e "${YELLOW}Using Production API: https://api.jarro.in${NC}"
flutter build web --dart-define=BASE_URL=https://api.jarro.in --release
echo -e "${GREEN}✓ Build completed successfully${NC}"
echo ""

# Step 4: Deploy to Firebase Hosting (Production)
echo -e "${BLUE}🌐 Step 4: Deploying to Firebase Hosting (Production)...${NC}"
firebase deploy --only hosting:prod
echo -e "${GREEN}✓ Deployment completed successfully${NC}"
echo ""

echo -e "${GREEN}🎉 SUCCESS! JARRO Production deployment completed!${NC}"
echo -e "${BLUE}🔗 Your app should be live at: https://admin.jarro.in${NC}"
echo ""
