%{
/* 这里声明语义动作符程序所需要的函数原型或者变量原型或定义等 */
/* 主要包含头文件，extern的全局变量，定义的全局变量等 */

#include <cstdio>
#include <cstdint>
#include <cstring>

// 此文件定义了文法中终结符的类别
#include "BisonParser.h"

// 对于整数或浮点数，词法识别无符号数，对于负数，识别为求负运算符与无符号数，请注意。
%}

/* 使它不要添加默认的规则,这样输入无法被给定的规则完全匹配时，词法分析器可以报告一个错误 */
%option nodefault

/* 产生yywrap函数 */
%option noyywrap

/* flex 生成的扫描器用全局变量yylineno 维护着输入文件的当前行编号 */
%option yylineno

/* 区分大小写 */
%option case-sensitive

/* yytext的类型为指针类型，即char * */
%option pointer

/* 生成可重用的扫描器API，这些API用于多线程环境 */
/* %option reentrant */

/* 不进行命令行交互，只能分析文件 */
%option never-interactive

/* 辅助定义式或者宏，后面使用时带上大括号 */

/* 正规式定义 */
%%

"("         { return T_L_PAREN; }
")"         { return T_R_PAREN; }
"{"         { return T_L_BRACE; }
"}"         { return T_R_BRACE; }
"["         { return T_L_BRACKET; }
"]"         { return T_R_BRACKET; }

";"         { return T_SEMICOLON; }
","         { return T_COMMA; }

"<="        { return T_LE; }
">="        { return T_GE; }
"=="        { return T_EQ; }
"!="        { return T_NE; }
"&&"        { return T_LAND; }
"||"        { return T_LOR; }
"++"        { return T_INC; }
"--"        { return T_DEC; }

"<"         { return T_LT; }
">"         { return T_GT; }
"!"         { return T_LNOT; }

"="         { return T_ASSIGN; }
"+"         { return T_ADD; }
"-"         { return T_SUB; }
"*"         { return T_MUL; }
"/"         { return T_DIV; }
"%"         { return T_MOD; }

0[xX][0-9a-fA-F]+ {
    yylval.integer_num.val = (uint32_t)strtoul(yytext, NULL, 16);
    yylval.integer_num.lineno = yylineno;
    return T_DIGIT;
}

0[0-7]+ {
    yylval.integer_num.val = (uint32_t)strtoul(yytext, NULL, 8);
    yylval.integer_num.lineno = yylineno;
    return T_DIGIT;
}

"0"|[1-9][0-9]* {
    yylval.integer_num.val = (uint32_t)strtol(yytext, (char **)NULL, 10);
    yylval.integer_num.lineno = yylineno;
    return T_DIGIT;
}

"int"       {
    yylval.type.type = BasicType::TYPE_INT;
    yylval.type.lineno = yylineno;
    return T_INT;
}

"void"      {
    yylval.type.type = BasicType::TYPE_VOID;
    yylval.type.lineno = yylineno;
    return T_VOID;
}

"return"    { return T_RETURN; }
"if"        { return T_IF; }
"else"      { return T_ELSE; }
"while"     { return T_WHILE; }
"for"       { return T_FOR; }
"break"     { return T_BREAK; }
"continue"  { return T_CONTINUE; }

[a-zA-Z_]+[0-9a-zA-Z_]* {
    yylval.var_id.id = strdup(yytext);
    yylval.var_id.lineno = yylineno;
    return T_ID;
}

"//".*       {
    /* 单行注释，忽略 */
    ;
}

"/*"([^*]|\*+[^/*])*"*/"   {
    /* 多行注释，忽略 */
    ;
}

[\t\040]+   {
    /* 空白符号忽略 */
    ;
}

[\r\n]+     {
    /* 空白行忽略 */
    ;
}

.           {
    printf("Line %d: Invalid char %s\n", yylineno, yytext);
    return 257;
}
%%
