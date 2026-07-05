#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "####### Checking Java Installation #######"
# Updated to look for Java 21 since modern Jenkins requires it
if ! command -v java &> /dev/null; then
    echo "Java is not installed. Installing OpenJDK 21..."
    sudo apt update
    sudo apt install openjdk-21-jre-headless -y
else
    # Check if the installed version is at least Java 21
    JAVA_VER=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
    if [ "$JAVA_VER" -lt 21 ]; then
        echo "Found Java version $JAVA_VER, but Jenkins requires Java 21+. Upgrading..."
        sudo apt update
        sudo apt install openjdk-21-jre-headless -y
    else
        echo "Compatible Java version ($JAVA_VER) is already installed."
    fi
fi

echo "####### Checking Jenkins Status #######"
# Check if Jenkins package is actually installed rather than just running
if ! dpkg -l | grep -q jenkins; then
    echo "Jenkins is not installed. Starting installation..."
    
    # Ensure keyrings directory exists
    sudo mkdir -p /etc/apt/keyrings
    
    # Fetch the 2026 Jenkins signing key
    sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
      https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

    # Add the repository
    echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
      | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
    
    # Update and install
    sudo apt update
    sudo apt install jenkins -y
    
    # Enable and start the service safely
    echo "####### Starting Jenkins Service #######"
    sudo systemctl daemon-reload
    sudo systemctl enable jenkins
    sudo systemctl start jenkins
else 
    echo "Jenkins is already installed."
    # If installed but stopped, turn it back on
    if ! systemctl is-active jenkins --quiet; then
        echo "Jenkins was stopped. Attempting to restart..."
        sudo systemctl daemon-reload
        sudo systemctl reset-failed jenkins
        sudo systemctl start jenkins
    fi
fi

# --- Wait loop to let Jenkins actually transition to running ---
echo "####### Waiting for Jenkins to initialize... #######"
timeout=60
count=0
while ! systemctl is-active jenkins --quiet; do
    if [ $count -ge $timeout ]; then
        echo -e "\nError: Jenkins failed to start within $timeout seconds."
        echo "####### Displaying Last 20 Lines of Logs #######"
        sudo journalctl -u jenkins.service -n 20 --no-pager
        exit 1
    fi
    sleep 2
    count=$((count + 2))
    echo -n "."
done

echo -e "\n\n####### Jenkins successfully started and running! #######"
sudo systemctl status jenkins --no-pager
