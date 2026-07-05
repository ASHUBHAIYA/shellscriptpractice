#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# --- COLOR DEFINITIONS ---
NC='\033[0m'        # No Color
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
B_GREEN='\033[1;32m'

echo -e "${CYAN}####### Checking Java Installation #######${NC}"
if ! command -v java &> /dev/null; then
    echo -e "${YELLOW}Java is not installed. Installing OpenJDK 21...${NC}"
    sudo apt update
    sudo apt install openjdk-21-jre-headless -y
else
    JAVA_VER=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
    if [ "$JAVA_VER" -lt 21 ]; then
        echo -e "${YELLOW}Found Java version $JAVA_VER, but Jenkins requires Java 21+. Upgrading...${NC}"
        sudo apt update
        sudo apt install openjdk-21-jre-headless -y
    else
        echo -e "${GREEN}Compatible Java version ($JAVA_VER) is already installed.${NC}"
    fi
fi

echo -e "${CYAN}####### Checking Jenkins Status #######${NC}"
if ! dpkg -l | grep -q jenkins; then
    echo -e "${YELLOW}Jenkins is not installed. Starting installation...${NC}"
    
    sudo mkdir -p /etc/apt/keyrings
    sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
      https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

    echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
      | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
    
    sudo apt update
    sudo apt install jenkins -y
    
    echo -e "${CYAN}####### Starting Jenkins Service #######${NC}"
    sudo systemctl daemon-reload
    sudo systemctl enable jenkins
    sudo systemctl start jenkins
else 
    echo -e "${GREEN}Jenkins is already installed.${NC}"
    if ! systemctl is-active jenkins --quiet; then
        echo -e "${YELLOW}Jenkins was stopped. Attempting to restart...${NC}"
        sudo systemctl daemon-reload
        sudo systemctl reset-failed jenkins
        sudo systemctl start jenkins
    fi
fi

# --- Wait loop to let Jenkins transition to running ---
echo -e "${CYAN}####### Waiting for Jenkins to initialize... #######${NC}"
timeout=60
count=0
while ! systemctl is-active jenkins --quiet; do
    if [ $count -ge $timeout ]; then
        echo -e "\n${RED}Error: Jenkins failed to start within $timeout seconds.${NC}"
        echo -e "${RED}####### Displaying Last 20 Lines of Logs #######${NC}"
        sudo journalctl -u jenkins.service -n 20 --no-pager
        exit 1
    fi
    sleep 2
    count=$((count + 2))
    echo -n "."
done

echo -e "\n\n${B_GREEN}####### Jenkins successfully started and running! #######${NC}"
sudo systemctl status jenkins --no-pager
