%{
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>
%}

DIGIT   [0-9]
ID      [a-zA-Z_][a-zA-Z0-9_]*

%%

"print"         { return PRINT; }
{DIGIT}+        { yylval.ival = atoi(yytext); return NUM; }
{ID}            { yylval.sval = strdup(yytext); return ID; }

"="             { return ASSIGN; }
"+"             { return PLUS; }
"-"             { return MINUS; }
"*"             { return MULT; }
"/"             { return DIV; }

"("             { return LPAREN; }
")"             { return RPAREN; }
";"             { return SEMI; }

[ \t\r]+        { /* ignore whitespace */ }
\n              { return EOL; }

.               { printf("Unknown character: %s\n", yytext); }

%%

int yywrap() { return 1; }
