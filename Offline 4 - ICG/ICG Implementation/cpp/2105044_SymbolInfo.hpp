#ifndef SYMBOLINFO_H
#define SYMBOLINFO_H
#include <bits/stdc++.h>
using namespace std;

class SymbolInfo
{
private:
    string symbolName;
    string symbolType;
    SymbolInfo *nextSymbolPointer;
    string scopeID;
    unsigned long long tableIndex;
    unsigned long long chainingOffset;
    
    vector<pair<string, string>> parameterList;
    bool isDefinition;
    bool isDeclaration;
    

public:
    int arraySize=0;
    bool isGlobal=false;
    int stackOffset=0;
    bool isArray=false;
    bool isParameter=false;
    int parameterIndex=0;
    string returnType;
    // Constructor
    SymbolInfo(const string& symbolName,const string& symbolType,string scopeID,unsigned long long tableIndex=0,unsigned long long  chainingOffset=0)
        : symbolName(symbolName),
          symbolType(symbolType),
          scopeID(scopeID),
          tableIndex(tableIndex),
          chainingOffset(chainingOffset),
          nextSymbolPointer(NULL),
          returnType(""),
          parameterList(),
          isDefinition(false),
          isDeclaration(false),
          isArray(false)
    {
    }
    // Destructor
    ~SymbolInfo()
    {
        // if(nextSymbolPointer != NULL)
        // {
        //     delete nextSymbolPointer;
        //     nextSymbolPointer=NULL;
        // }
        //delete nextSymbolPointer;
    }

    const string &getReturnType() const { return returnType; }

const vector<pair<string, string>>& getParameterList() const { return parameterList; }

void setParameterList(const vector<pair<string, string>>& parameterList) { this->parameterList = parameterList; }

    bool getIsDefinition() const { return isDefinition; }
    bool getIsDeclaration() const { return isDeclaration; }
    bool getIsArray() const {return isArray;}

    void setReturnType(const string &returnType) { this->returnType = returnType; }
    void setIsDefinition(bool isDefinition) { this->isDefinition = isDefinition; }
    void setIsDeclaration(bool isDeclaration) { this->isDeclaration = isDeclaration; }
    void setIsArray(bool isArray) {this->isArray = isArray;}


    // Getters
    const string &getSymbolName() const
    {
        return symbolName;
    }

    const string &getSymbolType() const
    {
        return symbolType;
    }

    SymbolInfo *getNextSymbolPointer() const
    {
        return nextSymbolPointer;
    }

    string getScopeID()
    {
        return scopeID;
    }

    unsigned long long getTableIndex()
    {
        return tableIndex;
    }

    unsigned long long getChainingOffset()
    {
        return chainingOffset;
    }

    // Setters
    void setSymbolName(const string &symbolName)
    {
        this->symbolName = symbolName;
    }

    void setSymbolType(const string &symbolType)
    {
        this->symbolType = symbolType;
    }

    void setNextSymbolPointer(SymbolInfo *nextSymbolPointer)
    {
        this->nextSymbolPointer = nextSymbolPointer;
    }

    void setScopeID(string scopeID)
    {
        this->scopeID = scopeID;
    }

    void setTableIndex(unsigned long long tableIndex)
    {
        this->tableIndex = tableIndex;
    }

    void setChainingOffset(unsigned long long chainingOffset)
    {
        this->chainingOffset = chainingOffset;
    }

    // Overloaded ostream operator
    friend ostream &operator<<(ostream &os, SymbolInfo &symbol)
    {
        //os << "< " << symbol.getSymbolName() << " : " << symbol.getSymbolType() << " >";
        os << "< " << symbol.getSymbolName() << " : " << "ID" << " >";
        return os;
    }

    // Overloaded == operator
    friend bool operator==(SymbolInfo &first, SymbolInfo &second)
    {
        return first.getSymbolName() == second.getSymbolName() &&
               first.getSymbolType() == second.getSymbolType() &&
               first.getScopeID() == second.getScopeID() &&
               first.getTableIndex() == second.getTableIndex() &&
               first.getChainingOffset() == second.getChainingOffset();
    }
};

#endif
