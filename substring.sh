#!/bin/bash

string="Hello World!"

substring=${string:2:7}

echo "Substring value: $substring"

#### Searching and replacing   ##############

stri="Hello World Hello"
search="Hello"
replace="hi"
result=${string//$search/$replace}  #replace all occurences

echo "Old string : $string"
echo "New String : $result"
