/*
 * Práctica de Bison — Procesadores de Lenguajes 2026-27
 * Parser.y: traductor de Mini-REXX a la máquina de pila abstracta.
 * Autor : Jairo Sanchez Gonzalez
 * Fecha : 30/11/2026
 *
 * Compilación:
 *     bison -yd -v Parser.y
 *     flex lexer.l
 *     gcc y.tab.c lex.yy.c -o traductor
 */

%{
#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin;
extern int yylineno;      /* línea actual, la mantiene el léxico */
int yylex(void);
void yyerror(const char *s);

int etiq = 0;             /* contador global de etiquetas LBLn */
int errores = 0;          /* nº de errores detectados (para el código de salida) */
%}

/* Valores semánticos: números (NUM y etiquetas) y cadenas (ID, CAD, relacion) */
%union {
	int num;
	char *pal;
}

/* Tokens*/
/* Palabras reservadas */
%token PULL SAY IF ELSE THEN DO END SELECT WHEN OTHERWISE
%token WHILE UNTIL TO BY ADDING SUBTRACTING CHOOSE
/* Operadores relacionales (IGUAL sirve también para la asignación) */
%token MENORIGUAL MAYORIGUAL DISTINTO MAYOR MENOR IGUAL
/* Tokens con valor */
%token <num> NUM
%token <pal> CAD ID

/* No terminales*/
%type <num> listaSalida listaBY listaWHEN   /* contador o etiqueta / paso */
%type <pal> relacion                        /* instrucciones de comparación */

%%

/*Programa*/

programa: sentencias ;

sentencias: /* vacio */
	  | sentencias sentencia ;

sentencia: asignacion
	 | entrada
	 | salida
	 | condicional
	 | seleccion
	 | bucle ;

expresion: termino
	 | expresion '+' termino {printf("\tadd\n");}
	 | expresion '-' termino {printf("\tsub\n");} ;

termino: factor
       | termino '*' factor {printf("\tmul\n");}
       | termino '/' factor {printf("\tdiv\n");} ;


factor: atomo
      | '-' {printf("\tmete 0\n");} atomo {printf("\tsub\n");}
      | '+' atomo ;

atomo: NUM {printf("\tmete %d\n", $1);}
     | ID  {printf("\tvalord %s\n", $1); free($1);}
     | '(' expresion ')'
     | elegir ;


elegir: CHOOSE '(' condicion ','
		{ $<num>$ = etiq++; printf("\tsifalsovea LBL%d\n", $<num>$); }
	expresion ','
		{ $<num>$ = etiq++;
		  printf("\tvea LBL%d\n", $<num>$);
		  printf("LBL%d:\n", $<num>5); }
	expresion ')'
		{ printf("LBL%d:\n", $<num>8); } ;
/* Asignacion */
asignacion: ID IGUAL {printf("\tvalori %s\n", $1);} expresion
		{ printf("\tasigna\n"); free($1); } ;

entrada: PULL ID {printf("\tlee %s\n", $2); free($2);} ;

salida: SAY listaSalida {printf("\tprint %d\n", $2);} ;

listaSalida: elementoSalida                 {$$ = 1;}
	   | listaSalida ',' elementoSalida {$$ = $1 + 1;} ;

elementoSalida: CAD {printf("\tmetecad %s\n", $1); free($1);}
	      | expresion ;

relacion: MAYOR      {$$ = "esmayor";}
	| MENOR      {$$ = "esmenor";}
	| IGUAL      {$$ = "esigual";}
	| DISTINTO   {$$ = "esigual\nnot";}
	| MENORIGUAL {$$ = "esmayor\nnot";}
	| MAYORIGUAL {$$ = "esmenor\nnot";} ;

/* Condicional*/
condicion: expresion
	 | expresion relacion expresion {printf("\t%s\n", $2);} ;

/* Bloque delimitado: DO sentencias END (se usa en IF, WHEN y OTHERWISE) */
bloque: DO sentencias END ;


condicional: IF condicion THEN
		{ $<num>$ = etiq++; printf("\tsifalsovea LBL%d\n", $<num>$); }
	     bloque
		{ $<num>$ = etiq++;
		  printf("\tvea LBL%d\n", $<num>$);
		  printf("LBL%d:\n", $<num>4); }
	     bloqueElse
		{ printf("LBL%d:\n", $<num>6); } ;

bloqueElse: /* vacio */
	  | ELSE bloque ;

seleccion: SELECT {$<num>$ = etiq++;} listaWHEN listaOTHERWISE END
		{ printf("LBL%d:\n", $<num>2); } ;

listaWHEN: clausulaWHEN           {$$ = $<num>0;}
	 | listaWHEN clausulaWHEN {$$ = $1;} ;

/* Posiciones: WHEN=1 condicion=2 THEN=3 accion=4 bloque=5 */
clausulaWHEN: WHEN condicion THEN
		{ $<num>$ = etiq++; printf("\tsifalsovea LBL%d\n", $<num>$); }
	      bloque
		{ printf("\tvea LBL%d\n", $<num>0);   /* salir del SELECT */
		  printf("LBL%d:\n", $<num>4); } ;  /* siguiente WHEN   */

listaOTHERWISE: /* vacio */
	      | OTHERWISE bloque ;

/* Bucles*/

bucle: bucleWHILE
     | bucleUNTIL
     | bucleContador ;

bucleWHILE: DO WHILE
		{ $<num>$ = etiq++; printf("LBL%d:\n", $<num>$); }
	    condicion
		{ $<num>$ = etiq++; printf("\tsifalsovea LBL%d\n", $<num>$); }
	    sentencias END
		{ printf("\tvea LBL%d\n", $<num>3);
		  printf("LBL%d:\n", $<num>5); } ;

bucleUNTIL: DO UNTIL
		{ $<num>$ = etiq; etiq = etiq + 3;
		  printf("\tvea LBL%d\n", $<num>$ + 1);
		  printf("LBL%d:\n", $<num>$); }
	    condicion
		{ printf("\tsiciertovea LBL%d\n", $<num>3 + 2);
		  printf("LBL%d:\n", $<num>3 + 1); }
	    sentencias END
		{ printf("\tvea LBL%d\n", $<num>3);
		  printf("LBL%d:\n", $<num>3 + 2); } ;

bucleContador: DO ID IGUAL
		{ printf("\tvalori %s\n", $2); }
	       expresion
		{ printf("\tasigna\n");
		  $<num>$ = etiq++;
		  printf("LBL%d:\n", $<num>$);
		  printf("\tvalord %s\n", $2); }
	       TO expresion listaBY
		{ $<num>$ = etiq++;
		  if ($9 > 0) printf("\tesmayor\n");
		  else        printf("\tesmenor\n");
		  printf("\tnot\n");
		  printf("\tsifalsovea LBL%d\n", $<num>$); }
	       sentencias END
		{ printf("\tvalori %s\n", $2);
		  printf("\tvalord %s\n", $2);
		  if ($9 > 0) { printf("\tmete %d\n",  $9); printf("\tadd\n"); }
		  else        { printf("\tmete %d\n", -$9); printf("\tsub\n"); }
		  printf("\tasigna\n");
		  printf("\tvea LBL%d\n", $<num>6);
		  printf("LBL%d:\n", $<num>10);
		  free($2); } ;

listaBY: /* vacio */      {$$ = 1;}
       | BY NUM
		{ if ($2 == 0) { yyerror("el paso de BY no puede ser 0"); YYABORT; }
		  $$ = $2; }
       | BY ADDING NUM
		{ if ($3 == 0) { yyerror("el paso de BY no puede ser 0"); YYABORT; }
		  $$ = $3; }
       | BY SUBTRACTING NUM
		{ if ($3 == 0) { yyerror("el paso de BY no puede ser 0"); YYABORT; }
		  $$ = -$3; } ;

%%

/* Muestra el error junto con la línea en la que se ha detectado. */
void yyerror(const char *s) {
	errores++;
	fprintf(stderr, "Error en linea %d: %s\n", yylineno, s);
}

int main(int argc, char *argv[]) {
	/* Si se pasa un fichero se lee de él; si no, de la entrada estándar. */
	if (argc > 1) {
		yyin = fopen(argv[1], "r");
		if (yyin == NULL) {
			perror(argv[1]);
			return 1;
		}
	}
	int res = yyparse();
	if (argc > 1) fclose(yyin);
	/* Devuelve distinto de 0 si ha habido cualquier error. */
	return (res != 0 || errores > 0) ? 1 : 0;
}
