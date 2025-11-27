#include <iostream>
#include <fstream>
#include <string>
#include<bits/stdc++.h>
#include "antlr4-runtime.h"
#include "C2105044Lexer.h"
#include "C2105044Parser.h"
#include "2105044_SymbolTable.hpp"  
#include "2105044_utils.hpp"





using namespace antlr4;
using namespace std;


// class FailFastErrorStrategy : public antlr4::DefaultErrorStrategy {
// public:
//     void recover(antlr4::Parser *recognizer, std::exception_ptr e) override {
//         throw antlr4::ParseCancellationException("Parsing stopped: error recovery is disabled.");
//     }

//     antlr4::Token* recoverInline(antlr4::Parser *recognizer) override {
//         throw antlr4::ParseCancellationException("Parsing stopped: error recovery is disabled.");
//     }

//     void sync(antlr4::Parser *recognizer) override {
//     }
// };



ofstream temp;
ofstream parserLogFile; // global output stream
ofstream errorFile; // global error stream
ofstream lexLogFile; // global lexer log stream
ofstream asmfile;
ofstream optasmfile;

int syntaxErrorCount=0;
 bool enter=true;

SymbolTable *symbolTable = nullptr;

int main(int argc, const char* argv[]) {
    if (argc < 2) {
        cerr << "Usage: " << argv[0] << " <input_file>" << endl;
        return 1;
    }
     symbolTable = new SymbolTable(7);
    

    // ---- Input File ----
    ifstream inputFile(argv[1]);
    if (!inputFile.is_open()) {
        cerr << "Error opening input file: " << argv[1] << endl;
        return 1;
    }

    string outputDirectory = "output/";
    string tempFileName = outputDirectory + "temp.txt";
    string parserLogFileName = outputDirectory + "parserLog.txt";
    string errorFileName = outputDirectory + "errorLog.txt";
    string lexLogFileName = outputDirectory + "lexerLog.txt";
    string asmFileName = outputDirectory + "asmfile.asm";


    std::vector<std::tuple<std::string, std::string, int>> ds = {};

    // create output directory if it doesn't exist
    system(("mkdir -p " + outputDirectory).c_str());

    // ---- Output Files ----
    temp.open(tempFileName);
    if (!temp.is_open()) {
        cerr << "Error opening temporary file: " << tempFileName << endl;
        return 1;
    }
    parserLogFile.open(parserLogFileName);
    if (!parserLogFile.is_open()) {
        cerr << "Error opening parser log file: " << parserLogFileName << endl;
        return 1;
    }

    errorFile.open(errorFileName);
    if (!errorFile.is_open()) {
        cerr << "Error opening error log file: " << errorFileName << endl;
        return 1;
    }

    lexLogFile.open(lexLogFileName);
    if (!lexLogFile.is_open()) {
        cerr << "Error opening lexer log file: " << lexLogFileName << endl;
        return 1;
    }

    asmfile.open(asmFileName);
    if (!asmfile.is_open()) {
        cerr << "Error opening ASM file: " << asmFileName << endl;
        return 1;
    }

    optasmfile.open(outputDirectory + "optasmfile.asm");
    if (!optasmfile.is_open()) {
        cerr << "Error opening optimized ASM file: " << outputDirectory + "optasmfile.asm" << endl;
        return 1;
    }
    // ---- Parsing Flow ----
    ANTLRInputStream input(inputFile);
    C2105044Lexer lexer(&input);
    CommonTokenStream tokens(&lexer);
    C2105044Parser parser(&tokens);

    

    // this is necessary to avoid the default error listener and use our custom error handling
    parser.removeErrorListeners();
    // parser.setErrorHandler(std::make_shared<FailFastErrorStrategy>());
    // start parsing at the 'start' rule
    parser.start();

    // clean up
    delete symbolTable;
    symbolTable = nullptr;

    inputFile.close();
    parserLogFile.close();
    errorFile.close();
    lexLogFile.close();
    asmfile.close();
    cout << "Parsing completed. Check the output files for details.\n\n" << endl;
    return 0;
}


