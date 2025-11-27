#ifndef SYMBOLTABLE_HPP
#define SYMBOLTABLE_HPP
#include "2105044_ScopeTable.hpp"
#include <bits/stdc++.h>
using namespace std;

class SymbolTable
{
private:
    ScopeTable *currentScope;
    unsigned long long totalScopeCreated;
    HashLibrary *hashProvider;
    unsigned long long tableSize;

public:
    SymbolTable(unsigned long long tableSize,const string& hashType="SDBMHash")
    {
        hashProvider = new HashLibrary(hashType);
      
        this->tableSize = tableSize;
        this->totalScopeCreated = 0;
        currentScope = NULL;
    
        totalScopeCreated++;
        ScopeTable *newScopeTable = new ScopeTable(tableSize, currentScope,"1", hashProvider);
        currentScope = newScopeTable;
 
    }

    ~SymbolTable()
    {
        while (currentScope->getParentScope() != NULL)
        {
            ScopeTable *tempScope = currentScope;
            currentScope = currentScope->getParentScope();
            delete tempScope;
        }
        delete currentScope;
        delete hashProvider;
    }

    // Getters

    ScopeTable *getCurrentScope()
    {
        return currentScope;
    }

    unsigned long long getTotalScopeCreated()
    {
        return totalScopeCreated;
    }

    // Setters

    void setCurrentScope(ScopeTable *newScope)
    {
        currentScope = newScope;
    }

    void setTotalScopeCreated(unsigned long long newTotalScopeCreated)
    {
        totalScopeCreated = newTotalScopeCreated;
    }

    void enterScope()
    {
        totalScopeCreated++;
        currentScope->setTotalNestedScope(currentScope->getTotalNestedScope()+1);
        ScopeTable *newScopeTable = new ScopeTable(tableSize, currentScope,currentScope->getScopeUniqueID(), hashProvider);
        currentScope = newScopeTable;
    }

    bool insert(const string &symbolName, const string &symbolType)
    {
        return currentScope->insert(symbolName, symbolType);
    }

    bool remove(const string &symbolName)
    {
        return currentScope->Delete(symbolName);
    }

    SymbolInfo *lookUp(const string &symbolName)
    {
        ScopeTable *tempScope = currentScope;
        while (tempScope != NULL)
        {
            SymbolInfo *symbol = tempScope->lookUp(symbolName);
            if (symbol != NULL)
                return symbol;
            tempScope = tempScope->getParentScope();
        }

        return NULL;
    }

    SymbolInfo *lookUpCurrent(const string &symbolName)
    {
        return currentScope->lookUp(symbolName);
    }

    void printCurrent(ostream &os, unsigned long long numberOfTabs)
    {
        currentScope->printScope(os, numberOfTabs);
    }

    void printAllScopeTable(ostream &os)
    {
        ScopeTable *tempScope = currentScope;
        unsigned long long tabs = 1;
        while (tempScope != NULL)
        {
            tempScope->printScope(os, tabs);
            tempScope = tempScope->getParentScope();
            tabs++;
        }
        os<<"\n";
    }

    bool exitScope()
    {
        ScopeTable *tempScope = currentScope;
        if (currentScope->getParentScope() != NULL)
        {
            currentScope = currentScope->getParentScope();
            delete tempScope;
            return true;
        }
        return false;
    }

    double avarageCollisonRatio()
    {
        double avg;
        int count=0;
        ScopeTable *tempScope = currentScope;
        if (tempScope != NULL)
        {
           avg+=tempScope->collisionRatio();
            tempScope=tempScope->getParentScope();
            count++;
        }
        return avg/count;
    }
};

#endif
