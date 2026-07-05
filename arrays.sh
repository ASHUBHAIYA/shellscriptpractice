#!/bin/bash

fruits=("Apple" "Banana" "Orange")

for fruit in  "${fruits[@]}"; do
	echo "Fruits are : $fruit"
done

echo "Using loop:"

index=0

while [ $index -lt ${#fruits[@]} ]; do
	echo "Fruit at index $index: ${fruits[$index]}"
	index=$((index + 1))
done
