#include "2105044_SymbolTable.hpp"
using namespace std;

int main(int argc, char *argv[])
{
    ifstream inputFile(argv[1]);
    ofstream outputFile(argv[2]);
    string defaultHash = "SDBMHash";
    if (argc >= 4)
        defaultHash = argv[3];

    // ifstream inputFile("sample_input.txt");
    // ofstream outputFile("out.txt");

    //  ifstream inputFile("corner.txt");
    // ofstream outputFile("cornerOutput.txt");
    unsigned long long tableSize;
    string line; 
    inputFile>>tableSize;

    // getline(inputFile, line);
    // stringstream sss(line);
    // sss>>tableSize;


    // inputFile.ignore();

    SymbolTable symbolTable(tableSize, defaultHash);

    outputFile << "\tScopeTable# " << symbolTable.getTotalScopeCreated() << " created\n";

    getline(inputFile, line);
    unsigned long long cmdNumber = 1;
    while (getline(inputFile, line))
    {
        line.erase(line.find_last_not_of(' ') + 1);
        stringstream ss(line);
        string cmd;
        ss >> cmd;

        outputFile << "Cmd " << cmdNumber << ": " << line << endl;
        cmdNumber++;

        if (cmd == "I")
        {
            string symbolName, symbolType;
            ss >> symbolName;
            if (symbolName.size() == 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command I\n";
                continue;
            }
            ss >> symbolType;
            if (symbolType.size() == 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command I\n";
                continue;
            }

            if (symbolType == "FUNCTION")
            {
                string returnType;
                ss >> returnType;

                symbolType += ",";
                symbolType += returnType;
                symbolType += "<==(";

                string param;

                ss >> param;
                symbolType += param;

                while (ss >> param)
                {
                    symbolType += ",";
                    symbolType += param;
                }
                symbolType += ")";
                bool f = symbolTable.insert(symbolName, symbolType);
                SymbolInfo *result = symbolTable.lookUpCurrent(symbolName);
                if (f && result)
                {
                    outputFile << "\tInserted in ScopeTable# " << result->getScopeID()
                               << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                }
                else
                {
                    outputFile << "\t'" << symbolName << "' already exists in the current ScopeTable" << endl;
                }
            }
            else if (symbolType == "STRUCT" or symbolType == "UNION")
            {

                // if (0)
                // {
                //     outputFile << "\tNumber of parameters mismatch for the command I\n";
                //     continue;
                // }
                // symbolType += ",{";
                // string type, name;
                // ss >> type >> name;

                // symbolType += "(" + type + "," + name + ")";

                // while (ss >> type >> name)
                // {
                //     symbolType += ",";
                //     symbolType += "(" + type + "," + name + ")";
                // }
                // symbolType += "}";

                string temp;
                int wordCount = 0;
                if (ss.rdbuf()->in_avail() > 0)
                {
                    stringstream remaining(ss.str().substr(ss.tellg()));
                    while (remaining >> temp)
                        wordCount++;

                    if (wordCount % 2 != 0)
                    {
                        outputFile << "\tNumber of parameters mismatch for the command I\n";
                        continue;
                    }

                    string *words = new string[wordCount];
                    for (int i = 0; i < wordCount; i++)
                        ss >> words[i];

                    bool duplicateFound = false;
                    for (int i = 1; i < wordCount; i += 2)
                    {
                        for (int j = i + 2; j < wordCount; j += 2)
                        {
                            if (words[i] == words[j])
                            {
                                duplicateFound = true;
                                break;
                            }
                        }
                        if (duplicateFound)
                            break;
                    }

                    if (duplicateFound)
                    {
                        outputFile << "\tDuplicate variable name found in " << symbolType << " for the command I\n";
                        delete[] words;
                        continue;
                    }

                    string members = "";
                    for (int i = 0; i < wordCount; i += 2)
                    {
                        if (i > 0)
                            members += ",";
                        members += "(" + words[i] + "," + words[i + 1] + ")";
                    }

                    symbolType += ",{" + members + "}";

                    bool f = symbolTable.insert(symbolName, symbolType);
                    SymbolInfo *result = symbolTable.lookUpCurrent(symbolName);
                    if (f && result)
                    {
                        outputFile << "\tInserted in ScopeTable# " << result->getScopeID()
                                   << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                    }
                    else
                    {
                        outputFile << "\t'" << symbolName << "' already exists in the current ScopeTable" << endl;
                    }

                    delete[] words;
                }
                else
                {

                    bool f = symbolTable.insert(symbolName, symbolType);
                    SymbolInfo *result = symbolTable.lookUpCurrent(symbolName);
                    if (f && result)
                    {
                        outputFile << "\tInserted in ScopeTable# " << result->getScopeID()
                                   << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                    }
                    else
                    {
                        outputFile << "\t'" << symbolName << "' already exists in the current ScopeTable" << endl;
                    }
                }
            }
            else
            {
                string rem;
                ss >> rem;
                if (rem.size() != 0)
                {
                    outputFile << "\tNumber of parameters mismatch for the command I\n";
                    continue;
                }
                bool f = symbolTable.insert(symbolName, symbolType);
                SymbolInfo *result = symbolTable.lookUpCurrent(symbolName);
                if (f && result)
                {
                    outputFile << "\tInserted in ScopeTable# " << result->getScopeID()
                               << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                }
                else
                {
                    outputFile << "\t'" << symbolName << "' already exists in the current ScopeTable" << endl;
                }
            }
        }
        else if (cmd == "L")
        {

            string symbolName;
            ss >> symbolName;
            if (symbolName.size() == 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command L\n";
                continue;
            }
            else
            {
                string rem;
                ss >> rem;
                if (rem.size() != 0)
                {
                    outputFile << "\tNumber of parameters mismatch for the command L\n";
                    continue;
                }
                SymbolInfo *result = symbolTable.lookUp(symbolName);
                if (result)
                {
                    outputFile << "\t'" << symbolName << "' found in ScopeTable# " << result->getScopeID()
                               << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                }
                else
                {
                    outputFile << "\t'" << symbolName << "' not found in any of the ScopeTables" << endl;
                }
            }
        }
        else if (cmd == "D")
        {
            string symbolName;
            ss >> symbolName;
            if (symbolName.size() == 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command D\n";
                continue;
            }
            else
            {
                string rem;
                ss >> rem;
                if (rem.size() != 0)
                {
                    outputFile << "\tNumber of parameters mismatch for the command D\n";
                    continue;
                }
                SymbolInfo *result = symbolTable.lookUpCurrent(symbolName);
                if (result)
                {
                    outputFile << "\tDeleted '" << symbolName << "' from ScopeTable# " << result->getScopeID()
                               << " at position " << result->getTableIndex() + 1 << ", " << result->getChainingOffset() << endl;
                }
                if (!symbolTable.remove(symbolName))
                {
                    outputFile << "\tNot found in the current ScopeTable" << endl;
                }
            }
        }
        else if (cmd == "P")
        {
            string command;
            ss >> command;
            if (command.size() == 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command P\n";
                continue;
            }
            string rem;
            ss >> rem;
            if (rem.size() != 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command P\n";
                continue;
            }
            if (command == "C")
                symbolTable.printCurrent(outputFile, 1);
            else if (command == "A")
            {
                symbolTable.printAllScopeTable(outputFile);
            }
            else
            {
                outputFile << "\tInvalid scope type for the P command\n";
            }
        }

        else if (cmd == "S")
        {
            string rem;
            ss >> rem;
            if (rem.size() != 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command E\n";
                continue;
            }
            else
            {
                symbolTable.enterScope();
                outputFile << "\tScopeTable# " << symbolTable.getTotalScopeCreated() << " created\n";
            }
        }
        else if (cmd == "E")
        {
            string rem;
            ss >> rem;
            if (rem.size() != 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command E\n";
                continue;
            }
            else
            {
                if (symbolTable.getCurrentScope()->getScopeUniqueID() == "1")
                {
                    outputFile << "\tScopeTable# " << symbolTable.getCurrentScope()->getScopeUniqueID() << " cannot be removed\n";
                    continue;
                }
                outputFile << "\tScopeTable# " << symbolTable.getCurrentScope()->getScopeUniqueID() << " removed\n";

                symbolTable.exitScope();
            }
        }
        else if (cmd == "Q")
        {

            string rem;
            ss >> rem;
            if (rem.size() != 0)
            {
                outputFile << "\tNumber of parameters mismatch for the command Q\n";
                continue;
            }
            else
            {

                ScopeTable *tempScope = symbolTable.getCurrentScope();
                while (tempScope != NULL)
                {
                    outputFile << "\tScopeTable# " << tempScope->getScopeUniqueID() << " removed\n";
                    tempScope = tempScope->getParentScope();
                }
                break;
            }
        }
        else
        {
            outputFile << "\tUndefined Command\n";
        }
    }

    inputFile.close();
    outputFile.close();

    return 0;
}
