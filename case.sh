#!/bin/bash

fruit="apple"

case $fruit in
	"apple")
		echo "its an apple"
		;;
	"banana")
		echo "its a banana"
		;;
	"guava")
		echo "its a guava"
		;;
	*)
		echo "unkown fruit"
		;;
esac

