#!/bin/bash

if [ $# -ne 1 ]; then
    echo "Usage: $0 <max_sample_number>"
    exit 1
fi

MAX=$1

for ((N=1; N<=MAX; N++)); do
    echo "======== Input Sample $N ========"

    bash run-script.sh sampleio_abs/input${N}.txt

    count=$(diff output/parserLog.txt sampleio_abs/log${N}.txt | wc -l)
    echo "parserLog.txt diff lines: $count"

    count=$(diff output/errorLog.txt sampleio_abs/error${N}.txt | wc -l)
    echo "errorLog.txt diff lines: $count"

    # icdiff --cols=160 --line-numbers output/parserLog.txt sampleio_abs/log${N}.txt
    # icdiff --cols=160 --line-numbers output/errorLog.txt sampleio_abs/error${N}.txt

    # diff -y --color=always output/parserLog.txt sampleio_abs/log${N}.txt
    # diff -y --color=always output/errorLog.txt sampleio_abs/error${N}.txt
    


    bash clean-script.sh $N
done