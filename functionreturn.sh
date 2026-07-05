#!/bin/bash

calculatesum() {
 	local num1="$1"
	local num2="$2"
	local sum=$(( num1 + num2 ))
	echo "$sum"
	return $sum
}

result=$(calculatesum 10 20)
echo "Sum: $result"
