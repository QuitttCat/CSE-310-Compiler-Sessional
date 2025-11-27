import random
import os


total_insert=10000
file_name="input_for_report.txt"
script_directory = os.path.dirname(os.path.realpath(__file__))

common_variable_names = [
    "count", "index", "i", "j", "k", "temp", "result", "sum", "value", "max", "min",
    "flag", "array", "ptr", "length", "size", "num", "x", "y", "z", "name", "data",
    "input", "output", "counter", "iterator", "key", "element", "temp_value", "start", 
    "end", "mid", "first", "second", "third", "total", "average", "left", "right", 
    "next", "prev", "head", "tail", "current", "prev_node", "next_node", "node", "value1", "value2"
]

# roll : 2105044

symbols = [
    "int", "float", "char", "double", "long", "short", "bool", "string", "void", "class", "struct", "union",
    "public", "private", "protected", "virtual", "static", "inline", "const", "mutable", "friend", "namespace", 
    "template", "typename", "explicit", "operator", "new", "delete", "try", "catch", "throw", "if", "else", "for",
    "while", "do", "switch", "case", "break", "continue", "return", "sizeof", "alignof", "typeof", "decltype", 
    "dynamic_cast", "static_cast", "reinterpret_cast", "const_cast", "namespace", "using", "typeid", "nullptr", 
    "reinterpret_cast", "static_assert", "consteval", "constinit", "default", "requires", "typename", "false", "true"
]

symbol_names = [random.choice(common_variable_names) + str(i) for i in range(total_insert)]
symbol_types = random.choices(symbols, k=total_insert)

file_path = os.path.join(script_directory, file_name)

with open(file_path, 'w') as file:
    file.write("11\n") 
    for i in range(total_insert):
        file.write(f"I {symbol_names[i]} {symbol_types[i]}\n")
        if (i) % (20) == 0:
            file.write("S\n")

print(f"File saved at: {file_path}")
