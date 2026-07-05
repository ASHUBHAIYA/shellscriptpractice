#!/bin/bash

fruits=("Apple" "Orange" "Kiwi")

fruits+=("Grapes")

fruits[1]="Mango"

unset fruits[0]

echo "Modified array"

for fruit in "${fruits[@]}"; do
	echo "Fruits : $fruit"
done

