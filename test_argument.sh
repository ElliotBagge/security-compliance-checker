#!/bin/bash

if [ "$1" = "--help" ]; then
    echo "Visar hjälpmenyn"
elif [ "$1" = "--version" ]; then
    echo "Version 1.0"
else
    echo "Inget giltigt argument"
fi
