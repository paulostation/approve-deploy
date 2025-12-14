#!/bin/bash

# Setup script for ApprovePayment project
# This script adds all required git submodules

set -e

echo "Setting up ApprovePayment git submodules..."

# Add git submodules
echo "Adding approvepay submodule..."
git submodule add git@github.com:paulostation/approvepay.git approvepay

echo "Adding integracao-cartos submodule..."
git submodule add git@github.com:paulostation/integracao-cartos.git integracao-cartos

echo "Adding mock-bank submodule..."
git submodule add git@github.com:paulostation/mock-bank.git mock-bank

echo "Adding approvepay-front submodule..."
git submodule add git@github.com:paulostation/approvepay-front.git approvepay-front

echo "Initializing and updating submodules..."
git submodule update --init --recursive

echo ""
echo "Submodules setup complete!"
echo ""
echo "Next steps:"
echo "  1. Copy environment files:"
echo "     cp .env-dev.example .env-dev"
echo "     cp .env-local.example .env-local"
echo "     cp .env-cartos.example .env-cartos"
echo "     cp .env-front.example .env-front"
echo ""
echo "  2. Create certificates directory:"
echo "     mkdir -p certificates"
echo ""
echo "  3. Start the services:"
echo "     docker-compose up -d"
