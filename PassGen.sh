#!/bin/bash

breaker="====================="
application="PassGen"
version=0.0.1
description="a configurable password generator"

echo "$breaker"
echo "$application"
echo "version : $version"
echo "$description"
echo "$breaker"

#variable init
length=0
uppercase="false"
lowercase="false"
symbols="false"
numbers="false"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --length)
            length="$2"
            shift 2
            ;;
        --uppercase)
            uppercase=true
            shift
            ;;
        --lowercase)
            lowercase=true
            shift
            ;;
        --symbols)
            symbols=true
            shift
            ;;
        --numbers)
            numbers=true
            shift
            ;;
        *)
            echo "Uknown argument: $1"
            exit 1
            ;;
    esac
done

echo "Password length: $length"
echo "lowercase enabled $lowercase"
echo "Uppercase enabled: $uppercase"
echo "Symbols : $symbols"
echo "numbers : $numbers"
