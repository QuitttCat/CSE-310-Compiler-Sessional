parser grammar C2105044Parser;

options {
    tokenVocab = C2105044Lexer;
}

@parser::header {
    #include <iostream>
    #include <fstream>
    #include <string>
    #include <cstdlib>
    #include "C2105044Lexer.h"

    extern std::ofstream parserLogFile;
    extern std::ofstream errorFile;

    extern int syntaxErrorCount;
    #include "2105044_SymbolTable.hpp"
    #include "2105044_SymbolInfo.hpp"
    #include "2105044_ScopeTable.hpp"
    #include "2105044_hashLibrary.hpp"
    extern SymbolTable *symbolTable;
    extern  std::vector<std::tuple<std::string, std::string, int>> ds;
    extern bool enter;
}

@parser::members {
    void writeIntoparserLogFile(const std::string message) {
        if (!parserLogFile) {
            std::cout << "Error opening parserLogFile.txt" << std::endl;
            return;
        }

        parserLogFile << message << std::endl;
        parserLogFile.flush();
    }

    void writeIntoErrorFile(const std::string message) {
        if (!errorFile) {
            std::cout << "Error opening errorFile.txt" << std::endl;
            return;
        }
        errorFile << message << std::endl;
        errorFile.flush();
    }
}


start : p=program {
        writeIntoparserLogFile(
            "Line " + std::to_string($p.endLine) + ": start : program\n"
        );
        symbolTable->printAllScopeTable(parserLogFile);
        writeIntoparserLogFile(
            "Total number of lines: " + std::to_string($p.endLine)
        );
        writeIntoparserLogFile(
            "Total number of errors: " + std::to_string(syntaxErrorCount)
        );
    }
    ;

program returns [int endLine, std::string description]
    : p=program u=unit {
        $description = $p.description + $u.description+"\n";
        $endLine = $u.line_no;
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": program : program unit\n"
        );
        writeIntoparserLogFile($description);
    }
    | u=unit {
        $description = $u.description+"\n";
        $endLine = $u.line_no;
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": program : unit\n"
        );
        writeIntoparserLogFile($description);
    }
    ;

unit returns [int line_no, std::string description]
    : v=var_declaration {
        $line_no = $v.line_no;
        $description = $v.decl_str;
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": unit : var_declaration\n"
        );
        writeIntoparserLogFile($description + "\n");
    }
    | fd=func_declaration {
        $line_no = $fd.line_no;
        $description = $fd.func_str;
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": unit : func_declaration\n"
        );
        writeIntoparserLogFile($description + "\n");
    }
    | fdf=func_definition {
        $line_no = $fdf.line_no;
        $description = $fdf.description;
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": unit : func_definition\n"
        );
        writeIntoparserLogFile($description + "\n");
    }

    ;

     
func_declaration returns [std::string func_str, int line_no]
    : t=type_specifier id=ID LPAREN pl=parameter_list_dec
     RPAREN
     {
       std::string params = "";
        for (size_t i = 0; i < $pl.params.size(); ++i) {
            if (i > 0) params += ",";
            params += std::get<0>($pl.params[i]);
            if (!std::get<1>($pl.params[i]).empty())
                params += " " + std::get<1>($pl.params[i]);
        }
        $func_str = $t.type + " " + $id->getText() + "(" + params + ");";



        if (symbolTable->lookUpCurrent($id->getText()) != nullptr) {
            writeIntoErrorFile(
                "Error at line " + std::to_string($id->getLine()) +
                ": Multiple declaration of " + $id->getText() + "\n"
            );
            syntaxErrorCount++;
            writeIntoparserLogFile(
                "Error at line " + std::to_string($id->getLine()) +
                ": Multiple declaration of " + $id->getText() + "\n"
            );
        } else {
            symbolTable->insert($id->getText(), "FUNCTION");
            SymbolInfo* funcSym = symbolTable->lookUpCurrent($id->getText());
            if (funcSym != nullptr) {
                funcSym->setReturnType($t.type);
                std::vector<std::pair<std::string, std::string>> param_pairs;
                for (const auto& tup : $pl.params) {
                    param_pairs.push_back({std::get<0>(tup), std::get<1>(tup)});
                }
                funcSym->setParameterList(param_pairs);
                funcSym->setIsDeclaration(true);
                funcSym->setIsDefinition(false);
            }
        }
     }
    
     sm=SEMICOLON {
        $line_no = $sm->getLine();

        
 
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) +
            ": func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON\n"
        );
        writeIntoparserLogFile($func_str + "\n");
    }
    | t=type_specifier id=ID LPAREN RPAREN sm=SEMICOLON {
        $line_no = $sm->getLine();
        $func_str = $t.type + " " + $id->getText() + "();";


        if (symbolTable->lookUpCurrent($id->getText()) != nullptr) {
            writeIntoErrorFile(
                "Error at line " + std::to_string($id->getLine()) +
                ": Multiple declaration of " + $id->getText() + "\n"
            );
            syntaxErrorCount++;
            writeIntoparserLogFile(
                "Error at line " + std::to_string($id->getLine()) +
                ": Multiple declaration of " + $id->getText() + "\n"
            );
        } else {
            symbolTable->insert($id->getText(), "FUNCTION");
            SymbolInfo* funcSym = symbolTable->lookUpCurrent($id->getText());
            if (funcSym != nullptr) {
                funcSym->setReturnType($t.type);
                funcSym->setParameterList({}); 
                funcSym->setIsDeclaration(true);
                funcSym->setIsDefinition(false);
            }
        }
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) +
            ": func_declaration : type_specifier ID LPAREN RPAREN SEMICOLON\n"
        );
        writeIntoparserLogFile($func_str + "\n");
    }
    ;

func_definition returns [int line_no, std::string description]
    : t=type_specifier id=ID lp=LPAREN pl=parameter_list_dec rp=RPAREN {

        SymbolInfo* prev = symbolTable->lookUpCurrent($id->getText());
        int def_line = $rp->getLine();
        bool has_error = false;
        if(prev && !prev->getIsDefinition() and !prev->getIsDeclaration())
        {
            std::string err = "Error at line " + std::to_string(def_line) +
                              ": Multiple declaration of " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
            has_error = true;          
        }
        else if (prev && prev->getIsDefinition()) {
            std::string err = "Error at line " + std::to_string(def_line) +
                              ": Multiple definition of " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
            has_error = true;
        } else if (prev && prev->getIsDeclaration()) {
            if (prev->getReturnType() != $t.type) {
                std::string err = "Error at line " + std::to_string(def_line) +
                                  ": Return type mismatch of " + $id->getText() + "\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
                has_error = true;
            }
            const auto& declared_params = prev->getParameterList();
            const auto& defined_params = $pl.params;
            if (declared_params.size() != defined_params.size()) {
                std::string err = "Error at line " + std::to_string(def_line) +
                                  ": Total number of arguments mismatch with declaration in function " + $id->getText() + "\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
                has_error = true;
            } else {
                for (size_t i = 0; i < declared_params.size(); ++i) {
                    std::string declared_type = declared_params[i].first;
                    std::string defined_type  = std::get<0>(defined_params[i]);
                    if (declared_type != defined_type) {
                        std::string err = "Error at line " + std::to_string(def_line) +
                            ": " + std::to_string(i+1) + "th parameter mismatch in function " + $id->getText() + "\n";
                        writeIntoErrorFile(err);
                        syntaxErrorCount++;
                        writeIntoparserLogFile(err);
                        has_error = true;
                        break;
                    }
                }
            }
            if (!has_error) {
                prev->setIsDefinition(true);
                prev->setReturnType($t.type);
    const auto& tuple_params = $pl.params;
    std::vector<std::pair<std::string, std::string>> pair_params;
    for (const auto& tup : tuple_params) {
        pair_params.emplace_back(std::get<0>(tup), std::get<1>(tup));
    }
    prev->setParameterList(pair_params);
            }
        } else {
            symbolTable->insert($id->getText(), "FUNCTION");
            SymbolInfo* funcSym = symbolTable->lookUpCurrent($id->getText());
            if (funcSym) {
                funcSym->setReturnType($t.type);
        const auto& tuple_params = $pl.params;
        std::vector<std::pair<std::string, std::string>> pair_params;
        for (const auto& tup : tuple_params) {
            pair_params.emplace_back(std::get<0>(tup), std::get<1>(tup));
        }
        funcSym->setParameterList(pair_params);
                funcSym->setIsDeclaration(false);
                funcSym->setIsDefinition(true);
            }
        }
                enter=false;
        symbolTable->enterScope();

            for (size_t i = 0; i < $pl.params.size(); ++i) {
            std::string param_type = std::get<0>($pl.params[i]);
            std::string param_name = std::get<1>($pl.params[i]);
            symbolTable->insert(param_name, param_type);
        }
    }
      cs=compound_statement {
        if($t.type=="void" and ($cs.return_type!="" and $cs.return_type!="void"))
        {
            std::string err="Error at line "+ std::to_string($cs.line_no)+": Cannot return value from function "+ $id->getText()+ " with void return type\n"; 
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        else if($t.type=="void" and ($cs.return_type=="" or $cs.return_type=="void"))
        {

        }
        else if($t.type!=$cs.return_type and $cs.return_type!="" and $cs.return_type=="void")
        {
            std::string err="Error at line "+ std::to_string($cs.line_no)+":return type is not matching with defined type\n"; 
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        std::string param_str = "";
        const auto& params = $pl.params;
        for (size_t i = 0; i < params.size(); ++i) {
            if (i > 0) param_str += ",";
            param_str += std::get<0>(params[i]) + " " + std::get<1>(params[i]);
        }
        $description = $t.type + " " + $id->getText() + "(" + param_str + ")" + $cs.description;
        $line_no = $cs.line_no;
        if(param_str==""){
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": func_definition : type_specifier ID LPAREN RPAREN compound_statement\n"
        );
        }
        else
        {
            writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement\n"
        );
        }

        writeIntoparserLogFile($description + "\n");
      }
    | t=type_specifier id=ID lp=LPAREN rp=RPAREN {
        SymbolInfo* prev = symbolTable->lookUpCurrent($id->getText());
        int def_line = $rp->getLine();
        bool has_error = false;

        if (prev && prev->getIsDefinition()) {
            std::string err = "Error at line " + std::to_string(def_line) +
                              ": Multiple definition of " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
            has_error = true;
        } else if (prev && prev->getIsDeclaration()) {
            if (prev->getReturnType() != $t.type) {
                std::string err = "Error at line " + std::to_string(def_line) +
                                  ": Return type mismatch of " + $id->getText() + "\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
                has_error = true;
            }
            if (!prev->getParameterList().empty()) {
                std::string err = "Error at line " + std::to_string(def_line) +
                                  ": Total number of arguments mismatch with declaration in function " + $id->getText() + "\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
                has_error = true;
            }
            if (!has_error) {
                prev->setIsDefinition(true);
                prev->setReturnType($t.type);
                prev->setParameterList({});
            }
        } else {
            symbolTable->insert($id->getText(), "FUNCTION");
            SymbolInfo* funcSym = symbolTable->lookUpCurrent($id->getText());
            if (funcSym) {
                funcSym->setReturnType($t.type);
                funcSym->setParameterList({});
                funcSym->setIsDeclaration(false);
                funcSym->setIsDefinition(true);
            }
        }
    }
      cs=compound_statement {
        $description = $t.type + " " + $id->getText() + "()" + $cs.description;
        $line_no = $cs.line_no;

        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": func_definition : type_specifier ID LPAREN RPAREN compound_statement\n"
        );
        writeIntoparserLogFile($description + "\n");
      }
    ;


parameter_list_dec returns [std::vector<std::tuple<std::string, std::string, int>> params, int line_no]
    : pl=parameter_list_dec COMMA t=type_specifier id=ID {
        $params = $pl.params;
        int prev_line = -1;
        bool duplicate = false;
        for (size_t j = 0; j < $params.size(); ++j) {
            if (std::get<1>($params[j]) == $id->getText()) {
                duplicate = true;
                prev_line = std::get<2>($params[j]);
                break;
            }
        }
        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine()) +
                ": Multiple declaration of " + $id->getText() + " in parameter\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        $params.push_back(std::make_tuple($t.type, $id->getText(), $id->getLine()));
        $line_no = $id->getLine(); 

        std::string param_str = "";
        for (size_t i = 0; i < $params.size(); ++i) {
            if (i > 0) param_str += ",";
            param_str += std::get<0>($params[i]);
            if (!std::get<1>($params[i]).empty())
                param_str += " " + std::get<1>($params[i]);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) +
            ": parameter_list : parameter_list COMMA type_specifier ID\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }
    | pl=parameter_list_dec COMMA t=type_specifier {
        $params = $pl.params;
        $params.push_back(std::make_tuple($t.type, "", $t.line_no));
        $line_no = $t.line_no;

        std::string param_str = "";
        for (size_t i = 0; i < $params.size(); ++i) {
            if (i > 0) param_str += ",";
            param_str += std::get<0>($params[i]);
            if (!std::get<1>($params[i]).empty())
                param_str += " " + std::get<1>($params[i]);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($t.line_no) +
            ": parameter_list : parameter_list COMMA type_specifier\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }
    | t=type_specifier id=ID {
        $params.clear();
        $params.push_back(std::make_tuple($t.type, $id->getText(), $id->getLine()));
        $line_no = $id->getLine();

        std::string param_str = $t.type + " " + $id->getText();
        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) +
            ": parameter_list : type_specifier ID\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }

      |  t=type_specifier te=type_error {
        syntaxErrorCount++;
        $params.clear();
        //$params.push_back(std::make_tuple($t.type, "", $te.line_no));
        $line_no = $te.line_no;

        std::string param_str = $t.type ;
        writeIntoparserLogFile(
            "Line " + std::to_string($te.line_no) +
            ": parameter_list : type_specifier\n"
        );
        writeIntoparserLogFile(param_str + "\n");
        std::string err = "Error at line " + std::to_string($te.line_no) +
                      ": syntax error, unexpected " + $te.error_type +", expecting RPAREN or COMMA\n";
       writeIntoparserLogFile(err);
       writeIntoErrorFile(err);
      }
        

    | t=type_specifier {
        $params.clear();
        $params.push_back(std::make_tuple($t.type, "", $t.line_no));
        $line_no = $t.line_no;

        std::string param_str = $t.type;
        writeIntoparserLogFile(
            "Line " + std::to_string($t.line_no) +
            ": parameter_list : type_specifier\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }
    ;



parameter_list_def returns [std::vector<std::tuple<std::string, std::string, int>> params, int line_no]
    : pl=parameter_list_def COMMA t=type_specifier id=ID {
        $params = $pl.params;
        int prev_line = -1;
        bool duplicate = false;
        for (size_t j = 0; j < $params.size(); ++j) {
            if (std::get<1>($params[j]) == $id->getText()) {
                duplicate = true;
                prev_line = std::get<2>($params[j]); // Line of original declaration
                break;
            }
        }
        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine())
                + ": Multiple declaration of " + $id->getText() + " in parameter\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        $params.push_back(std::make_tuple($t.type, $id->getText(), $id->getLine()));
        $line_no = $id->getLine();

        std::string param_str = "";
        for (size_t i = 0; i < $params.size(); ++i) {
            if (i > 0) param_str += ",";
            param_str += std::get<0>($params[i]) + " " + std::get<1>($params[i]);
        }
        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) +
            ": parameter_list : parameter_list COMMA type_specifier ID\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }
    | t=type_specifier id=ID {
        $params.clear();
        $params.push_back(std::make_tuple($t.type, $id->getText(), $id->getLine()));
        $line_no = $id->getLine();

        std::string param_str = $t.type + " " + $id->getText();
        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) +
            ": parameter_list : type_specifier ID\n"
        );
        writeIntoparserLogFile(param_str + "\n");
      }

    ;




 		
compound_statement returns [int line_no, std::string description,std::string return_type]
    : lc=LCURL {
        if(enter)symbolTable->enterScope();
        enter=true;

    }
    sts=statements
    {
        $return_type=$sts.return_type;
    }
    rc=RCURL {
        $line_no = $rc->getLine();
        std::string body = "";
        for (size_t i = 0; i < $sts.stmts.size(); ++i) {
            body += $sts.stmts[i].second + "\n";
        }
        $description = "{\n" + body + "}";
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": compound_statement : LCURL statements RCURL\n"
        );
        writeIntoparserLogFile($description + "\n");
        symbolTable->printAllScopeTable(parserLogFile);
        symbolTable->exitScope();
      }
    | lc=LCURL {
        if(enter)symbolTable->enterScope();
        enter=true;

    }
      rc=RCURL {
        $line_no = $rc->getLine();
        $description = "{}";
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": compound_statement : LCURL RCURL\n"
        );
        $return_type="";
        writeIntoparserLogFile($description + "\n");
        symbolTable->printAllScopeTable(parserLogFile);
        symbolTable->exitScope();
      }
    ;

 		    
var_declaration returns [std::string decl_str, int line_no]
    : t=type_specifier dl=declaration_list sm=SEMICOLON {
        $line_no = $sm->getLine();
        $decl_str = $t.type + " ";
        for (size_t i = 0; i < $dl.decls.size(); ++i) {
            if (i > 0) $decl_str += ",";
            $decl_str += std::get<0>($dl.decls[i]);
        }
        $decl_str+=";";


        for (size_t i = 0; i < $dl.decls.size(); ++i) {
            std::string var_name = std::get<0>($dl.decls[i]);
            std::string var_kind = std::get<1>($dl.decls[i]);
            int decl_line = std::get<2>($dl.decls[i]);

            std::string symbol_name = var_name;
            if (var_kind == "ARRAY") {
                size_t pos = var_name.find('[');
                if (pos != std::string::npos) {
                    symbol_name = var_name.substr(0, pos);
                }
            }

            if (symbolTable->lookUpCurrent(symbol_name) != nullptr) {
                // writeIntoErrorFile(
                //     "Error at line " + std::to_string(decl_line) +
                //     ": Multiple declaration of " + symbol_name + "\n"
                // );
                //syntaxErrorCount++;
                // writeIntoparserLogFile(
                //     "Error at line " + std::to_string(decl_line) +
                //     ": Multiple declaration of " + symbol_name + "\n"
                // );
            } else {
                std::string type_str = $t.type;
                if (var_kind == "ARRAY") {
                    type_str += " ARRAY";
                }
                symbolTable->insert(symbol_name, type_str);
                symbolTable->lookUpCurrent(symbol_name)->setIsArray(var_kind == "ARRAY");
            }
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": var_declaration : type_specifier declaration_list SEMICOLON\n"
        );
        if ($t.type == "void") {
        writeIntoErrorFile(
        "Error at line " + std::to_string($line_no) + ": Variable type cannot be void\n"
        );
        syntaxErrorCount++;
        writeIntoparserLogFile(
        "Error at line " + std::to_string($line_no) + ": Variable type cannot be void\n"
        );
        }
        writeIntoparserLogFile($decl_str + "\n");
    }
    | t=type_specifier de=declaration_list_err sm=SEMICOLON {
        writeIntoErrorFile(
            std::string("Line# ") + std::to_string($sm->getLine()) +
            " with error name: " + $de.error_name +
            " - Syntax error at declaration list of variable declaration"
        );

        syntaxErrorCount++;
      }
    ;

declaration_list_err returns [std::string error_name]: {
        $error_name = "Error in declaration list";
    };

 		 
type_specifier returns [std::string type, int line_no]	
    : INT {
        $type = "int";
        $line_no = $INT->getLine();
        writeIntoparserLogFile(
            "Line " + std::to_string($INT->getLine()) + ": type_specifier : INT\n"
        );
        writeIntoparserLogFile($INT->getText() + "\n");
      }
    | FLOAT {
        $type = "float";
        $line_no = $FLOAT->getLine();
        writeIntoparserLogFile(
            "Line " + std::to_string($FLOAT->getLine()) + ": type_specifier : FLOAT\n"
        );
        writeIntoparserLogFile($FLOAT->getText() + "\n");
      }
    | VOID {
        $type = "void";
        $line_no = $VOID->getLine();
        writeIntoparserLogFile(
            "Line " + std::to_string($VOID->getLine()) + ": type_specifier : VOID\n"
        );
        writeIntoparserLogFile($VOID->getText() + "\n");
      }
    ;


 declaration_list returns [std::vector<std::tuple<std::string, std::string, int>> decls, int line_no]
    : dl=declaration_list COMMA id=ID {
        $decls = $dl.decls;
        std::string var_name = $id->getText();
        bool duplicate = false;

       
        for (size_t j = 0; j < $decls.size(); ++j) {
            if (std::get<0>($decls[j]) == var_name) {
                duplicate = true;
                break;
            }
        }
        
        if (!duplicate && symbolTable->lookUpCurrent(var_name) != nullptr) {
            duplicate = true;
        }

        $decls.push_back(std::make_tuple(var_name, "ID", $id->getLine()));
        $line_no = $id->getLine();

        std::string names = "";
        for (size_t i = 0; i < $decls.size(); ++i) {
            if (i > 0) names += ",";
            names += std::get<0>($decls[i]);
        }

        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine())
                + ": Multiple declaration of " + var_name + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) + ": declaration_list : declaration_list COMMA ID\n"
        );
        writeIntoparserLogFile(names + "\n");
      }
    | dl=declaration_list COMMA id=ID LTHIRD ci=CONST_INT RTHIRD {
        $decls = $dl.decls;
        std::string arr_name = $id->getText() + "[" + $ci->getText() + "]";
        std::string base_name = $id->getText();
        bool duplicate = false;

        for (size_t j = 0; j < $decls.size(); ++j) {
            std::string name_in_vec = std::get<0>($decls[j]);
        
            if (name_in_vec == base_name || name_in_vec.substr(0, name_in_vec.find('[')) == base_name) {
                duplicate = true;
                break;
            }
        }

        if (!duplicate && symbolTable->lookUpCurrent(base_name) != nullptr) {
            duplicate = true;
        }

        $decls.push_back(std::make_tuple(arr_name, "ARRAY", $RTHIRD->getLine()));
        $line_no = $RTHIRD->getLine();

        std::string names = "";
        for (size_t i = 0; i < $decls.size(); ++i) {
            if (i > 0) names += ",";
            names += std::get<0>($decls[i]);
        }

        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine())
                + ": Multiple declaration of " + base_name + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($RTHIRD->getLine()) + ": declaration_list : declaration_list COMMA ID LTHIRD CONST_INT RTHIRD\n"
        );
        writeIntoparserLogFile(names + "\n");
      }
    | id=ID {
        $decls.clear();
        std::string var_name = $id->getText();
        bool duplicate = false;

        if (symbolTable->lookUpCurrent(var_name) != nullptr) {
            duplicate = true;
        }

        $decls.push_back(std::make_tuple(var_name, "ID", $id->getLine()));
        $line_no = $id->getLine();

        std::string names = var_name;

        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine())
                + ": Multiple declaration of " + var_name + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) + ": declaration_list : ID\n"
        );
        writeIntoparserLogFile(names + "\n");
      }
    | id=ID LTHIRD ci=CONST_INT RTHIRD {
        $decls.clear();
        std::string arr_name = $id->getText() + "[" + $ci->getText() + "]";
        std::string base_name = $id->getText();
        bool duplicate = false;

        if (symbolTable->lookUpCurrent(base_name) != nullptr) {
            duplicate = true;
        }

        $decls.push_back(std::make_tuple(arr_name, "ARRAY", $RTHIRD->getLine()));
        $line_no = $RTHIRD->getLine();

        std::string names = arr_name;

        if (duplicate) {
            std::string err = "Error at line " + std::to_string($id->getLine())
                + ": Multiple declaration of " + base_name + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }

        writeIntoparserLogFile(
            "Line " + std::to_string($RTHIRD->getLine()) + ": declaration_list : ID LTHIRD CONST_INT RTHIRD\n"
        );
        writeIntoparserLogFile(names + "\n");
      }


      | dl=declaration_list de=declaration_error id=ID
    {  $decls = $dl.decls;
       $line_no = $de.line_no;
       std::string err="Error at line "+std::to_string($id->getLine())+": syntax error, unexpected "+$de.error_type+", expecting COMMA or SEMICOLON\n";
       writeIntoErrorFile(err);
       writeIntoparserLogFile(err);
       syntaxErrorCount++;
    }

      | dl=declaration_list de=declaration_error id=ID
    {  $decls = $dl.decls;
       $line_no = $de.line_no;
       std::string err="Error at line "+std::to_string($id->getLine())+": syntax error, unexpected "+$de.error_type+", expecting COMMA or SEMICOLON\n";
       writeIntoErrorFile(err);
       writeIntoparserLogFile(err);
       syntaxErrorCount++;
    }

    ;





 		  
statements returns [std::vector<std::pair<int, std::string>> stmts, int line_no,std::string return_type]
    : s=statement {
        $stmts.clear();
        if($s.errr==0){
        $stmts.push_back(std::make_pair($s.line_no, $s.description));
        $line_no = $s.line_no;
        $return_type=$s.return_type;
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": statements : statement\n"
        );
        writeIntoparserLogFile($s.description + "\n");
        }
        else
        {
            $line_no=$s.line_no;
        }
      }
    | sts=statements s=statement {
        $stmts = $sts.stmts;
        $line_no = $s.line_no;
        if($sts.return_type.empty())
        {
            $return_type=$s.return_type;
        } 

        if($s.errr==0){

        $stmts.push_back(std::make_pair($s.line_no, $s.description));
        
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": statements : statements statement\n"
        );
        std::string all = "";
        for (size_t i = 0; i < $stmts.size(); ++i) {
            all += $stmts[i].second + "\n";
        }
        
        writeIntoparserLogFile(all);
        }
        else
        {
            
        }
      }
    ;


statement returns [int line_no, std::string description,std::string return_type,bool errr]
    : v=var_declaration {
        $errr=0;
        $line_no = $v.line_no;
        $return_type="";
        $description = $v.decl_str;
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : var_declaration"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | es=expression_statement {
        $errr=0;
        $line_no = $es.line_no;
        $return_type="";
        $description = $es.description;
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : expression_statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | cs=compound_statement {
        $errr=0;
        $line_no = $cs.line_no;
        $return_type="";        
        $description = $cs.description;
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : compound_statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | f=FOR lp=LPAREN es1=expression_statement es2=expression_statement e=expression rp=RPAREN st=statement {
        $line_no = $st.line_no;
        $errr=0;
        $return_type="";
        $description = "for(" + $es1.description + $es2.description + $e.description + ")" + $st.description;
    
        if($e.type == "void") {
          std::string err = "Error at line " + std::to_string($e.line_no) + ": Void function used in expression"+"\n";
          writeIntoErrorFile(err);
          syntaxErrorCount++;
          writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | i1=IF lp=LPAREN e=expression rp=RPAREN st=statement {
        $line_no = $st.line_no;
        $errr=0;
        $return_type="";
        $description = "if(" + $e.description + ")" + $st.description;
        if($e.type == "void") {
          std::string err = "Error at line " + std::to_string($e.line_no) + ": Void function used in expression"+"\n";
          writeIntoErrorFile(err);
          syntaxErrorCount++;
          writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : IF LPAREN expression RPAREN statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | i2=IF lp=LPAREN e=expression rp=RPAREN st1=statement ELSE st2=statement {
        $line_no = $st2.line_no;
        $errr=0;
        $return_type="";
        $description = "if(" + $e.description + ")" + $st1.description + "else " + $st2.description;
        if($e.type == "void") {
          std::string err = "Error at line " + std::to_string($e.line_no) + ": Void function used in expression"+"\n";
          writeIntoErrorFile(err);
          syntaxErrorCount++;
          writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : IF LPAREN expression RPAREN statement ELSE statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | w=WHILE lp=LPAREN e=expression rp=RPAREN st=statement {
        $line_no = $st.line_no;
        $return_type="";
        $errr=0;
        $description = "while(" + $e.description + ")" + $st.description;
        if($e.type == "void") {
          std::string err = "Error at line " + std::to_string($e.line_no) + ": Void function used in expression"+"\n";
          writeIntoErrorFile(err);
          syntaxErrorCount++;
          writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : WHILE LPAREN expression RPAREN statement"+"\n");
        writeIntoparserLogFile($description+"\n");
      }
    | p=PRINTF lp=LPAREN id=ID rp=RPAREN sc=SEMICOLON {
        $line_no = $sc->getLine();
        $return_type="";
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : PRINTLN LPAREN ID RPAREN SEMICOLON"+"\n");
        SymbolInfo* sym = symbolTable->lookUp($id->getText());
        if (sym == nullptr) {
        std::string err = "Error at line " + std::to_string($id->getLine()) +
                          ": Undeclared variable " + $id->getText() + "\n";
        writeIntoErrorFile(err);
        syntaxErrorCount++;
        writeIntoparserLogFile(err);
        $errr=0;
    }

        $description = "printf(" + $id->getText() + ");";
        writeIntoparserLogFile($description+"\n");
      }
    | r=RETURN e=expression sc=SEMICOLON {
        $line_no = $sc->getLine();
        $return_type=$e.type;
        $description = "return " + $e.description + ";";
        if($e.type == "void") {
          std::string err = "Error at line " + std::to_string($e.line_no) + ": Void function returned"+"\n";
          writeIntoErrorFile(err);
          syntaxErrorCount++;
          writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile("Line " + std::to_string($line_no) + ": statement : RETURN expression SEMICOLON"+"\n");
        writeIntoparserLogFile($description+"\n");
        $errr=0;
      }

     

    | v2=variable a=ASSIGNOP sle=simple_expression_error 
    {
        $line_no = $sle.line_no;
        $return_type=$v2.type;
        $description ="";
        $errr=1;
        syntaxErrorCount++;
    }

       | sle=simple_expression_error 
    {
        $line_no = $sle.line_no;
        $description ="";
        $errr=1;
        syntaxErrorCount++;
    }

        | u=UNRECOGNIZED {
           std::string err = "Error at line " + std::to_string($u->getLine()) + 
                          ": Unrecognized character " + $u->getText() +"\n";
           writeIntoErrorFile(err);
           writeIntoparserLogFile(err);
           $errr=1;
           syntaxErrorCount++;
          
    }
      
    ;

	  
expression_statement returns [int line_no, std::string description]
    : sc=SEMICOLON {
        writeIntoparserLogFile(
            "Line " + std::to_string($sc->getLine()) + ": expression_statement : SEMICOLON\n"
        );
        writeIntoparserLogFile(";\n");
        $line_no = $sc->getLine();
        $description = ";";
      }
    | e=expression sc=SEMICOLON {
        writeIntoparserLogFile(
            "Line " + std::to_string($sc->getLine()) + ": expression_statement : expression SEMICOLON\n"
        );
        std::string matched = $e.description + ";";
        writeIntoparserLogFile(matched + "\n");
        $line_no = $sc->getLine();
        $description = matched;
      }
    ;

	  
variable returns [std::string type, int line_no, std::string description]
    : id=ID {
        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) + ": variable : ID\n"
        );
        SymbolInfo* sym = symbolTable->lookUp($id->getText());
        if (sym == nullptr) {
            std::string err = "Error at line " + std::to_string($id->getLine()) +
                              ": Undeclared variable " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile($id->getText() + "\n");

        if (sym && sym->getIsArray()) {
            std::string base_type = sym->getSymbolType();
            size_t pos = base_type.find(" ARRAY");
            if (pos != std::string::npos)
                base_type = base_type.substr(0, pos);
            $type = base_type + "_pointer";
        } else if (sym)
            $type = sym->getSymbolType();
        else
            $type = "";
        $line_no = $id->getLine();
        $description = $id->getText();
      }
    | id=ID lth=LTHIRD e=expression rth=RTHIRD {
        writeIntoparserLogFile(
            "Line " + std::to_string($id->getLine()) + ": variable : ID LTHIRD expression RTHIRD\n"
        );
        SymbolInfo* sym = symbolTable->lookUp($id->getText());
        if (sym == nullptr) {
            std::string err = "Error at line " + std::to_string($id->getLine()) +
                              ": Undeclared variable " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        } else {
            if (!sym->getIsArray()) {
                std::string err = "Error at line " + std::to_string($id->getLine()) +
                                  ": " + $id->getText() + " not an array\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
            }
            if ($e.type != "int") {
                std::string err = "Error at line " + std::to_string($e.line_no) +
                                  ": Expression inside third brackets not an integer\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
            }
        }
        std::string matched = $id->getText() + "[" + $e.text + "]";
        writeIntoparserLogFile(matched + "\n");


        if (sym && sym->getIsArray()) {
            std::string base_type = sym->getSymbolType();
            size_t pos = base_type.find(" ARRAY");
            if (pos != std::string::npos)
                base_type = base_type.substr(0, pos);
            $type = base_type ;
        } else
            $type = "";
        $line_no = $id->getLine();
        $description = $id->getText() + "[" + $e.description + "]";
      }
    ;

	 
expression returns [std::string type, int line_no, std::string description]
    : l=logic_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($l.line_no) + ": expression : logic_expression\n"
        );
        writeIntoparserLogFile($l.description + "\n");
        $type = $l.type;
        $line_no = $l.line_no;
        $description = $l.description;
      }
    | v=variable a=ASSIGNOP l=logic_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($l.line_no) + ": expression : variable ASSIGNOP logic_expression\n"
        );
        $description = $v.description + $a->getText() + $l.description;


        if ($l.type == "void") {
            std::string err = "Error at line " + std::to_string($l.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        
        else if ($v.type != $l.type) {
            SymbolInfo* sym = symbolTable->lookUp($v.description);
            std::string err="";
            if(sym && sym->getIsArray()==1){
            err = "Error at line " + std::to_string($l.line_no) +
                              ": Type mismatch, "+ sym->getSymbolName() +" is an array\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
            }       
            else if($l.type=="")
            {

            }                                                  
            else if($v.type!="" and ($v.type!="float")){
            err = "Error at line " + std::to_string($l.line_no) +
                              ": Type Mismatch\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);}
        
          

        }

        writeIntoparserLogFile($description + "\n");
        $type = $v.type;
        $line_no = $l.line_no;
      }
    ;


logic_expression returns [std::string type, int line_no, std::string description]
    : r=rel_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($r.line_no) + ": logic_expression : rel_expression\n"
        );
        writeIntoparserLogFile($r.description + "\n");
        $type = $r.type;
        $line_no = $r.line_no;
        $description = $r.description;
      }
    | r1=rel_expression op=LOGICOP r2=rel_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($r2.line_no) + ": logic_expression : rel_expression LOGICOP rel_expression\n"
        );
        $description = $r1.description + $op->getText() + $r2.description;

    
        if ($r1.type == "void") {
            std::string err = "Error at line " + std::to_string($r1.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        if ($r2.type == "void") {
            std::string err = "Error at line " + std::to_string($r2.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
    


        writeIntoparserLogFile($description + "\n");
        $type = "int";
        $line_no = $r2.line_no;
      }
    ;

			
rel_expression returns [std::string type, int line_no, std::string description]
    : s=simple_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($s.line_no) + ": rel_expression : simple_expression\n"
        );
        writeIntoparserLogFile($s.description + "\n");
        $type = $s.type;
        $line_no = $s.line_no;
        $description = $s.description;
      }
    | s1=simple_expression op=RELOP s2=simple_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($s2.line_no) + ": rel_expression : simple_expression RELOP simple_expression\n"
        );
        $description = $s1.description + $op->getText() + $s2.description;

       
        if ($s1.type == "void") {
            std::string err = "Error at line " + std::to_string($s1.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        if ($s2.type == "void") {
            std::string err = "Error at line " + std::to_string($s2.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
     
        writeIntoparserLogFile($description + "\n");
        $type = "int"; 
        $line_no = $s2.line_no;
      }
    ;




simple_expression returns [std::string type, int line_no, std::string description]
    : t=term {
        writeIntoparserLogFile(
            "Line " + std::to_string($t.line_no) + ": simple_expression : term\n"
        );
        writeIntoparserLogFile($t.description + "\n");
        $type = $t.type;
        $line_no = $t.line_no;
        $description = $t.description;
      }
    | s=simple_expression op=ADDOP t=term {
        writeIntoparserLogFile(
            "Line " + std::to_string($t.line_no) + ": simple_expression : simple_expression ADDOP term\n"
        );
        $description = $s.description + $op->getText() + $t.description;

        
        if ($s.type == "void") {
            std::string err = "Error at line " + std::to_string($s.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        if ($t.type == "void") {
            std::string err = "Error at line " + std::to_string($t.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
    


        writeIntoparserLogFile($description + "\n");
        $type = ($s.type == "float" || $t.type == "float") ? "float" : "int";
        $line_no = $t.line_no;
      }
    
    ;


simple_expression_error returns [int line_no,std::string error_type]
    : s=simple_expression op=ADDOP sle=simple_expression_error_symbol 
    {
        std::string err="Error at line "+std::to_string($sle.line_no)+": syntax error, unexpected "+$sle.error_type+"\n";
        writeIntoparserLogFile(err);
        writeIntoErrorFile(err);
        
        $error_type=$sle.error_type;
    } 
    t=logic_expression {
         $line_no = $t.line_no;
    }
    ;
		
term returns [std::string type, int line_no, std::string description]
    : u=unary_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": term : unary_expression\n"
        );
        writeIntoparserLogFile($u.description + "\n");
        $type = $u.type;
        $line_no = $u.line_no;
        $description = $u.description;
      }
    | t=term op=MULOP u=unary_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": term : term MULOP unary_expression\n"
        );
        $description = $t.description + $op->getText() + $u.description;

    
        if ($t.type == "void") {
            std::string err = "Error at line " + std::to_string($t.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        if ($u.type == "void") {
            std::string err = "Error at line " + std::to_string($u.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        


       
        if ($op->getText() == "%") {
            if ($t.type != "int" || $u.type != "int") {
                std::string err = "Error at line " + std::to_string($u.line_no) +
                                  ": Non-Integer operand on modulus operator\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
            }
            
            if ($u.description == "0") {
                std::string err = "Error at line " + std::to_string($u.line_no) +
                                  ": Modulus by Zero\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
            }
        }
        if ($op->getText() == "/") {
            if ($u.description == "0") {
                std::string err = "Error at line " + std::to_string($u.line_no) +
                                  ": Divided by Zero\n";
                writeIntoErrorFile(err);
                syntaxErrorCount++;
                writeIntoparserLogFile(err);
            }
        }

        writeIntoparserLogFile($description + "\n");
        $type = "int";
        $line_no = $u.line_no;
      }
    ;


unary_expression returns [std::string type, int line_no, std::string description]
    : op=ADDOP u=unary_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": unary_expression : ADDOP unary_expression\n"
        );
        $description = $op->getText() + $u.description;
        if ($u.type == "void") {
            std::string err = "Error at line " + std::to_string($u.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile($description + "\n");
        $type = $u.type;
        $line_no = $u.line_no;
      }
    | n=NOT u=unary_expression {
        writeIntoparserLogFile(
            "Line " + std::to_string($u.line_no) + ": unary_expression : NOT unary_expression\n"
        );
        $description = $n->getText() + $u.description;
        if ($u.type == "void") {
            std::string err = "Error at line " + std::to_string($u.line_no) +
                              ": Void function used in expression\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
        }
        writeIntoparserLogFile($description + "\n");
        $type = "int";
        $line_no = $u.line_no;
      }
    | f=factor {
        writeIntoparserLogFile(
            "Line " + std::to_string($f.line_no) + ": unary_expression : factor\n"
        );
        writeIntoparserLogFile($f.description + "\n");
        $type = $f.type;
        $line_no = $f.line_no;
        $description = $f.description;
      }
    ;


	
factor returns [std::string type, int line_no, std::string description]
    : v=variable {
        writeIntoparserLogFile(
            "Line " + std::to_string($v.line_no) + ": factor : variable\n"
        );
        writeIntoparserLogFile($v.description + "\n");
        $type = $v.type;
        $line_no = $v.line_no;
        $description = $v.description;
      }
    | id=ID lp=LPAREN al=argument_list rp=RPAREN {
    writeIntoparserLogFile(
        "Line " + std::to_string($rp->getLine()) + ": factor : ID LPAREN argument_list RPAREN\n"
    );


    SymbolInfo* func = symbolTable->lookUp($id->getText());

    if (!func) {
        std::string err = "Error at line " + std::to_string($id->getLine()) +
                          ": Undefined function " + $id->getText() + "\n";
        writeIntoErrorFile(err);
        syntaxErrorCount++;
        writeIntoparserLogFile(err);
        $type = "";
    }
    else if(func->getSymbolType() != "FUNCTION")
    {
        std::string err = "Error at line " + std::to_string($id->getLine()) +
                          ": "+$id->getText() + "is not a function " + $id->getText() + "\n";
        writeIntoErrorFile(err);
        syntaxErrorCount++;
        writeIntoparserLogFile(err);
        $type = "";  
    }
    else if (func->getIsDeclaration() && !func->getIsDefinition()) {
        std::string err = "Error at line " + std::to_string($id->getLine()) +
                          ": Funtion is only declared,never defined" + $id->getText() + "\n";
        writeIntoErrorFile(err);
        syntaxErrorCount++;
        writeIntoparserLogFile(err);
        $type = "";
    } else {
        const auto &paramList = func->getParameterList();
        const auto &argList = $al.args;
        bool mismatch = false;
        if (paramList.size() != argList.size()) {
            std::string err = "Error at line " + std::to_string($id->getLine()) +
                              ": Total number of arguments mismatch with declaration in function " + $id->getText() + "\n";
            writeIntoErrorFile(err);
            syntaxErrorCount++;
            writeIntoparserLogFile(err);
            $type = func->getReturnType();
        } else {
            for (size_t i = 0; i < paramList.size(); ++i) {
                std::string paramType = paramList[i].first;
                std::string argType = std::get<0>(argList[i]);
                std::string argDesc = std::get<1>(argList[i]);
                int argLine = std::get<2>(argList[i]);

               
                if (paramType == "int" && argType == "int_pointer") {
                    std::string err = "Error at line " + std::to_string(argLine) +
                                      ": Type mismatch, " + argDesc + " is an array\n";
                    writeIntoErrorFile(err);
                    syntaxErrorCount++;
                    writeIntoparserLogFile(err);
                    mismatch = true;
                    break;
                }
                if (paramType == "float" && argType == "float_pointer") {
                    std::string err = "Error at line " + std::to_string(argLine) +
                                      ": Type mismatch, " + argDesc + " is an array\n";
                    writeIntoErrorFile(err);
                    syntaxErrorCount++;
                    writeIntoparserLogFile(err);
                    mismatch = true;
                    break;
                }
        
                if (paramType != argType) {
                    std::string err = "Error at line " + std::to_string(argLine) +
                                      ": " + std::to_string(i+1) + "th argument mismatch in function " + $id->getText() + "\n";
                    writeIntoErrorFile(err);
                    syntaxErrorCount++;
                    writeIntoparserLogFile(err);
                    mismatch = true;
                    break;
                }
            }
            $type = func->getReturnType();
        }
    }
    std::string matched = $id->getText() + "(" + $al.description + ")";
    writeIntoparserLogFile(matched + "\n");
    $line_no = $rp->getLine();
    $description = matched;
}

    | lp=LPAREN e=expression rp=RPAREN {
        writeIntoparserLogFile(
            "Line " + std::to_string($rp->getLine()) + ": factor : LPAREN expression RPAREN\n"
        );
        std::string matched = "(" + $e.description + ")";
        writeIntoparserLogFile(matched + "\n");
        $type = $e.type;
        $line_no = $rp->getLine();
        $description = matched;
      }
    | ci=CONST_INT {
        writeIntoparserLogFile(
            "Line " + std::to_string($ci->getLine()) + ": factor : CONST_INT\n"
        );
        writeIntoparserLogFile($ci->getText() + "\n");
        $type = "int";
        $line_no = $ci->getLine();
        $description = $ci->getText();
      }
    | cf=CONST_FLOAT {
        writeIntoparserLogFile(
            "Line " + std::to_string($cf->getLine()) + ": factor : CONST_FLOAT\n"
        );
        writeIntoparserLogFile($cf->getText() + "\n");
        $type = "float";
        $line_no = $cf->getLine();
        $description = $cf->getText();
      }
    | v=variable inc=INCOP {
        writeIntoparserLogFile(
            "Line " + std::to_string($inc->getLine()) + ": factor : variable INCOP\n"
        );
        std::string matched = $v.description + $inc->getText();
        writeIntoparserLogFile(matched + "\n");
        $type = $v.type;
        $line_no = $inc->getLine();
        $description = matched;
      }
    | v=variable dec=DECOP {
        writeIntoparserLogFile(
            "Line " + std::to_string($dec->getLine()) + ": factor : variable DECOP\n"
        );
        std::string matched = $v.description + $dec->getText();
        writeIntoparserLogFile(matched + "\n");
        $type = $v.type;
        $line_no = $dec->getLine();
        $description = matched;
      }
    ;

	
argument_list returns [std::vector<std::tuple<std::string, std::string, int>> args, int line_no, std::string description]
    : a=arguments {
        $args = $a.args;
        $line_no = $a.line_no;
        $description = "";
        for (size_t i = 0; i < $args.size(); ++i) {
            if (i > 0) $description += ",";
            $description += std::get<1>($args[i]);
        }
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": argument_list : arguments\n"
        );
        writeIntoparserLogFile($description + "\n");
      }
    | {
        $args.clear();
        $line_no = -1;
        $description = "";
       // writeIntoparserLogFile(
       //     "Line -1: argument_list : <empty>\n"
       // );
       // writeIntoparserLogFile("\n");
      }
    ;

arguments returns [std::vector<std::tuple<std::string, std::string, int>> args, int line_no]
    : a=arguments c=COMMA l=logic_expression {
        $args = $a.args;
        $args.push_back(std::make_tuple($l.type, $l.description, $l.line_no));
        $line_no = $l.line_no;

        std::string desc = "";
        for (size_t i = 0; i < $args.size(); ++i) {
            if (i > 0) desc += ",";
            desc += std::get<1>($args[i]);
        }
        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": arguments : arguments COMMA logic_expression\n"
        );
        writeIntoparserLogFile(desc + "\n");
      }
    | l=logic_expression {
        $args.clear();
        $args.push_back(std::make_tuple($l.type, $l.description, $l.line_no));
        $line_no = $l.line_no;

        writeIntoparserLogFile(
            "Line " + std::to_string($line_no) + ": arguments : logic_expression\n"
        );
        writeIntoparserLogFile($l.description + "\n");
      }
    ;

declaration_error returns [std::string error_type, int line_no]
    :a=ADDOP                                  { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | m=MULOP                                  { $error_type = $m->getText(); $line_no = $m->getLine(); }
    | r=RPAREN                                 { $error_type = $r->getText(); $line_no = $r->getLine(); }
    | lc=LCURL                                 { $error_type = $lc->getText(); $line_no = $lc->getLine(); }
    | rc=RCURL                                 { $error_type = $rc->getText(); $line_no = $rc->getLine(); }
    | rt=RTHIRD                                { $error_type = $rt->getText(); $line_no = $rt->getLine(); }
    | ts=type_specifier                        { $error_type = $ts.type; $line_no = $ts.line_no; }
    | de=declaration_error a=ADDOP             { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error m=MULOP             { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error r=RPAREN            { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error lc=LCURL            { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error rc=RCURL            { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error rt=RTHIRD           { $error_type = $de.error_type; $line_no = $de.line_no; }
    | de=declaration_error ts=type_specifier   { $error_type = $de.error_type; $line_no = $de.line_no; }

    ;

type_error returns [std::string error_type, int line_no]
    : te=type_error a=ADDOP             { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error m=MULOP             { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error lc=LCURL            { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error rc=RCURL            { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error lt=LTHIRD           { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error rt=RTHIRD           { $error_type = $te.error_type; $line_no = $te.line_no; }
    | te=type_error ts=type_specifier   { $error_type = $te.error_type; $line_no = $te.line_no; }
    | a=ADDOP                           { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | m=MULOP                           { $error_type = $m->getText(); $line_no = $m->getLine(); }
    | lc=LCURL                          { $error_type = $lc->getText(); $line_no = $lc->getLine(); }
    | rc=RCURL                          { $error_type = $rc->getText(); $line_no = $rc->getLine(); }
    | lt=LTHIRD                         { $error_type = $lt->getText(); $line_no = $lt->getLine(); }
    | rt=RTHIRD                         { $error_type = $rt->getText(); $line_no = $rt->getLine(); }
    | ts=type_specifier                 { $error_type = $ts.type; $line_no = $ts.line_no; }
    ;


simple_expression_error_symbol
    returns [std::string error_type, int line_no]
    : se=simple_expression_error_symbol a=ASSIGNOP
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=MULOP
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=COMMA
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=SEMICOLON
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=RPAREN
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=RTHIRD
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | se=simple_expression_error_symbol a=RCURL
        { $error_type = $se.error_type; $line_no = $a->getLine(); }
    | a=ASSIGNOP    { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=MULOP       { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=COMMA       { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=SEMICOLON   { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=RPAREN      { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=RTHIRD      { $error_type = $a->getText(); $line_no = $a->getLine(); }
    | a=RCURL       { $error_type = $a->getText(); $line_no = $a->getLine(); }
    ;


