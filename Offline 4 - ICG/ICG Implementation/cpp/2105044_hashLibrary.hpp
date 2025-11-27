#ifndef HASHLIBRARY_H
#define HASHLIBRARY_H
#include <bits/stdc++.h>
using namespace std;
class HashLibrary
{
public:
private:
    string hashType;
    // Constants for hash functions
    unsigned long long POLYNOMIAL_BASE;    // Base for polynomial hashing
    unsigned long long POLYNOMIAL_MODULUS; // Modulus for polynomial hashing
    unsigned long long DJB2_INITIAL_HASH;  // Initial hash value for DJB2
public:
    HashLibrary(string hashType="SDBMHash")
        : POLYNOMIAL_BASE(31), POLYNOMIAL_MODULUS(1e9 + 9),
          DJB2_INITIAL_HASH(5381), hashType(hashType) {}

    HashLibrary(string hashType, unsigned long long polynomialBase, unsigned long long polynomialModulus,
                unsigned long long djb2InitialHash)
        : POLYNOMIAL_BASE(polynomialBase), POLYNOMIAL_MODULUS(polynomialModulus),
          DJB2_INITIAL_HASH(djb2InitialHash), hashType(hashType) {}

    // SDBM Hash Implementation
    // https://www.cse.yorku.ca/~oz/hash.html
    unsigned long long SDBMHash(const string &str, unsigned long long totalRows)
    {
        unsigned long long hash = 0;
        unsigned long long i = 0;
        unsigned long long len = str.length();

        for (i = 0; i < len; i++)
        {
            hash = (str[i]) % totalRows + (hash << 6) % totalRows + (hash << 16) % totalRows - hash;
            hash = (hash + totalRows) % totalRows;
        }

        return hash % totalRows;
    }
    unsigned int sdbmHash(const char *p) {
        unsigned int hash = 0;
        auto *str = (unsigned char *) p;
        int c{};
        while ((c = *str++)) {
        hash = c + (hash << 6) + (hash << 16) - hash;
        }
        return hash;
        }

    // Polynomial Hash Implementation
    // https://www.cse.yorku.ca/~oz/hash.html
    unsigned long long PolynomialHash(const string &str, unsigned long long totalRows)
    {
        unsigned long long hash = 0;
        unsigned long long p_power = 1;

        for (size_t i = 0; i < str.size(); ++i)
        {
            hash = (hash + (str[i] * p_power) % POLYNOMIAL_MODULUS) % POLYNOMIAL_MODULUS;
            p_power = (p_power * POLYNOMIAL_BASE) % POLYNOMIAL_MODULUS;
        }
        return hash % totalRows;
    }

    // DJB2 Hash Implementation
    // https://www.cse.yorku.ca/~oz/hash.html
    unsigned long long DJB2Hash(const string &str, unsigned long long totalRows)
    {
        unsigned long long hash = DJB2_INITIAL_HASH;
        for (size_t i = 0; i < str.length(); ++i)
        {
            hash = (((hash << 5) + hash) % totalRows + str[i]) % totalRows;
        }
        return hash % totalRows;
    }

    // self designed
    unsigned long long CustomHash(const string &str, unsigned long long totalRows)
    {
        unsigned long long hash = 0;
        for (size_t i = 0; i < str.size(); ++i)
        {
            hash ^= str[i];
            hash *= POLYNOMIAL_BASE;
            hash %= POLYNOMIAL_MODULUS;
        }

        return hash % totalRows;
    }

    unsigned long long getHash(const string &symbolName, unsigned long long totalRows)
    {
        if (hashType == "SDBMHash")
        {
            return sdbmHash(symbolName.c_str());
        }
        else if (hashType == "PolynomialHash")
        {
            return PolynomialHash(symbolName, totalRows);
        }
        else if (hashType == "DJB2Hash")
        {
            return DJB2Hash(symbolName, totalRows);
        }
        else if (hashType == "CustomHash")
        {
            return CustomHash(symbolName, totalRows);
        }
        else
        {
            return 0; // 0- invalid hash type
        }
    }

    void logAllHashFunctionsInfo(ofstream &outFile)
    {
        outFile << "SDBMHash Function" << endl;
        outFile << "Source: https://www.cse.yorku.ca/~oz/hash.html" << endl;
        outFile << endl;

        outFile << "PolynomialHash Function" << endl;
        outFile << "Source: https://www.cse.yorku.ca/~oz/hash.html" << endl;
        outFile << endl;

        outFile << "DJB2Hash Function" << endl;
        outFile << "Source: https://www.cse.yorku.ca/~oz/hash.html" << endl;
        outFile << endl;

        outFile << "CustomHash Function" << endl;
        outFile << "Source: Custom implementation" << endl;
        outFile << endl;
    }
};

#endif
