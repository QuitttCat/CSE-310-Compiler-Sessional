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
    unsigned long long scopeID;
    unsigned long long tableIndex;
    unsigned long long chainingOffset;

public:
    // Constructor
    SymbolInfo(const string& symbolName,const string& symbolType,unsigned long long scopeID,unsigned long long tableIndex=0,unsigned long long  chainingOffset=0)
        : symbolName(symbolName),
          symbolType(symbolType),
          scopeID(scopeID),
          tableIndex(tableIndex),
          chainingOffset(chainingOffset),
          nextSymbolPointer(NULL)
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

    unsigned long long getScopeID()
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

    void setScopeID(unsigned long long scopeID)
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
        os << "<" << symbol.getSymbolName() << "," << symbol.getSymbolType() << ">";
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
