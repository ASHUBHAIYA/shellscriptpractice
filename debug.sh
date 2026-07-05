#!/bin/bash

set -x
set -e

name="john"
age=25

echo "Debug starting script...."
echo "Debug name is $name"
echo "Debug age is $age"

result=$(( age * 2 ))
echo "Debug result is $result"

ls /nonexistencedir

echo "Debug script completed"
