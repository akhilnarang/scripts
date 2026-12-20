#!/usr/bin/env bash

# Script to install the Crowdin CLI from Crowdin's apt repository

sudo apt update
sudo apt install -y curl gnupg || exit 1
curl -fsSL https://artifacts.crowdin.com/repo/GPG-KEY-crowdin | sudo gpg --dearmor --yes -o /usr/share/keyrings/crowdin.gpg || exit 1
echo "deb [signed-by=/usr/share/keyrings/crowdin.gpg] https://artifacts.crowdin.com/repo/deb/ /" | sudo tee /etc/apt/sources.list.d/crowdin.list > /dev/null
sudo apt update
sudo apt install -y crowdin || exit 1
echo "crowdin-cli installed"
echo ""

# Test crowdin-cli
echo "Your crowdin version:"
crowdin --version
