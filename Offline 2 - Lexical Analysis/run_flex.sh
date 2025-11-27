#!/bin/bash

LEX_FILE="$1"
INPUT_FILE="$2"
OUTPUT_BIN="tokenize"
# clear

if [ $# -ne 2 ]; then
    echo "Usage: $0 <flex.l> <input.txt>"
    exit 1
fi

if [ ! -f "$LEX_FILE" ]; then
    echo "Error: $LEX_FILE not found"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: $INPUT_FILE not found"
    exit 1
fi



flex "$LEX_FILE"



if ! g++ lex.yy.c -o "$OUTPUT_BIN" -lfl; then
    echo "[!] Compilation failed."
    rm -f lex.yy.c
    exit 1
fi


./"$OUTPUT_BIN" "$INPUT_FILE"



rm -f lex.yy.c "$OUTPUT_BIN"
