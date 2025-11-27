%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern FILE *yyin;

void yyerror(const char *s);

typedef struct Sym {
    char* name;
    int value;
} Sym;

Sym symTable[100];
int symCount = 0;

int getValue(char* name) {
    for (int i = 0; i < symCount; i++)
        if (strcmp(symTable[i].name, name) == 0)
            return symTable[i].value;
    printf("Undefined variable: %s\n", name);
    return 0;
}

void setValue(char* name, int val) {
    for (int i = 0; i < symCount; i++) {
        if (strcmp(symTable[i].name, name) == 0) {
            symTable[i].value = val;
            return;
        }
    }
    symTable[symCount].name = strdup(name);
    symTable[symCount].value = val;
    symCount++;
}
%}

%union {
    int ival;
    char* sval;
}

%token PRINT
%token <ival> NUM
%token <sval> ID
%token ASSIGN PLUS MINUS MULT DIV LPAREN RPAREN SEMI EOL

%type <ival> expr

%%

program:
      program statement
    | program EOL
    | /* empty */
    ;

statement:
      ID ASSIGN expr SEMI
        {
            setValue($1, $3);
            printf("%s = %d\n", $1, $3);
        }
    | PRINT expr SEMI
        {
            printf("Output: %d\n", $2);
        }
    | EOL
        {
            /* ignore empty line */
        }
    ;

expr:
      NUM
        { $$ = $1; }
    | ID
        { $$ = getValue($1); }
    | expr PLUS expr
        { $$ = $1 + $3; }
    | expr MINUS expr
        { $$ = $1 - $3; }
    | expr MULT expr
        { $$ = $1 * $3; }
    | expr DIV expr
        {
            if ($3 == 0) { printf("Divide by zero error\n"); $$ = 0; }
            else $$ = $1 / $3;
        }
    | LPAREN expr RPAREN
        { $$ = $2; }
    ;

%%

void yyerror(const char *s) {
    printf("Error: %s\n", s);
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        printf("Usage: %s input.txt\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        printf("Cannot open file: %s\n", argv[1]);
        return 1;
    }

    yyparse();
    fclose(yyin);
    return 0;
}
