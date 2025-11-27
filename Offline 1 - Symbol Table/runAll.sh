#!/bin/bash

OUTPUT_DIR="outputs"
mkdir -p "$OUTPUT_DIR"


g++ -fsanitize=address 2105044_main.cpp -o 2105044_main



./2105044_main sample_input.txt "$OUTPUT_DIR/outSDBMHash.txt" SDBMHash
./2105044_main sample_input.txt "$OUTPUT_DIR/outPolynomialHash.txt" PolynomialHash
./2105044_main sample_input.txt "$OUTPUT_DIR/outDJB2Hash.txt" DJB2Hash
./2105044_main sample_input.txt "$OUTPUT_DIR/outCustomHash.txt" CustomHash


./2105044_main corner.txt "$OUTPUT_DIR/cornerOutputSDBMHash.txt" SDBMHash
./2105044_main corner.txt "$OUTPUT_DIR/cornerOutputPolynomialHash.txt" PolynomialHash
./2105044_main corner.txt "$OUTPUT_DIR/cornerOutputDJB2Hash.txt" DJB2Hash
./2105044_main corner.txt "$OUTPUT_DIR/cornerOutputCustomHash.txt" CustomHash


g++ -fsanitize=address 2105044_report_generator.cpp -o 2105044_report_generator
./2105044_report_generator "$OUTPUT_DIR/final_report.txt"



diff outputs/outSDBMHash.txt sample_output_provided.txt  | wc -l


# bash runAll.sh


