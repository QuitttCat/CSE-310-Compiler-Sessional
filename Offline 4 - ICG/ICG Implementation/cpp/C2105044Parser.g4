parser grammar C2105044Parser;

options {
    tokenVocab = C2105044Lexer;
}

@parser::header {
    #include<bits/stdc++.h>
    #include <iostream>
    #include <fstream>
    #include <string>
    #include <cstdlib>
    #include "C2105044Lexer.h"

    extern std::ofstream temp;
    extern std::ofstream parserLogFile;
    extern std::ofstream errorFile;
    extern std::ofstream optasmfile;

    extern int syntaxErrorCount;
    extern std::ofstream asmfile;


    #include "2105044_utils.hpp"
    #include "2105044_SymbolTable.hpp"
    #include "2105044_SymbolInfo.hpp"
    #include "2105044_ScopeTable.hpp"
    #include "2105044_hashLibrary.hpp"
    extern SymbolTable *symbolTable;
    extern  std::vector<std::tuple<std::string, std::string, int>> ds;
    extern bool enter;
}

@parser::members {

int labelCount = 1;
int numberOfArguments = 0;
int nestedScopeCount = 0;  
int currentScopeOffset = 0;
int dataSegmentOffset = 0;

int paramCount = 0;
int insideparameterList = 0;

int expression_statement_nested_pop_count = 0;

int insideMain=0;

string asmheader = ".MODEL SMALL\n.STACK 1000H\n";
    

string printLibrary =
    "new_line proc\n"
    "    push ax\n"
    "    push dx\n"
    "    mov ah,2\n"
    "    mov dl,0Dh\n"
    "    int 21h\n"
    "    mov ah,2\n"
    "    mov dl,0Ah\n"
    "    int 21h\n"
    "    pop dx\n"
    "    pop ax\n"
    "    ret\n"
    "new_line endp\n"
    "\n"
    "print_output proc  ;print what is in ax\n"
    "    push ax\n"
    "    push bx\n"
    "    push cx\n"
    "    push dx\n"
    "    push si\n"
    "    lea si,number\n"
    "    mov bx,10\n"
    "    add si,4\n"
    "    cmp ax,0\n"
    "    jnge negate\n"
    "print:\n"
    "    xor dx,dx\n"
    "    div bx\n"
    "    mov [si],dl\n"
    "    add [si],'0'\n"
    "    dec si\n"
    "    cmp ax,0\n"
    "    jne print\n"
    "    inc si\n"
    "    lea dx,si\n"
    "    mov ah,9\n"
    "    int 21h\n"
    "    pop si\n"
    "    pop dx\n"
    "    pop cx\n"
    "    pop bx\n"
    "    pop ax\n"
    "    ret\n"
    "negate:\n"
    "    push ax\n"
    "    mov ah,2\n"
    "    mov dl,'-'\n"
    "    int 21h\n"
    "    pop ax\n"
    "    neg ax\n"
    "    jmp print\n"
    "print_output endp";



void writeIntoparserLogFile(const std::string message)
{
    if (!parserLogFile)
    {
        std::cout << "Error opening parserLogFile.txt" << std::endl;
        return;
    }

    parserLogFile << message << std::endl;
    parserLogFile.flush();
}

void writeIntoErrorFile(const std::string message)
{
    if (!errorFile)
    {
        std::cout << "Error opening errorFile.txt" << std::endl;
        return;
    }
    errorFile << message << std::endl;
    errorFile.flush();
}

void writeIntoAsmFile(const std::string message)
{
    if (!asmfile)
    {
        std::cout << "Error opening asmfile.asm" << std::endl;
        return;
    }
    asmfile << message << std::endl;
    asmfile.flush();
}

void writeIntoTempFile(std::string message)
{
    if (!temp)
    {
        std::cout << "Error opening temp.txt" << std::endl;
        return;
    }
    temp << message << std::endl;
    temp.flush();
}


    void peepholeOptimization() {
        std::ifstream asmFile("output/asmfile.asm");
        if (!asmFile.is_open()) {
            std::cout << "Unable to open asmfile.asm for reading" << std::endl;
            return;
        }

        std::vector<std::string> lines;
        std::string line;
        // Read all lines from asmfile.asm
        while (std::getline(asmFile, line)) {
            lines.push_back(line);
        }
        asmFile.close();

        std::vector<std::string> optimizedLines;
        size_t i = 0;

        
        while (i < lines.size()) {
            std::string current = lines[i];
            std::string trimmed = current;
            trimmed.erase(0, trimmed.find_first_not_of("\t "));
            trimmed.erase(trimmed.find_last_not_of("\t ") + 1);

            
            if (trimmed.empty() || trimmed[0] == ';') {
                optimizedLines.push_back(current);
                ++i;
                continue;
            }

    
            if (trimmed == "ADD AX, 0" || trimmed == "SUB AX, 0" || 
                trimmed == "MUL AX, 1" || trimmed == "DIV AX, 1") {
                ++i; // Skip the redundant operation
                continue;
            }

            
            bool skip = false;
            if (i + 1 < lines.size()) {
                std::string next = lines[i + 1];
                std::string nextTrimmed = next;
                nextTrimmed.erase(0, nextTrimmed.find_first_not_of("\t "));
                nextTrimmed.erase(nextTrimmed.find_last_not_of("\t ") + 1);

                
                if ((trimmed.find("PUSH ") == 0 && nextTrimmed.find("POP ") == 0) ||
                    (trimmed.find("POP ") == 0 && nextTrimmed.find("PUSH ") == 0)) {
                    std::string firstReg = trimmed.substr(trimmed.find(" ") + 1);
                    std::string secondReg = nextTrimmed.substr(nextTrimmed.find(" ") + 1);
                    if (firstReg == secondReg) {
                        // Skip both instructions
                        i += 2;
                        skip = true;
                    }
                }
            }
            if (skip) {
                continue;
            }

            
            if (i + 1 < lines.size()) {
                std::string next = lines[i + 1];
                std::string nextTrimmed = next;
                nextTrimmed.erase(0, nextTrimmed.find_first_not_of("\t "));
                nextTrimmed.erase(nextTrimmed.find_last_not_of("\t ") + 1);

                if (trimmed.find("MOV AX,") == 0 && nextTrimmed.find("MOV ") == 0) {
                    std::string src = trimmed.substr(7); // Get source (e.g., "a")
                    std::string dest = nextTrimmed.substr(4, nextTrimmed.find(",") - 4); // Get destination
                    std::string nextSrc = nextTrimmed.substr(nextTrimmed.find(",") + 1); // Get source of next MOV
                    if (src == dest && nextSrc == "AX") {
                        // Skip both instructions
                        i += 2;
                        continue;
                    }
                }
            }

            // If no optimization applies, keep the line
            optimizedLines.push_back(current);
            ++i;
        }

        
        std::ofstream optasmfile("output/optasmfile.asm", std::ios::trunc);
        if (!optasmfile.is_open()) {
            std::cout << "Unable to open optasmfile.asm for writing" << std::endl;
            return;
        }

        for (const auto& optimizedLine : optimizedLines) {
            optasmfile << optimizedLine << "\n";
        }
        optasmfile.flush();
        optasmfile.close();
    }


void appendDatasegmentAtTop()
{
    string asmCode = "";
    asmCode += ".MODEL SMALL\n";
    asmCode += ".STACK 1000H\n\n";
    asmCode += ".DATA\n";

    // Read all text from temp.txt
    std::ifstream tempFile("output/temp.txt");
    if (tempFile.is_open())
    {
        std::string line;
        while (std::getline(tempFile, line))
        {
            asmCode += line + "\n";
            std::cout << line << std::endl; 
        }
        tempFile.close();
    }
    else
    {
        std::cout << "Unable to open temp.txt" << std::endl;
    }
    asmCode += "\tnumber DB \"00000$\"\n\n";
    asmCode += "\n.CODE\n"; 

    // Read existing content of asmfile.asm and append it
    std::ifstream asmFileRead("output/asmfile.asm");
    if (asmFileRead.is_open())
    {
        std::string line;
        while (std::getline(asmFileRead, line))
        {
            asmCode += line + "\n";
        }
        asmFileRead.close();
    }
    else
    {
        std::cout << "Unable to open asmfile.asm for reading" << std::endl;
    }

    // Write the combined content back to asmfile.asm
    std::ofstream asmFileWrite("output/asmfile.asm", std::ios::trunc);
    if (asmFileWrite.is_open())
    {
        asmFileWrite << asmCode;
        asmFileWrite.flush();
        asmFileWrite.close();
    }
    else
    {
        std::cout << "Unable to open asmfile.asm for writing" << std::endl;
    }
}


}

start 
    : { 
        //appendDatasegmentAtTop();
    } p=program
    {
        writeIntoAsmFile(printLibrary);
        writeIntoAsmFile("END main\n");
        appendDatasegmentAtTop();
        peepholeOptimization();

    }
    ;

program returns [std::string lineNo]
    : p=program u=unit
    {
       
    }
    | u=unit
    {
       
    }
    ;

unit returns [std::string lineNo]
    : vd=var_declaration
    {
        
    }
    | func_declaration
    | func_definition
    ;

func_declaration returns [std::string lineNo]
    : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON
    | type_specifier ID LPAREN RPAREN SEMICOLON
    ;

func_definition returns [std::string lineNo]   
    : type_specifier ID{
        symbolTable->insert($ID->getText(), "function");
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        symbolInfo->returnType = $type_specifier.text;
        string asmCode="";
        asmCode+="\t"+$ID->getText()+" PROC\n";
        if($ID->getText()=="main")
        {
            asmCode+= "\tMOV AX, @DATA\n";
            asmCode+= "\tMOV DS, AX\n";
            insideMain = 1;
        } 
        asmCode+= "\tPUSH BP\n";
        asmCode+= "\tMOV BP, SP\n";
        writeIntoAsmFile(asmCode);
    } LPAREN{insideparameterList++;symbolTable->enterScope();} parameter_list RPAREN compound_statement
        {insideparameterList--;
         symbolTable->exitScope();
        asmCode += "\tADD SP, " + std::to_string(currentScopeOffset) + "\n";
        asmCode = "\tPOP BP\n";
        
        asmCode += "\tRET "+ to_string(2*paramCount) +"\n";
        if($ID->getText() == "main")
        {
            asmCode += "\tMOV AX, 4CH\n";
            asmCode += "\tINT 21H\n";
            insideMain = 0;
        }
        asmCode += "\t" + $ID->getText() + " ENDP\n";
        writeIntoAsmFile(asmCode);
        paramCount=0;
        currentScopeOffset=0;
        } |
type_specifier ID{
        symbolTable->insert($ID->getText(), "function");
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        symbolInfo->returnType = $type_specifier.text;
        string asmCode="";
        asmCode+="\t"+$ID->getText()+" PROC\n";
        if($ID->getText()=="main")
        {
            asmCode+= "\tMOV AX, @DATA\n";
            asmCode+= "\tMOV DS, AX\n";
            insideMain = 1;
        } 
        asmCode+= "\tPUSH BP\n";
        asmCode+= "\tMOV BP, SP\n";
        writeIntoAsmFile(asmCode);
    } LPAREN{insideparameterList++;symbolTable->enterScope();} RPAREN compound_statement
        {insideparameterList--;
         symbolTable->exitScope();
        asmCode += "\tADD SP, " + std::to_string(currentScopeOffset) + "\n";
        asmCode = "\tPOP BP\n";
        

        if($ID->getText() == "main")
        {
            asmCode += "\tMOV AX, 4CH\n";
            asmCode += "\tINT 21H\n";
            insideMain = 0;
        }
        asmCode += "\tRET "+ to_string(2*paramCount) +"\n";
        asmCode += "\t" + $ID->getText() + " ENDP\n";
        writeIntoAsmFile(asmCode);
        paramCount=0;
        currentScopeOffset=0;
        } 
    ;

parameter_list returns [std::string lineNo]
    : parameter_list COMMA type_specifier ID
    {
        symbolTable->insert($ID->getText(), "int");
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        symbolInfo->isParameter = true;
        paramCount++;
        symbolInfo->parameterIndex =paramCount;
    }
    | parameter_list COMMA type_specifier
    | type_specifier ID
    {
        symbolTable->insert($ID->getText(), "int");
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        symbolInfo->isParameter = true;
        paramCount++;
        symbolInfo->parameterIndex =paramCount;       
          
    }
    | type_specifier
    ;

compound_statement returns [std::string lineNo]
    : LCURL{ nestedScopeCount++;} statements RCURL { nestedScopeCount--; }
    | LCURL{ nestedScopeCount++; } RCURL { nestedScopeCount--; }
    ;

var_declaration returns [std::string lineNo]
    : t=type_specifier dl=declaration_list sm=SEMICOLON
    ;



type_specifier returns [std::string lineNo]
    : INT
    | FLOAT
    | VOID
    ;

declaration_list returns [std::string lineNo]
    : dc=declaration_list COMMA ID
    {  
        if(nestedScopeCount)
        {
            symbolTable->insert($ID->getText(), "int");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->stackOffset = currentScopeOffset+2;
            currentScopeOffset+=2;
            string asmCode = "\tSUB SP, 2";
            writeIntoAsmFile(asmCode);
            
        }
        else
        {   
            symbolTable->insert($ID->getText(), "int");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->isGlobal = true;
            symbolInfo->stackOffset = dataSegmentOffset; 
            dataSegmentOffset+=2;
            string tempCode = "\t" + $ID->getText() + " DW 1 DUP (0000H)";
            writeIntoTempFile(tempCode);
        }
    }
    | dc=declaration_list COMMA ID LTHIRD CONST_INT RTHIRD
    { 
        if(nestedScopeCount)
        {
            symbolTable->insert($ID->getText(), "array");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->stackOffset = currentScopeOffset;
            symbolInfo->arraySize = stoi($CONST_INT->getText());
            symbolInfo->isArray = true;
            currentScopeOffset+=2* stoi($CONST_INT->getText());
            
            symbolInfo->stackOffset = currentScopeOffset;
            string asmCode = "\tSUB SP, " + std::to_string(2 * stoi($CONST_INT->getText()));
            writeIntoAsmFile(asmCode);
            
        }
        else
        {
            symbolTable->insert($ID->getText(), "array");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->isGlobal = true;
            symbolInfo->isArray = true;
            symbolInfo->stackOffset = dataSegmentOffset;
            dataSegmentOffset+=2* stoi($CONST_INT->getText());
            symbolInfo->arraySize = stoi($CONST_INT->getText());
            string tempCode = "\t" + $ID->getText() + " DW " + std::to_string(stoi($CONST_INT->getText())) + " DUP (0000H)";
            writeIntoTempFile(tempCode);
        }
    }
    | ID
    { 
        if(nestedScopeCount)
        {
            symbolTable->insert($ID->getText(), "int");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            currentScopeOffset+=2;
            symbolInfo->stackOffset = currentScopeOffset;
            string asmCode = "\tSUB SP, 2";
            writeIntoAsmFile(asmCode);
        }
        else
        {
            symbolTable->insert($ID->getText(), "int");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->isGlobal = true;
            symbolInfo->stackOffset = dataSegmentOffset; 
            dataSegmentOffset+=2;
            string tempCode = "\t" + $ID->getText() + " DW 1 DUP (0000H)";
            writeIntoTempFile(tempCode);
        }

    }
    | ID LTHIRD CONST_INT RTHIRD
    { 
        if(nestedScopeCount)
        {
            symbolTable->insert($ID->getText(), "array");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->arraySize = stoi($CONST_INT->getText());
            symbolInfo->isArray = true;
            currentScopeOffset+=2* stoi($CONST_INT->getText());
            symbolInfo->stackOffset = currentScopeOffset;
            string asmCode = "\tSUB SP, " + std::to_string(2 * stoi($CONST_INT->getText())) ;
            writeIntoAsmFile(asmCode);
        }
        else
        {
            symbolTable->insert($ID->getText(), "array");
            SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
            symbolInfo->isGlobal = true;
            symbolInfo->isArray = true;
            symbolInfo->stackOffset = dataSegmentOffset;
            dataSegmentOffset+=2* stoi($CONST_INT->getText());
            symbolInfo->arraySize = stoi($CONST_INT->getText());
            string tempCode = "\t" + $ID->getText() + " DW " + std::to_string(stoi($CONST_INT->getText())) + " DUP (0000H)";
            writeIntoTempFile(tempCode);
            
        }
    }
    ;

statements returns [std::string lineNo]
    : statement
    | statements statement
    ;

statement returns [std::string lineNo]
    : var_declaration
    {
        string asmCode = "L";
        asmCode += std::to_string(labelCount++) + ":";
        writeIntoAsmFile(asmCode);
    }
    | expression_statement
    {
        string asmCode = "\tPOP AX\n";
        asmCode += "L";
        asmCode += std::to_string(labelCount++) + ":";
        writeIntoAsmFile(asmCode);
    }
    | compound_statement



    | FOR LPAREN expression_statement 
    { 
    int emptyLabel = labelCount++;
    int startLabel = labelCount++; 
    

    string asmCode = "\tPOP AX\n";
    asmCode += "L" + std::to_string(startLabel) + ":\n";

    writeIntoAsmFile(asmCode);
   // expression_statement_nested_pop_count++;
    }



    expression_statement{
  //  expression_statement_nested_pop_count--;
    asmCode = "\tPOP AX\n";
    asmCode += "\tCMP AX, 0\n";  
    int endLabel = labelCount++;
    asmCode += "\tJE L" + std::to_string(endLabel) + "\n";  
    int tempLabel = labelCount++;
    asmCode += "\tJMP L" + std::to_string(tempLabel) + "\n"; 
    writeIntoAsmFile(asmCode);
    int expLabel = labelCount++;
    asmCode = "L" + std::to_string(expLabel) + ":\n";
    writeIntoAsmFile(asmCode);
    

    }
    expression 
    {

        asmCode = "\tPOP AX\n";
        asmCode += "\tJMP L" + std::to_string(startLabel) + "\n";
        asmCode += "L" + std::to_string(tempLabel) + ":\n"; 
        writeIntoAsmFile(asmCode);
    }
    RPAREN statement
    {
        asmCode = "\tJMP L" + std::to_string(expLabel) + "\n";
        asmCode += "L" + std::to_string(endLabel) + ":\n";
        writeIntoAsmFile(asmCode);
    }


    | IF LPAREN expression {
        string asmCode = "\tPOP AX\n";
        asmCode += "\tCMP AX, 0\n";
        int temp=labelCount;
        asmCode += "\tJE L" + std::to_string(labelCount++) + "\n"; 
        writeIntoAsmFile(asmCode);
        
    }
    RPAREN statement
    {
        asmCode = "L";
        asmCode += std::to_string(temp) + ":";
        writeIntoAsmFile(asmCode);
    }






| IF LPAREN expression {
    string asmCode = "\tPOP AX\n"; 
    asmCode += "\tCMP AX, 0\n";  
    int elseLabel = labelCount++; 
    int endLabel = labelCount++; 
    asmCode += "\tJE L" + std::to_string(elseLabel) + "\n";
    writeIntoAsmFile(asmCode);
} RPAREN statement {
    asmCode = "\tJMP L" + std::to_string(endLabel) + "\n";
    asmCode += "L" + std::to_string(elseLabel) + ":\n"; 
    writeIntoAsmFile(asmCode);
} ELSE statement {
    asmCode = "L" + std::to_string(endLabel) + ":\n"; 
    writeIntoAsmFile(asmCode);
}







    | WHILE 
    {
        string asmCode = "";
        int emptyLabel = labelCount++;
        int startLabel = labelCount++;
        asmCode += "L" + std::to_string(startLabel) + ":\n";
        writeIntoAsmFile(asmCode);
        
    }
    LPAREN expression {
        asmCode = "\tPOP AX\n";
        asmCode += "\tCMP AX, 0\n";
        int endLabel = labelCount++;
        asmCode += "\tJE L" + std::to_string(endLabel) + "\n"; 
        writeIntoAsmFile(asmCode);

    } RPAREN statement
    {
        asmCode = "\tJMP L" + std::to_string(startLabel) + "\n";
        asmCode += "L" + std::to_string(endLabel) + ":\n"; 
        writeIntoAsmFile(asmCode);
    }
    | PRINTLN LPAREN ID RPAREN SEMICOLON
    {
        string asmCode = "";


        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        if(symbolInfo->isGlobal)
        {
        asmCode += "\tPUSH AX\n";
        asmCode += "\tMOV AX,[BX+ " + std::to_string(symbolInfo->stackOffset) + "]\n";
        asmCode += "\tCALL print_output\n";
        asmCode += "\tCALL new_line\n";
        asmCode += "\tPOP AX\n";
        asmCode += "L" + std::to_string(labelCount++) + ":";
        writeIntoAsmFile(asmCode); 
        }
        else if(symbolInfo->isParameter)
        {
        int tempIndex=2*paramCount+4 - 2*(symbolInfo->parameterIndex);
        asmCode += "\tPUSH AX\n";
        asmCode += "\tMOV AX, [BP+" + std::to_string(tempIndex) + "]\n";
        asmCode += "\tCALL print_output\n";
        asmCode += "\tCALL new_line\n";
        asmCode += "\tPOP AX\n";
        asmCode += "L" + std::to_string(labelCount++) + ":";
        writeIntoAsmFile(asmCode);
        }
        else
        {
        asmCode += "\tPUSH AX\n";
        asmCode += "\tMOV AX, [BP-" + std::to_string(symbolInfo->stackOffset) + "]\n";
        asmCode += "\tCALL print_output\n";
        asmCode += "\tCALL new_line\n";
        asmCode += "\tPOP AX\n";
        asmCode += "L" + std::to_string(labelCount++) + ":";
        writeIntoAsmFile(asmCode);
    }
    }
    | RETURN expression{
        string asmCode = "";
        asmCode += "\tPOP AX\n"; 
    } SEMICOLON
    {

        asmCode += "\tMOV DX,AX\n"; //return value in dx
        asmCode += "\tADD SP, " + std::to_string(currentScopeOffset) + "\n"; 
        asmCode += "\tPOP BP\n"; //pop bp
       
        if(insideMain)
        {
            asmCode += "\tMOV AX, 4CH\n";
            asmCode += "\tINT 21H\n";
        }
        asmCode += "\tRET " + std::to_string(2 * paramCount) + "\n"; 
        writeIntoAsmFile(asmCode);
    }
    ;

expression_statement returns [std::string lineNo]
    : SEMICOLON
    {
        //if(expression_statement_nested_pop_count)
        //{
        //string asmCode = "";
       // asmCode += "\tPUSH 1\n";
      // writeIntoAsmFile(asmCode);
       // }


        string asmCode = "";
        asmCode += "\tPUSH 1\n";
        writeIntoAsmFile(asmCode);
    }
    | expression SEMICOLON
    {
        string asmCode = "";
        asmCode += "\tPOP AX\n";
        //if(expression_statement_nested_pop_count)
        asmCode += "\tPUSH AX\n"; //will check peephole optimization later
        writeIntoAsmFile(asmCode);
    }
    ;

variable returns [std::string lineNo]
    : ID 
    {
        string asmCode = "";
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        if(symbolInfo->isGlobal)
        {
            asmCode += "\tXOR BX,BX\n";
            asmCode += "\tMOV AX,[BX+ " + std::to_string(symbolInfo->stackOffset) + "]\n";
            asmCode += "\tPUSH AX\n";
            asmCode += "\tMOV AX, " + std::to_string(symbolInfo->stackOffset) + "\n";
            asmCode += "\tPUSH AX\n"; 
            //push global flag,if global then 0,else if parameter then 2, else if local 1
            asmCode += "\tPUSH 0\n"; // global flag
        }
        else if(symbolInfo->isParameter)
        {
            //if stackOffset 1,2,3 4 then while calling function saving bp pushing it,we can get the address by [bp+8] [bp+6] [bp+4] [bp+2] (4 variable in reverse order)
            int tempIndex=2*paramCount+4 - 2*(symbolInfo->parameterIndex);
            asmCode += "\tMOV AX, [BP+" + std::to_string(tempIndex) + "]\n";
            asmCode += "\tPUSH AX\n";
            asmCode += "\tMOV AX," + std::to_string(tempIndex) + "\n";
            asmCode += "\tPUSH AX\n";
            asmCode += "\tPUSH 2\n"; // parameter flag
        }
        else
        {
        asmCode += "\tMOV AX, [BP-" + std::to_string(symbolInfo->stackOffset) + "]\n";
        asmCode += "\tPUSH AX\n";
        asmCode += "\tMOV AX," + std::to_string(symbolInfo->stackOffset) + "\n";
        asmCode += "\tPUSH AX\n";
        asmCode += "\tPUSH 1\n"; // global flag
        
        }

        writeIntoAsmFile(asmCode);

    }
    | ID LTHIRD expression RTHIRD
    {
        string asmCode = "";
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        if(symbolInfo->isGlobal)
        {
            asmCode += "\tPOP BX\n"; 
            asmCode += "\tMOV AX, 2\n";
            asmCode += "\tCWD\n"; 
            asmCode += "\tMUL BX\n"; 
            asmCode += "\tMOV BX, AX\n";    
            asmCode += "\tADD BX, " + std::to_string(symbolInfo->stackOffset) + "\n";
            asmCode += "\tMOV AX,[BX]\n";
            asmCode += "\tPUSH AX\n"; // value
            asmCode += "\tMOV AX,BX\n";
            asmCode += "\tPUSH AX\n"; // offset
            asmCode += "\tPUSH 0\n"; // global flag
        }
        else{
        asmCode +="\tPOP BX\n";
        asmCode +="\tMOV AX,2\n";
        asmCode +="\tCWD\n";
        asmCode +="\tMUL BX\n";
        asmCode +="\tMOV BX,AX\n";


        asmCode += "\tMOV AX,"+to_string(symbolInfo->stackOffset)+"\n";
        asmCode +="\tSUB AX,BX\n";
        asmCode +="\tMOV BX, AX\n";
        asmCode +="\tMOV SI, BX\n";
        asmCode +="\tNEG SI\n";
        asmCode +="\tMOV AX, [BP+SI]\n";
        asmCode += "\tPUSH AX\n"; // value
        asmCode += "\tPUSH BX\n"; // offset
        asmCode += "\tPUSH 1\n"; // global flag 
        }

        writeIntoAsmFile(asmCode);
    }
    ;

expression returns [std::string lineNo]
    : logic_expression
    | variable ASSIGNOP logic_expression
    {
        string asmCode = "";
        asmCode += "\tPOP CX\n"; // e.val
        //pop flag,value,offset,var
        asmCode += "\tPOP AX\n"; // flag
        asmCode += "\tCMP AX, 0\n";
        int isGlobal = labelCount++;
        int endLabel = labelCount++;
        int isParam = labelCount++;

        asmCode += "\tJE L" + std::to_string(isGlobal) + "\n"; 

        asmCode += "\tCMP AX, 2\n";
        asmCode += "\tJE L" + std::to_string(isParam) + "\n";







        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tNEG SI\n";
        asmCode += "\tMOV [BP+SI], CX\n"; 
        asmCode += "\tPOP BX\n";
        asmCode += "\tPUSH CX\n";
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";


        asmCode += "L" + std::to_string(isParam) + ":\n"; 
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tMOV [BP+SI], CX\n"; 
        asmCode += "\tPOP BX\n";
        asmCode += "\tPUSH CX\n";
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";


        asmCode += "L" + std::to_string(isGlobal) + ":\n";
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV [BX], CX\n"; 
        asmCode += "\tPOP BX\n"; // pop value
        asmCode += "\tPUSH CX\n"; 
        asmCode += "L" + std::to_string(endLabel) + ":\n";

        writeIntoAsmFile(asmCode);
    }
    ;

logic_expression returns [std::string lineNo]
    : rel_expression
    | rel_expression LOGICOP rel_expression
    {
        string asmCode = "";
        asmCode += "\tPOP BX\n";
        asmCode += "\tPOP AX\n";
        
        if ($LOGICOP->getText() == "&&") {
            //jumping code -----------------------------------------------------------
            // true --- assign 1
            //false --- assign 0
           
            int trueLabel = labelCount++;
            int falseLabel = labelCount++;
            int endLabel = labelCount++;

            asmCode += "\tCMP AX, 0\n";
            asmCode += "\tJE L" + std::to_string(falseLabel) + "\n"; 
            asmCode += "\tCMP BX, 0\n";
            asmCode += "\tJE L" + std::to_string(falseLabel) + "\n"; 
            asmCode += "\tMOV AX, 1\n"; 
            asmCode += "\tJMP L" + std::to_string(endLabel) + "\n"; 
            asmCode += "L" + std::to_string(falseLabel) + ":\n";
            asmCode += "\tMOV AX, 0\n"; 
            asmCode += "L" + std::to_string(endLabel) + ":\n";

        } 
        else if ($LOGICOP->getText() == "||") {
            //jumping code -----------------------------------------------------------
            // true --- assign 1
            //false --- assign 0
            
            int trueLabel = labelCount++;
            int falseLabel = labelCount++;
            int endLabel = labelCount++;

            asmCode += "\tCMP AX, 1\n";
            asmCode += "\tJE L" + std::to_string(trueLabel) + "\n"; 
            asmCode += "\tCMP BX, 1\n";
            asmCode += "\tJE L" + std::to_string(trueLabel) + "\n";
            asmCode += "\tMOV AX, 0\n";
            asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";
            asmCode += "L" + std::to_string(trueLabel) + ":\n";
            asmCode += "\tMOV AX, 1\n";
            asmCode += "L" + std::to_string(endLabel) + ":\n";

        }
        
        asmCode += "\tPUSH AX\n";
        
        writeIntoAsmFile(asmCode);
    }
    ;

rel_expression returns [std::string lineNo]
    : simple_expression
    {
    
    }
    | simple_expression RELOP simple_expression
    {
        string asmCode = "";
        asmCode += "\tPOP BX\n";
        asmCode += "\tPOP AX\n";
        asmCode += "\tCMP AX, BX\n";


        int trueLabel = labelCount++;
        int endLabel  = labelCount++;

        if ($RELOP->getText() == "==") {
            asmCode += "\tJE L" + std::to_string(trueLabel) + "\n";
        } else if ($RELOP->getText() == "!=") {
            asmCode += "\tJNE L" + std::to_string(trueLabel) + "\n";
        } else if ($RELOP->getText() == "<") {
            asmCode += "\tJL L" + std::to_string(trueLabel) + "\n";
        } else if ($RELOP->getText() == "<=") {
            asmCode += "\tJLE L" + std::to_string(trueLabel) + "\n";
        } else if ($RELOP->getText() == ">") {
            asmCode += "\tJG L" + std::to_string(trueLabel) + "\n";
        } else if ($RELOP->getText() == ">=") {
            asmCode += "\tJGE L" + std::to_string(trueLabel) + "\n";
        }

        asmCode += "\tMOV AX, 0\n";
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";
        asmCode += "L" + std::to_string(trueLabel) + ":\n";
        asmCode += "\tMOV AX, 1\n";
        asmCode += "L" + std::to_string(endLabel) + ":\n";
        asmCode += "\tPUSH AX\n";

        writeIntoAsmFile(asmCode);

    }
    ;

simple_expression returns [std::string lineNo]
    : term
    {

    }
    | simple_expression ADDOP term
    {
        string asmCode = "";
        asmCode += "\tPOP BX\n"; 
        asmCode += "\tPOP AX\n"; 
        if ($ADDOP->getText() == "+") {
            asmCode += "\tADD AX, BX\n"; 
        } else if ($ADDOP->getText() == "-") {
            asmCode += "\tSUB AX, BX\n"; 
        }
        asmCode += "\tPUSH AX\n"; 
        writeIntoAsmFile(asmCode);
    }
    ;

term returns [std::string lineNo]
    : unary_expression 
    {
    
    }
    | term MULOP unary_expression
    {
        string asmCode = "";
        asmCode += "\tPOP BX\n"; 
        asmCode += "\tPOP AX\n"; 
        asmCode += "\tCWD\n";
        if ($MULOP->getText() == "*") {
            asmCode += "\tMUL BX\n"; 
        } else if ($MULOP->getText() == "/") {
            asmCode += "\tDIV BX\n"; 
        } else if ($MULOP->getText() == "%") {
            asmCode += "\tDIV BX\n"; 
            asmCode += "\tMOV AX, DX\n"; 
        }
        asmCode += "\tPUSH AX\n"; 
        writeIntoAsmFile(asmCode);
    }
    ;

unary_expression returns [std::string lineNo]
    : ADDOP unary_expression
    {
        string asmCode = "";
        if ($ADDOP->getText() == "-") {
            asmCode += "\tPOP AX\n";
            asmCode += "\tNEG AX\n"; 
            asmCode += "\tPUSH AX\n"; 
        }
        writeIntoAsmFile(asmCode);
    }
    | NOT unary_expression
    {
        
        string asmCode = "";
        asmCode += "\tPOP AX\n";
        asmCode += "\tCMP AX, 0\n";
        int trueLabel = labelCount++;
        int endLabel = labelCount++;
        asmCode += "\tJE L" + std::to_string(trueLabel) + "\n";
        asmCode += "\tMOV AX, 0\n"; 
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";
        asmCode += "L" + std::to_string(trueLabel) + ":\n";
        asmCode += "\tMOV AX, 1\n"; 
        asmCode += "L" + std::to_string(endLabel) + ":\n";
        asmCode += "\tPUSH AX\n"; // push result
        writeIntoAsmFile(asmCode);
        
    }
    | factor
    {

    }
    ;

factor returns [std::string lineNo]
    : v=variable
    { 
        string asmCode = "";
        asmCode += "\tPOP BX\n";
        asmCode += "\tPOP BX\n";// offset and fele dilam
        writeIntoAsmFile(asmCode);
    }
    | ID LPAREN{numberOfArguments=0;} argument_list RPAREN
    {
        SymbolInfo *symbolInfo = symbolTable->lookUp($ID->getText());
        if(symbolInfo->returnType == "void")
        {
            string asmCode = "";
            asmCode += "\tCALL " + $ID->getText() + "\n";
            asmCode += "\tPUSH DX\n";
            writeIntoAsmFile(asmCode);
        }
        else if(symbolInfo->returnType == "int")
        {
            string asmCode = "";
            asmCode += "\tCALL " + $ID->getText() + "\n";
            asmCode += "\tPUSH DX\n"; 
            writeIntoAsmFile(asmCode);
        }
        else 
        {
            string asmCode = "";
            asmCode += "\tCALL " + $ID->getText() + "\n";
            asmCode += "\tPUSH AX\n"; // push return value
            writeIntoAsmFile(asmCode);
        }
        
        numberOfArguments = 0;
    }
    | LPAREN expression RPAREN 
    {
        string asmCode = "";
        asmCode += "\tPOP AX\n"; 
        asmCode += "\tPUSH AX\n"; 
        writeIntoAsmFile(asmCode);
    }
    | CONST_INT
    {
        string asmCode = "";
        asmCode += "\tMOV AX, " + $CONST_INT->getText() + "\n";
        asmCode += "\tPUSH AX\n";
        writeIntoAsmFile(asmCode);
    }
    | CONST_FLOAT
    {

    }
    | v=variable INCOP
    {
        string asmCode = "";
        //pop check for global or local variable or parameter

        asmCode += "\tPOP AX\n"; // flag
        asmCode += "\tCMP AX, 0\n";
        int isGlobal = labelCount++;
        int endLabel = labelCount++;
        int isParam = labelCount++;
        asmCode += "\tJE L" + std::to_string(isGlobal) + "\n";

        asmCode +="\tCMP AX,2\n";
        asmCode += "\tJE L" + std::to_string(isParam) + "\n";
        asmCode += "\tPOP BX\n";
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tNEG SI\n";
        asmCode += "\tMOV AX, [BP+SI]\n";
        
        asmCode += "\tINC AX\n";
        asmCode += "\tMOV [BP+SI], AX\n"; // storing incremented value later
//-------------------------------------------------------------------------------
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";
        asmCode += "L" + std::to_string(isGlobal) + ":\n";
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV AX,[BX]\n"; 
        asmCode += "\tINC AX\n";
        asmCode += "\tMOV [BX], AX\n"; // storing incremented value later
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";


        asmCode += "L" + std::to_string(isParam) + ":\n";
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tMOV AX,[BP+SI]\n";
        asmCode += "\tINC AX\n";
        asmCode += "\tMOV [BP+SI], AX\n"; // storing incremented value later
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";

        asmCode += "L" + std::to_string(endLabel) + ":\n";

        writeIntoAsmFile(asmCode);
    }
    | v=variable DECOP
    { 
        string asmCode = "";
        //pop check for global or local variable or parameter

        asmCode += "\tPOP AX\n"; // flag
        asmCode += "\tCMP AX, 0\n";
        int isGlobal = labelCount++;
        int endLabel = labelCount++;
        int isParam = labelCount++;
        asmCode += "\tJE L" + std::to_string(isGlobal) + "\n";

        asmCode +="\tCMP AX,2\n";
        asmCode += "\tJE L" + std::to_string(isParam) + "\n";
        asmCode += "\tPOP BX\n";
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tNEG SI\n";
        asmCode += "\tMOV AX, [BP+SI]\n";
        
        asmCode += "\tDEC AX\n";
        asmCode += "\tMOV [BP+SI], AX\n"; // storing decremented value later
//-------------------------------------------------------------------------------
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";
        asmCode += "L" + std::to_string(isGlobal) + ":\n";
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV AX,[BX]\n"; 
        asmCode += "\tDEC AX\n";
        asmCode += "\tMOV [BX], AX\n"; // storing decremented value later
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";


        asmCode += "L" + std::to_string(isParam) + ":\n";
        asmCode += "\tPOP BX\n"; // offset
        asmCode += "\tMOV SI, BX\n";
        asmCode += "\tMOV AX,[BP+SI]\n";
        asmCode += "\tDEC AX\n";
        asmCode += "\tMOV [BP+SI], AX\n"; // storing decremented value later
        asmCode += "\tJMP L" + std::to_string(endLabel) + "\n";

        asmCode += "L" + std::to_string(endLabel) + ":\n";

        writeIntoAsmFile(asmCode);
    }
    ;

argument_list returns [std::string lineNo]
    : arguments
    | /* empty */
    ;

arguments returns [std::string lineNo]
    : arguments COMMA logic_expression
    {
       
    }
    | logic_expression
    {
        
    }
    ;