#!/bin/bash
## Installing JAVA
echo "#######   Check JAVA if not install #######"
java --version > /dev/null 2>&1
if [ $? -ne 0 ]; then
sudo apt install openjdk-21-jre -y
else
echo "Java is already installed"
fi

echo "####### Installing Jenkins #######"

echo "/n ####### Checking jenkins version #######"
systemctl is-active jenkins --quiet
if [ $? -ne 0 ]; then
echo "jenkins is not running or not installed, Installing jenkins"
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update
sudo apt install jenkins -y
sudo systemctl enable jenkins
sudo systemctl start jenkins
sudo systemctl status jenkins
else 
echo "jenkins is already installed"
fi
