%option noyywrap

%x STATE_CHAR
%x STATE_STRING
%x STATE_SLASH_COMMENT
%x STATE_STAR_COMMENT


%{

//library
#include<bits/stdc++.h>
#include "2105044_SymbolTable.hpp"
extern FILE *yyin;


//symboltable
int table_size=7;
SymbolTable* symbolTable=new SymbolTable(table_size);



int line_count=1;
int error_count=0;


//temporaries
int token_start=1;

//for char processing 
string current_char="";
string current_processed_char="";


//for string state
string current_string="";
string current_processed_string="";

//for single line state
string current_slash="";

//for multiline state
string current_star="";

ofstream tokenWrite("2105044_token.txt");
ofstream logWrite("2105044_log.txt");

string capitalize(string symbol)
{
    string temp=symbol;
    for(auto &x:temp) x=toupper(x);
    return temp;
}

char getEscapedAsciiChar(string seq) {
    if (seq == "\\n") return '\n';
    else if (seq == "\\t") return '\t';
    else if (seq == "\\\\") return '\\';
    else if (seq == "\\\"") return '\"';
    else if (seq == "\\a") return '\a';
    else if (seq == "\\f") return '\f';
    else if (seq == "\\r") return '\r';
    else if (seq == "\\b") return '\b';
    else if (seq == "\\v") return '\v';
    else if (seq == "\\0") return '\0';
    else return '$'; 
}


string ascii_process(string seq) {
    if(seq[0]=='\\' and seq.size()==2)
    {
    if (seq[1] == 'n') return "\n";
    else if (seq[1] == 't') return "\t";
    else if (seq[1] == '\\') return "\\";
    else if (seq[1] == '\'') return "'";
    else if (seq[1] == 'a') return "\a";
    else if (seq[1] == 'f') return "\f";
    else if (seq[1] == 'r') return "\r";
    else if (seq[1] == 'b') return "\b";
    else if (seq[1] == 'v') return "\v";
    else if (seq[1] == '0') return "\0";

    }

    return "$";
}



class TokenInfo
{
public:
	string type;
    string symbol;
	TokenInfo(string type, string symbol)
	{
		this->type=type;
        this->symbol=symbol;
	}
	string token_Lexeme_pair()
	{
		if(type=="KEYWORD") return "<"+capitalize(symbol)+">";
        return "<"+type+", "+symbol+">";
	}
};

ostream& operator<<(ostream& os, TokenInfo token) {
    os << token.token_Lexeme_pair();
    return os;
}

void tokenWriter(TokenInfo token)
{
    tokenWrite<<token<<" ";
}

void logWriter(TokenInfo token)
{
    int line=line_count;
    if(token.type=="CONST_CHAR" or token.type=="STRING" or token.type=="COMMENT") line=token_start;
    if(token.type!="KEYWORD")logWrite<<"Line no "<<line_count<<": Token <"<<token.type<<"> Lexeme "<<token.symbol<<" found\n\n";
    else logWrite<<"Line no "<<line_count<<": Token <"<<capitalize(token.symbol)<<"> Lexeme "<<token.symbol<<" found\n\n";
}   
void reportError(TokenInfo token,int newline=3)
{
    error_count++;
    logWrite<<"Error at line no "<<token_start<<": "<<token.type<<" "<<token.symbol;
    for(int i=1;i<=newline;i++) logWrite<<"\n";
}


void insert_string_into_tokenStream()
{
   
    tokenWriter(TokenInfo("STRING", current_processed_string));
    //logWriter(TokenInfo("STRING", current_string));
     logWrite<<"Line no "<<line_count<<": Token <STRING> Lexeme "<<current_string<<" found"<<" --> <STRING, "<<current_processed_string<<">\n\n";
}


void insert_char_into_tokenStream()
{
    int length = current_processed_char.size();
    if (length == 0)
    {
        reportError(TokenInfo("Empty character constant error", current_char));
    }
    else if (length == 1)
    {
        if (current_processed_char[0] == '\\')
        {
             reportError(TokenInfo("Unterminated character", current_char));
             return;
        }

        

            tokenWriter(TokenInfo("CONST_CHAR", current_processed_char));
            logWrite << "Line no " << line_count << ": Token <CONST_CHAR> Lexeme " << current_char << " found" << " --> <CONST_CHAR, " <<current_processed_char << ">\n\n";

            if (symbolTable->insert(current_char, "CONST_CHAR"))
            {
                symbolTable->printAllScopeTable(logWrite);
            }
            else
            {
                SymbolInfo *info = symbolTable->lookUpCurrent(current_char);
                logWrite << *info << " already exists in ScopeTable# " << info->getScopeID() << " at position " << info->getTableIndex() << ", " << info->getChainingOffset() - 1 << "\n\n";
            }
        }

                else if (length == 2)
    {



        if (current_processed_char[0] == '\\' and getEscapedAsciiChar(current_processed_char) == '$')
        {
            reportError(TokenInfo("Unrecognized character", current_char), 2);
        }
        else if (current_processed_char[0] == '\\' and getEscapedAsciiChar(current_processed_char) != '$')
        {


            char processed = getEscapedAsciiChar(current_processed_char);
tokenWriter(TokenInfo("CONST_CHAR", string(1, processed)));
logWrite << "Line no " << line_count << ": Token <CONST_CHAR> Lexeme " << current_char
         << " found --> <CONST_CHAR, " << processed << ">\n\n";

           // tokenWriter(TokenInfo("CONST_CHAR", ascii_process(current_processed_char)));
           // logWrite << "Line no " << line_count << ": Token <CONST_CHAR> Lexeme " << current_char << " found" << " --> <CONST_CHAR, " << ascii_process(current_processed_char) << ">\n\n";

            if (symbolTable->insert(current_char, "CONST_CHAR"))
            {
                symbolTable->printAllScopeTable(logWrite);
            }
            else
            {
                SymbolInfo *info = symbolTable->lookUpCurrent(current_char);
                logWrite << *info << " already exists in ScopeTable# " << info->getScopeID() << " at position " << info->getTableIndex() << ", " << info->getChainingOffset() - 1 << "\n\n";
            }
        }
        else
        {
            reportError(TokenInfo("Multi character constant error", current_char));
        }
    }

    else if (length > 2)
    {
        reportError(TokenInfo("Multi character constant error", current_char));
    }
    }



void insert_into_tokenStream(TokenInfo token)
{
    tokenWriter(token);
    logWriter(token);
    if(token.type=="LCURL")
    {
        symbolTable->enterScope();
    }
    else if(token.type=="RCURL")
    {
        symbolTable->exitScope();
    }
    else if(token.type=="ID" or token.type=="CONST_INT" or token.type=="CONST_FLOAT")
    {
        
        if(symbolTable->insert(token.symbol,token.type))
        {
            symbolTable->printAllScopeTable(logWrite);
        }
        else
        {
            SymbolInfo* info=symbolTable->lookUpCurrent(token.symbol);
            logWrite<<*info<<" already exists in ScopeTable# "<<info->getScopeID()   <<" at position "<<info->getTableIndex()<<", "<<info->getChainingOffset()-1<<"\n\n";
        }
    }
}

%}


KEYWORD             "if"|"for"|"do"|"int"|"float"|"void"|"switch"|"default"|"else"|"while"|"break"|"char"|"double"|"return"|"case"|"continue"|"goto"|"long"|"short"|"static"|"unsigned"
ADDOP	            "+"|"-"
MULOP	            "*"|"/"|"%"
INCOP			    "++"|"--"
RELOP			    "<"|"<="|">"|">="|"=="|"!=" 
ASSIGNOP		    "="
LOGICOP			    "&&"|"||"
NOT				    "!"
LPAREN 			    "("
RPAREN			    ")"
LCURL			    "{"
RCURL			    "}"
LTHIRD		        "["
RTHIRD		        "]"
COMMA 			    ","
SEMICOLON		    ";"


UNDERSCORE          "_"

BACKSLASH           "\\"



LETTER              [a-zA-Z]


DIGIT               [0-9]
DIGITS              {DIGIT}+


ALPHANUMERIC        {LETTER}|{DIGIT}
CONST_INT           {DIGITS}


DECIMAL_POINT	    \.
DECIMAL_FRACTION    {DECIMAL_POINT}{DIGITS}
FLOAT_BASE	        {DIGIT}*{DECIMAL_FRACTION}
EXPONENT			[eE][+-]?{DIGITS}
CONST_FLOAT         ({DIGITS}|{FLOAT_BASE}){EXPONENT}?

IDENTIFIER		    ({UNDERSCORE}|{LETTER})({UNDERSCORE}|{ALPHANUMERIC})*


IIL_FORMED_EXPONENT         [eE][+-]?{DIGIT}*{DECIMAL_FRACTION}+
TOO_MANY_DECIMAL_POINTS	    {DIGIT}*({DECIMAL_POINT}{DIGIT}*){2,}{EXPONENT}?
ILL_FORMED_NUMBER           ({DIGITS}|{FLOAT_BASE}){IIL_FORMED_EXPONENT}

INVALID_SUFFIX_PREFIX       ({CONST_FLOAT}|{CONST_INT}){IDENTIFIER}

SINGLE_QUOTE			    "\'"
DOUBLE_QUOTE                "\""
SINGLE_ESCAPE_CHAR   	    "\\n"|"\\t"|"\\\\"|"\\\'"|"\\a"|"\\f"|"\\r"|"\\b"|"\\v"|"\\0"
ANYTHING_EXCEPT_BACKSLASH   [^\\]
WHITESPACE 		            [ \t\r\v\f]
NEWLINE                      \r?\n



%%

{WHITESPACE}          {}
{NEWLINE}             {line_count++;token_start++;}
{KEYWORD}             { insert_into_tokenStream(TokenInfo("KEYWORD", yytext));}

{ADDOP}               { insert_into_tokenStream(TokenInfo("ADDOP", yytext)); }
{MULOP}               { insert_into_tokenStream(TokenInfo("MULOP", yytext)); }
{INCOP}               { insert_into_tokenStream(TokenInfo("INCOP", yytext)); }
{RELOP}               { insert_into_tokenStream(TokenInfo("RELOP", yytext)); }
{ASSIGNOP}            { insert_into_tokenStream(TokenInfo("ASSIGNOP", yytext)); }
{LOGICOP}             { insert_into_tokenStream(TokenInfo("LOGICOP", yytext)); }
{NOT}                 { insert_into_tokenStream(TokenInfo("NOT", yytext)); }
{LPAREN}              { insert_into_tokenStream(TokenInfo("LPAREN", yytext)); }
{RPAREN}              { insert_into_tokenStream(TokenInfo("RPAREN", yytext)); }
{LCURL}               { insert_into_tokenStream(TokenInfo("LCURL", yytext)); }
{RCURL}               { insert_into_tokenStream(TokenInfo("RCURL", yytext)); }
{LTHIRD}              { insert_into_tokenStream(TokenInfo("LTHIRD", yytext)); }
{RTHIRD}              { insert_into_tokenStream(TokenInfo("RTHIRD", yytext)); }
{COMMA}               { insert_into_tokenStream(TokenInfo("COMMA", yytext)); }
{SEMICOLON}           { insert_into_tokenStream(TokenInfo("SEMICOLON", yytext)); }

{CONST_INT}           { insert_into_tokenStream(TokenInfo("CONST_INT", yytext)); }
{CONST_FLOAT}         { insert_into_tokenStream(TokenInfo("CONST_FLOAT", yytext)); }
{TOO_MANY_DECIMAL_POINTS} {reportError(TokenInfo("Too many decimal points", yytext));}
{ILL_FORMED_NUMBER} {reportError(TokenInfo("Ill formed number", yytext));}

{IDENTIFIER}          { 

    insert_into_tokenStream(TokenInfo("ID", yytext));}

{INVALID_SUFFIX_PREFIX}  {
    reportError(TokenInfo("Invalid prefix on ID or invalid suffix on Number", yytext),2);
}



{SINGLE_QUOTE} {
    BEGIN(STATE_CHAR);
    current_char = yytext; 
    current_processed_char ="";
    token_start=line_count;
}

<STATE_CHAR>{
    {SINGLE_QUOTE} { 
        current_char+=yytext;
        cout<<current_processed_char<<"\n";
        insert_char_into_tokenStream();
        BEGIN INITIAL;
    }
    {NEWLINE}  {
        reportError(TokenInfo("Unterminated character", current_char));
        line_count++;
        token_start=line_count;
        BEGIN INITIAL;

    }
    <<EOF>>		{
					reportError(TokenInfo("Unterminated character", current_char));
					BEGIN INITIAL;
				}
   .  {
    current_char+=yytext;
    current_processed_char+=yytext;
   }
}

{DOUBLE_QUOTE} {
    BEGIN(STATE_STRING);
    current_string = "";
    token_start=line_count;
    current_string+=yytext;
    current_processed_string="";
}

<STATE_STRING>{
    
    {DOUBLE_QUOTE} {
        current_string+=yytext;
        insert_string_into_tokenStream();
        current_string="";
        current_processed_string="";
        BEGIN(INITIAL);
    }

    {BACKSLASH}{NEWLINE} {
        current_string += yytext;
        line_count++;
    }

    {NEWLINE} {
        reportError(TokenInfo("Unterminated string", current_string),2);
        line_count++;
        current_string="";
        current_processed_string="";
        token_start=line_count;
        BEGIN(INITIAL);
    }

    {SINGLE_ESCAPE_CHAR} {
        current_string += yytext;
        
        current_processed_string+=getEscapedAsciiChar(yytext);
    }
    \\{ANYTHING_EXCEPT_BACKSLASH} {
        current_string += yytext;
        current_processed_string+=getEscapedAsciiChar(yytext);
    }

    <<EOF>> {
        reportError(TokenInfo("Unterminated string", current_string),2);
        current_string="";
        current_processed_string="";
        BEGIN(INITIAL);
    }

 

    . {
        current_string += yytext;
        current_processed_string+=yytext;
    }
}


\/{2}  {
    BEGIN STATE_SLASH_COMMENT;
    current_slash += yytext;
    token_start = line_count;
}

<STATE_SLASH_COMMENT>{
    {BACKSLASH}{NEWLINE} {
        current_slash += yytext;
        line_count++;
    }

    {NEWLINE} {
        logWriter(TokenInfo("COMMENT", current_slash));
        line_count++;
        token_start = line_count;
        current_slash="";
        BEGIN INITIAL;
    }

    <<EOF>> {
        logWriter(TokenInfo("COMMENT", current_slash));
        current_slash="";
        BEGIN INITIAL;
    }

    . {
        current_slash += yytext;
    }
}


\/\*  {
    BEGIN STATE_STAR_COMMENT;
    current_star += yytext;
    token_start = line_count;
}

<STATE_STAR_COMMENT>{
    \*\/ {
        current_star += yytext;
        logWriter(TokenInfo("COMMENT", current_star));
        BEGIN INITIAL;
        current_star="";
        token_start = line_count;
    }

    {NEWLINE} {
        current_star += yytext;
        line_count++;
    }

    <<EOF>> {
        reportError(TokenInfo("Unterminated comment", current_star),2);
        current_star="";
        BEGIN INITIAL;
    }

    . {
        current_star += yytext;
    }
}







. { reportError(TokenInfo("Unrecognized character",yytext),2);}

%%
int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s <input_file>\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        fprintf(stderr, "Error: Cannot open file %s\n", argv[1]);
        return 1;
    }

    yylex(); 
    fclose(yyin);

    
    symbolTable->printAllScopeTable(logWrite);

    logWrite<<"Total lines: "<<line_count<<"\n";
    logWrite<<"Total errors: "<<error_count<<"\n";
 
    delete symbolTable;
    return 0;
}


