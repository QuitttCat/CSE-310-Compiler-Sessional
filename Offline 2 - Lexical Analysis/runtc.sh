#!/bin/bash



# bash run_flex.sh tokenize4.l input3.txt
# diff  2105044_log.txt input3_log.txt |wc -l
# diff  2105044_token.txt input3_token.txt |wc -l

# bash run_flex.sh tokenize4.l input2.txt
# diff  2105044_log.txt input2_log.txt |wc -l
# diff  2105044_token.txt input2_token.txt |wc -l


# bash run_flex.sh tokenize4.l input1.txt
# diff  2105044_log.txt input1_log.txt |wc -l
# diff  2105044_token.txt input1_token.txt |wc -l



LEX_FILE="2105044.l"
clear

# Function to test a single input
run_test() {
    local input_file=$1
    local base_name=$(basename "$input_file" .txt)

   
    bash run_flex.sh "$LEX_FILE" "$input_file"

    echo -n "Comparing log files for $input_file: "
    diff 2105044_log.txt "${base_name}_log.txt" | wc -l

    echo -n "Comparing token files for $input_file: "
    diff 2105044_token.txt "${base_name}_token.txt" | wc -l

    echo "-----------------------------------"
}

# Run tests for all input files
run_test "input1.txt"
run_test "input2.txt"
run_test "input3.txt"

