#ifndef SCOPETABLE_H
#define SCOPETABLE_H
#include <bits/stdc++.h>
using namespace std;
#include "2105044_SymbolInfo.hpp"
#include "2105044_hashLibrary.hpp"

class ScopeTable
{
private:
    SymbolInfo **table;
    ScopeTable *parentScope;
    string ScopeUniqueID;
    unsigned long long totalRows;
    unsigned long long totalNestedScope;
    HashLibrary *hashProvider;
    unsigned long long collision;

public:
    ScopeTable(unsigned long long totalRows, ScopeTable *parentScope, string ScopeUniqueID, HashLibrary *hashProvider)
    {
        this->hashProvider = hashProvider;
        this->totalRows = totalRows;
        this->totalNestedScope = 0;
        if (parentScope == nullptr)
            this->ScopeUniqueID = ScopeUniqueID;
        else
            this->ScopeUniqueID = ScopeUniqueID + "." + to_string(parentScope->getTotalNestedScope());

        this->parentScope = parentScope;
        this->table = new SymbolInfo *[totalRows];
        for (int i = 0; i < totalRows; ++i)
        {
            table[i] = NULL;
        }
        collision = 0;
    }

    ~ScopeTable()
    {
        // if (parentScope != NULL)
        //     parentScope->setTotalNestedScope(parentScope->getTotalNestedScope() - 1);
        for (int i = 0; i < totalRows; i++)
        {
            SymbolInfo *current = table[i];
            while (current != NULL)
            {
                SymbolInfo *copy = current;
                current = current->getNextSymbolPointer();
                delete copy;
            }
        }
        delete[] table;
    }

    double collisionRatio()
    {
        return (double)collision / (double)totalRows;
    }

    bool insert(const string &symbolName, const string &symbolType)
    {

        unsigned long long index = hashProvider->getHash(symbolName, totalRows) % totalRows;
        if (table[index] != NULL)
            this->collision++;

        SymbolInfo *currentSymbol = table[index];
        SymbolInfo *previousSymbol = NULL;
        int insertOffset = 1;

        while (currentSymbol != NULL)
        {
            if (currentSymbol->getSymbolName() == symbolName)
            {
                return false;
            }
            previousSymbol = currentSymbol;
            currentSymbol = currentSymbol->getNextSymbolPointer();
            insertOffset++;
        }

        SymbolInfo *Symbol = new SymbolInfo(symbolName, symbolType, ScopeUniqueID, index, insertOffset);

        if (table[index] == NULL)
            table[index] = Symbol;
        else
            previousSymbol->setNextSymbolPointer(Symbol);

        return true;
    }

    // SymbolInfo *ScopeTable::lookUp(const string &symbolName)
    // {
    //     unsigned long long index = hashProvider->SDBMHash(symbolName) % totalRows;
    //     SymbolInfo* iterateThrouh=table[index];
    //     while (iterateThrouh)
    //     {
    //         if(iterateThrouh->getSymbolName()==symbolName) return iterateThrouh;
    //     }
    //     return NULL;
    // }

    SymbolInfo *lookUp(const string &symbolName)
    {
        unsigned long long index = hashProvider->getHash(symbolName, totalRows) % totalRows;
        // if (table[index] != NULL)
        //     this->collision++;
        SymbolInfo *currentSymbol = table[index];
        int offset = 1;

        while (currentSymbol != NULL)
        {
            if (currentSymbol->getSymbolName() == symbolName)
            {
                currentSymbol->setTableIndex(index);
                currentSymbol->setChainingOffset(offset);
                currentSymbol->setScopeID(ScopeUniqueID);
                return currentSymbol;
            }

            currentSymbol = currentSymbol->getNextSymbolPointer();
            offset++;
        }

        return NULL;
    }

    bool Delete(const string &symbolName)
    {
        unsigned long long index = hashProvider->getHash(symbolName, totalRows) % totalRows;
        // if (table[index] != NULL)
        //     this->collision++;

        SymbolInfo *currentSymbol = table[index];
        SymbolInfo *previousSymbol = NULL;

        while (currentSymbol != NULL)
        {
            if (currentSymbol->getSymbolName() == symbolName)
            {
                if (previousSymbol == NULL)
                    table[index] = currentSymbol->getNextSymbolPointer();
                else
                    previousSymbol->setNextSymbolPointer(currentSymbol->getNextSymbolPointer());

                currentSymbol->setNextSymbolPointer(NULL);
                delete currentSymbol;
                return true;
            }
            previousSymbol = currentSymbol;
            currentSymbol = currentSymbol->getNextSymbolPointer();
        }
        return false;
    }

    void printScope(ostream &os, unsigned long long numberOfTabs = 1)
    {   numberOfTabs=0;

        for (int i = 0; i < numberOfTabs; ++i)
        {
            os << "\t";
        }
        os << "ScopeTable # " << ScopeUniqueID << endl;

        for (int i = 0; i < totalRows; ++i)
        {
            SymbolInfo *currentSymbol = table[i];
            if(currentSymbol){
            for (int j = 0; j < numberOfTabs; ++j)
            {
                os << "\t";
            }
            os << i  << " --> ";
            while (currentSymbol != NULL)
            {

                os << *currentSymbol << "";
                currentSymbol = currentSymbol->getNextSymbolPointer();
            }
            os << endl;
        }}
    }

    string getScopeUniqueID()
    {
        return ScopeUniqueID;
    }

    void setScopeUniqueID(string scopeUniqueID)
    {
        this->ScopeUniqueID = scopeUniqueID;
    }

    unsigned long long getCollision()
    {
        return this->collision;
    }

    void setCollision(unsigned long long Collision)
    {
        this->collision = collision;
    }

    ScopeTable *getParentScope() const
    {
        return parentScope;
    }

    void setParentScope(ScopeTable *parentScope)
    {
        this->parentScope = parentScope;
    }

    unsigned long long getTotalRows()
    {
        return totalRows;
    }

    void setTotalRows(unsigned long long totalRows)
    {
        this->totalRows = totalRows;
    }

    unsigned long long getTotalNestedScope()
    {
        return totalNestedScope;
    }

    void setTotalNestedScope(unsigned long long totalNestedScope)
    {
        this->totalNestedScope = totalNestedScope;
    }

    HashLibrary *getHashProvider() const
    {
        return hashProvider;
    }

    void setHashProvider(HashLibrary *hashProvider)
    {
        this->hashProvider = hashProvider;
    }
};

#endif
