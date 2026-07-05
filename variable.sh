#!/bin/bash

name=abhishek
age=31
echo "Hey $name your age is $age"


#Arithematic operations
x=10
y=20

sum=$((x + y))

echo "sum of two number $x and $y is $sum"

#concatination
greet="Hello!"
sub="world"

message="$greet,$sub!"
echo $message

# String length

string="Shell Script"
length=${#string}

echo "Length: $length"

#substrin extraction
substring=${string:0:4}

echo "the substring of $string is $substring"

#Command Substitution
current_date=`date`
echo "current date in $current_date"

current_time=$(date +%H:%M:%S)
echo "Current time: $current_time"



####################################################
#Read input with prompt message

read -p "Whats your name : "  name
echo "your name is $name"


read -s -p "your password : " password
echo "your password is $password"


read -t 5 -p "YOu have 5 sec to enter name :"  name
echo "your name is $name"




