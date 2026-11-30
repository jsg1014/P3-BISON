/*
 * Práctica de Bison — Procesadores de Lenguajes 2026-27
 * lexer.l: analizador léxico de Mini-REXX. Reconoce palabras reservadas,
 *          números (NUM), identificadores (ID), cadenas (CAD), operadores
 *          y comentarios, e ignora los espacios, saltos de línea y ';'.
 * Autor : Jairo Sanchez Gonzalez
 * Fecha : 30/11/2026
 * Compilación:  flex lexer.l
 */

%{
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "y.tab.h"      /* códigos de los tokens y yylval, generados por Bison */
%}

/* caseless : las palabras reservadas se reconocen en mayúsculas o minúsculas.
 * noyywrap : no hace falta definir yywrap() ni enlazar con -lfl.
 * yylineno : flex lleva la cuenta de líneas (se usa en yyerror). */
%option caseless noyywrap yylineno

/* Condición de arranque exclusiva para ignorar el interior de los comentarios */
%x COMENTARIOS

%%

 /* Comentarios */
"/*"                    { BEGIN(COMENTARIOS); }
<COMENTARIOS>"*/"       { BEGIN(INITIAL); }
<COMENTARIOS>.|\n       { /* se ignora el contenido del comentario */ }
<COMENTARIOS><<EOF>>    { fprintf(stderr, "Error en linea %d: comentario sin cerrar\n", yylineno);
                          exit(1); }

 /* Palabras reservadas*/
"PULL"          { return PULL; }
"SAY"           { return SAY; }
"IF"            { return IF; }
"ELSE"          { return ELSE; }
"THEN"          { return THEN; }
"DO"            { return DO; }
"END"           { return END; }
"SELECT"        { return SELECT; }
"WHEN"          { return WHEN; }
"OTHERWISE"     { return OTHERWISE; }
"WHILE"         { return WHILE; }
"UNTIL"         { return UNTIL; }
"TO"            { return TO; }
"BY"            { return BY; }
"ADDING"        { return ADDING; }
"SUBTRACTING"   { return SUBTRACTING; }
"CHOOSE"        { return CHOOSE; }

 /* Operadores */
"<="            { return MENORIGUAL; }
">="            { return MAYORIGUAL; }
"<>"            { return DISTINTO; }
">"             { return MAYOR; }
"<"             { return MENOR; }
"="             { return IGUAL; }

 /* Números*/
[0-9]+          { yylval.num = atoi(yytext); return NUM; }

 /* Identificadores*/
[a-zA-Z_][a-zA-Z0-9_]*  { char *p;
                          yylval.pal = strdup(yytext);
                          for (p = yylval.pal; *p; p++) *p = tolower((unsigned char)*p);
                          return ID; }

 /*Cadenas */
\"[^"\n]*\"     { yylval.pal = strdup(yytext); return CAD; }
\'[^'\n]*\'     { yylval.pal = strdup(yytext); return CAD; }

 /*Separadores ignorados*/
[ \t\r\n;]      { }

 /* Cualquier otro carácter*/
.               { return yytext[0]; }

%%
