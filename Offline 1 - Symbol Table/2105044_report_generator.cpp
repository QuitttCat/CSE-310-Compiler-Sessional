#include <bits/stdc++.h>
#include "2105044_SymbolTable.hpp"
using namespace std;

int main(int argc, char* argv[])
{

    int result = system("python3 2105044_input_generator.py");
    ifstream inputFile("input_for_report.txt");
    ofstream outputFile(argv[1]);


    unsigned long long tableSize;
    inputFile >> tableSize;
    inputFile.ignore();

    string hashFunctions[4] = {"SDBMHash", "PolynomialHash", "DJB2Hash", "CustomHash"};
    outputFile << "Hash Function Performance Report\n\n";
    outputFile << "Table Size: 11 \n\n";
    
   
    for (string hashFunc : hashFunctions)
    {
        
        SymbolTable symbolTable(tableSize,hashFunc);

        string line;
        while (getline(inputFile, line))
        {
            stringstream ss(line);
            string cmd;
            ss >> cmd;

            if (cmd == "I")
            {
                string symbolName, symbolType;
                ss >> symbolName >> symbolType;
                symbolTable.insert(symbolName, symbolType);
            }
            else if (cmd == "S")
            {
                symbolTable.enterScope();
            }
        }

    
        double avgCollisionRate = symbolTable.avarageCollisonRatio();
        outputFile << "Hash Function: " << hashFunc << ", Average Collision Rate: " << avgCollisionRate << endl;
        outputFile << "------------------------------------------------------------------------------------------\n" << endl;
        inputFile.clear();
        inputFile.seekg(0, ios::beg);
    }

    HashLibrary* hash=new HashLibrary();
    hash->logAllHashFunctionsInfo(outputFile);
    inputFile.close();
    outputFile.close();
    delete hash;
}