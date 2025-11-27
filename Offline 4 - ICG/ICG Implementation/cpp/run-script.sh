#!/bin/bash
set -e  # Exit on any error

# Step 1: Generate parser files
echo "Generating ANTLR files..."
java -jar ./antlr/antlr-4.13.2-complete.jar -Dlanguage=Cpp -visitor C2105044Lexer.g4
java -jar ./antlr/antlr-4.13.2-complete.jar -Dlanguage=Cpp -visitor C2105044Parser.g4

# Step 2: Compile
echo "Compiling source files..."
g++ -std=c++17 -w -I/usr/local/include/antlr4-runtime -c \
    C2105044Lexer.cpp \
    C2105044Parser.cpp \
    Ctester.cpp \

# Step 3: Link
echo "Linking..."
g++ -std=c++17 -w \
 C2105044Lexer.o \
 C2105044Parser.o \
 Ctester.o -L/usr/local/lib -lantlr4-runtime -o Ctester.out -pthread 

# Step 4: Run
echo "Running with input: $1"
DYLD_LIBRARY_PATH=/usr/local/lib ./Ctester.out "$1"

bash clean-script.sh

