%{
#include <cstdio>
#include <cstring>

#include "FlexLexer.h"
#include "BisonParser.h"
#include "AST.h"
#include "IntegerType.h"
#include "ArrayType.h"

void yyerror(char * msg);

static ast_node * ast_root;

ast_node * get_ast_root()
{
	return ast_root;
}
%}

%union {
    class ast_node * node;
    struct digit_int_attr integer_num;
    struct digit_real_attr float_num;
    struct var_id_attr var_id;
    struct type_attr type;
    int op_class;
}

%start  CompileUnit

%token <integer_num> T_DIGIT
%token <var_id> T_ID
%token <type> T_INT
%token T_RETURN
%token <type> T_VOID
%token T_SEMICOLON T_L_PAREN T_R_PAREN T_L_BRACE T_R_BRACE
%token T_L_BRACKET T_R_BRACKET
%token T_COMMA
%token T_ASSIGN T_SUB T_ADD T_MUL T_DIV T_MOD

/* 关系运算符 */
%token T_LT T_GT T_LE T_GE T_EQ T_NE

/* 逻辑运算符 */
%token T_LAND T_LOR T_LNOT

/* 控制流关键字 */
%token T_IF T_ELSE T_WHILE T_FOR T_BREAK T_CONTINUE

/* 自增自减 */
%token T_INC T_DEC

/* 优先级从低到高 */
%left T_LOR
%left T_LAND
%left T_EQ T_NE
%left T_LT T_GT T_LE T_GE
%left T_ADD T_SUB
%left T_MUL T_DIV T_MOD
%right UNARY_MINUS T_LNOT

%type <node> CompileUnit FuncDef Block BlockItemList BlockItem Statement Expr LVal FormalParamList
%type <node> VarDecl VarDeclExpr VarDef
%type <node> LorExp LandExp EqExp RelExp AddExp MulExp UnaryExp PrimaryExp RealParamList
%type <node> PostfixExp ForInit ForCond ForStep
%type <node> DimList SubscriptList ParamDimList
%type <type> BasicType

%%

CompileUnit : FuncDef {
			$$ = ast_node::New(ast_operator_type::AST_OP_COMPILE_UNIT, $1);
			ast_root = $$;
		}
	| VarDecl {
			$$ = ast_node::New(ast_operator_type::AST_OP_COMPILE_UNIT, $1);
			ast_root = $$;
		}
	| CompileUnit FuncDef {
			$$ = $1->insert_son_node($2);
		}
	| CompileUnit VarDecl {
			$$ = $1->insert_son_node($2);
		}
	;

FuncDef : BasicType T_ID T_L_PAREN T_R_PAREN Block  {
			type_attr funcReturnType = $1;
			var_id_attr funcId = $2;
			ast_node * blockNode = $5;
			ast_node * formalParamsNode = nullptr;
			$$ = ast_node::create_func_def(funcReturnType, funcId, blockNode, formalParamsNode);
		}
	| BasicType T_ID T_L_PAREN FormalParamList T_R_PAREN Block {
			type_attr funcReturnType = $1;
			var_id_attr funcId = $2;
			ast_node * formalParamsNode = $4;
			ast_node * blockNode = $6;
			$$ = ast_node::create_func_def(funcReturnType, funcId, blockNode, formalParamsNode);
		}
	;

Block : T_L_BRACE T_R_BRACE {
			$$ = ast_node::New(ast_operator_type::AST_OP_BLOCK);
		}
	| T_L_BRACE BlockItemList T_R_BRACE {
			$$ = $2;
		}
	;

BlockItemList : BlockItem {
			$$ = ast_node::New(ast_operator_type::AST_OP_BLOCK, $1);
		}
	| BlockItemList BlockItem {
			$$ = $1->insert_son_node($2);
		}
	;

BlockItem : Statement  {
			$$ = $1;
		}
	| VarDecl {
			$$ = $1;
		}
	;

VarDecl : VarDeclExpr T_SEMICOLON {
			$$ = $1;
		}
	;

VarDeclExpr: BasicType VarDef {
			ast_node * type_node = ast_node::create_type_node($1);
			ast_node * decl_node = ast_node::New(ast_operator_type::AST_OP_VAR_DECL, type_node, $2);
			decl_node->type = type_node->type;
			$$ = ast_node::create_var_decl_stmt_node(decl_node);
		}
	| VarDeclExpr T_COMMA VarDef {
			ast_node * type_node = ast_node::New($1->sons[0]->sons[0]->type);
			ast_node * decl_node = ast_node::New(ast_operator_type::AST_OP_VAR_DECL, type_node, $3);
			decl_node->type = type_node->type;
			$$ = $1->insert_son_node(decl_node);
		}
	;

VarDef : T_ID {
			$$ = ast_node::New(var_id_attr{$1.id, $1.lineno});
			free($1.id);
		}
	| T_ID T_ASSIGN Expr {
			ast_node * idNode = ast_node::New(var_id_attr{$1.id, $1.lineno});
			free($1.id);
			$$ = ast_node::New(ast_operator_type::AST_OP_ASSIGN, idNode, $3);
		}
	| T_ID DimList {
			ast_node * idNode = ast_node::New(var_id_attr{$1.id, $1.lineno});
			free($1.id);
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_DIMS, idNode);
			for (auto dim : $2->sons) {
				$$->insert_son_node(dim);
			}
			$2->sons.clear();
			ast_node::Delete($2);
		}
	;

DimList : T_L_BRACKET Expr T_R_BRACKET {
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_DIMS, $2);
		}
	| DimList T_L_BRACKET Expr T_R_BRACKET {
			$$ = $1->insert_son_node($3);
		}
	;

BasicType: T_INT {
			$$ = $1;
		}
	| T_VOID {
			$$ = $1;
		}
	;

Statement : T_RETURN Expr T_SEMICOLON {
			$$ = ast_node::New(ast_operator_type::AST_OP_RETURN, $2);
		}
	| LVal T_ASSIGN Expr T_SEMICOLON {
			$$ = ast_node::New(ast_operator_type::AST_OP_ASSIGN, $1, $3);
		}
	| Block {
			$$ = $1;
		}
	| Expr T_SEMICOLON {
			$$ = $1;
		}
	| T_SEMICOLON {
			$$ = nullptr;
		}
	/* if 语句（无 else） */
	| T_IF T_L_PAREN Expr T_R_PAREN Statement {
			ast_node * cond = $3;
			ast_node * trueStmt = $5;
			if (!trueStmt) {
				trueStmt = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			}
			ast_node * falseStmt = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			ast_node * ifNode = ast_node::New(ast_operator_type::AST_OP_IF);
			ifNode->insert_son_node(cond);
			ifNode->insert_son_node(trueStmt);
			ifNode->insert_son_node(falseStmt);
			$$ = ifNode;
		}
	/* if-else 语句 */
	| T_IF T_L_PAREN Expr T_R_PAREN Statement T_ELSE Statement {
			ast_node * cond = $3;
			ast_node * trueStmt = $5;
			if (!trueStmt) {
				trueStmt = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			}
			ast_node * falseStmt = $7;
			if (!falseStmt) {
				falseStmt = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			}
			ast_node * ifNode = ast_node::New(ast_operator_type::AST_OP_IF);
			ifNode->insert_son_node(cond);
			ifNode->insert_son_node(trueStmt);
			ifNode->insert_son_node(falseStmt);
			$$ = ifNode;
		}
	/* while 语句 */
	| T_WHILE T_L_PAREN Expr T_R_PAREN Statement {
			ast_node * body = $5;
			if (!body) {
				body = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			}
			ast_node * whileNode = ast_node::New(ast_operator_type::AST_OP_WHILE);
			whileNode->insert_son_node($3);
			whileNode->insert_son_node(body);
			$$ = whileNode;
		}
	/* break 语句 */
	| T_BREAK T_SEMICOLON {
			$$ = ast_node::New(ast_operator_type::AST_OP_BREAK);
		}
	/* continue 语句 */
	| T_CONTINUE T_SEMICOLON {
			$$ = ast_node::New(ast_operator_type::AST_OP_CONTINUE);
		}
	/* for 语句 */
	| T_FOR T_L_PAREN ForInit T_SEMICOLON ForCond T_SEMICOLON ForStep T_R_PAREN Statement {
			ast_node * body = $9;
			if (!body) {
				body = ast_node::New(ast_operator_type::AST_OP_BLOCK);
			}
			// For: init/cond/step may be null; insert manually to preserve positions
			ast_node * forNode = new ast_node(ast_operator_type::AST_OP_FOR);
			forNode->sons.push_back($3 ? $3 : ast_node::New(ast_operator_type::AST_OP_BLOCK));
			forNode->sons.push_back($5); /* cond may be null */
			forNode->sons.push_back($7 ? $7 : ast_node::New(ast_operator_type::AST_OP_BLOCK));
			forNode->sons.push_back(body);
			$$ = forNode;
		}
	;

/* 表达式层次：从低到高 LorExp -> LandExp -> EqExp -> RelExp -> AddExp -> MulExp -> UnaryExp -> PrimaryExp */
Expr : LorExp {
			$$ = $1;
		}
	;

LorExp : LandExp {
			$$ = $1;
		}
	| LorExp T_LOR LandExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_LOR, $1, $3);
		}
	;

LandExp : EqExp {
			$$ = $1;
		}
	| LandExp T_LAND EqExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_LAND, $1, $3);
		}
	;

EqExp : RelExp {
			$$ = $1;
		}
	| EqExp T_EQ RelExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_EQ, $1, $3);
		}
	| EqExp T_NE RelExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_NE, $1, $3);
		}
	;

RelExp : AddExp {
			$$ = $1;
		}
	| RelExp T_LT AddExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_LT, $1, $3);
		}
	| RelExp T_GT AddExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_GT, $1, $3);
		}
	| RelExp T_LE AddExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_LE, $1, $3);
		}
	| RelExp T_GE AddExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_GE, $1, $3);
		}
	;

AddExp : MulExp {
			$$ = $1;
		}
	| AddExp T_ADD MulExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_ADD, $1, $3);
		}
	| AddExp T_SUB MulExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_SUB, $1, $3);
		}
	;

MulExp : UnaryExp {
			$$ = $1;
		}
	| MulExp T_MUL UnaryExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_MUL, $1, $3);
		}
	| MulExp T_DIV UnaryExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_DIV, $1, $3);
		}
	| MulExp T_MOD UnaryExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_MOD, $1, $3);
		}
	;

UnaryExp : PostfixExp {
			$$ = $1;
		}
	| T_ID T_L_PAREN T_R_PAREN {
			ast_node * name_node = ast_node::New(std::string($1.id), $1.lineno);
			free($1.id);
			ast_node * paramListNode = nullptr;
			$$ = ast_node::create_func_call(name_node, paramListNode);
		}
	| T_ID T_L_PAREN RealParamList T_R_PAREN {
			ast_node * name_node = ast_node::New(std::string($1.id), $1.lineno);
			free($1.id);
			ast_node * paramListNode = $3;
			$$ = ast_node::create_func_call(name_node, paramListNode);
		}
	| T_ADD UnaryExp %prec UNARY_MINUS {
			$$ = $2;
		}
	| T_SUB UnaryExp %prec UNARY_MINUS {
			$$ = ast_node::New(ast_operator_type::AST_OP_NEG, $2);
		}
	| T_LNOT UnaryExp {
			$$ = ast_node::New(ast_operator_type::AST_OP_LNOT, $2);
		}
	;

	PostfixExp : PrimaryExp {
			$$ = $1;
		}
	| LVal T_INC {
			$$ = ast_node::New(ast_operator_type::AST_OP_INC, $1);
		}
	| LVal T_DEC {
			$$ = ast_node::New(ast_operator_type::AST_OP_DEC, $1);
		}
	;

PrimaryExp :  T_L_PAREN Expr T_R_PAREN {
			$$ = $2;
		}
	| T_DIGIT {
			$$ = ast_node::New($1);
		}
	| LVal  {
			$$ = $1;
		}
	;

RealParamList : Expr {
			$$ = ast_node::New(ast_operator_type::AST_OP_FUNC_REAL_PARAMS, $1);
		}
	| RealParamList T_COMMA Expr {
			$$ = $1->insert_son_node($3);
		}
	;

FormalParamList : BasicType T_ID {
			ast_node * paramNode = new ast_node(ast_operator_type::AST_OP_FUNC_FORMAL_PARAM);
			paramNode->type = ast_node::typeAttr2Type($1);
			paramNode->name = std::string($2.id);
			free($2.id);
			$$ = ast_node::New(ast_operator_type::AST_OP_FUNC_FORMAL_PARAMS, paramNode);
		}
	| BasicType T_ID ParamDimList {
			ast_node * paramNode = new ast_node(ast_operator_type::AST_OP_FUNC_FORMAL_PARAM);
			Type * baseType = ast_node::typeAttr2Type($1);
			Type * arrType = baseType;
			for (int i = (int)$3->sons.size() - 1; i >= 0; i--) {
				int32_t dim = 0;
				ast_node * dimNode = $3->sons[i];
				if (dimNode->node_type == ast_operator_type::AST_OP_LEAF_LITERAL_UINT) {
					dim = (int32_t)dimNode->integer_val;
				}
				arrType = (Type*)ArrayType::get(arrType, dim);
			}
			paramNode->type = arrType;
			paramNode->name = std::string($2.id);
			free($2.id);
			$$ = ast_node::New(ast_operator_type::AST_OP_FUNC_FORMAL_PARAMS, paramNode);
			ast_node::Delete($3);
		}
	| FormalParamList T_COMMA BasicType T_ID {
			ast_node * paramNode = new ast_node(ast_operator_type::AST_OP_FUNC_FORMAL_PARAM);
			paramNode->type = ast_node::typeAttr2Type($3);
			paramNode->name = std::string($4.id);
			free($4.id);
			$$ = $1->insert_son_node(paramNode);
		}
	| FormalParamList T_COMMA BasicType T_ID ParamDimList {
			ast_node * paramNode = new ast_node(ast_operator_type::AST_OP_FUNC_FORMAL_PARAM);
			Type * baseType = ast_node::typeAttr2Type($3);
			Type * arrType = baseType;
			for (int i = (int)$5->sons.size() - 1; i >= 0; i--) {
				int32_t dim = 0;
				ast_node * dimNode = $5->sons[i];
				if (dimNode->node_type == ast_operator_type::AST_OP_LEAF_LITERAL_UINT) {
					dim = (int32_t)dimNode->integer_val;
				}
				arrType = (Type*)ArrayType::get(arrType, dim);
			}
			paramNode->type = arrType;
			paramNode->name = std::string($4.id);
			free($4.id);
			$$ = $1->insert_son_node(paramNode);
			ast_node::Delete($5);
		}
	;

LVal : T_ID {
			$$ = ast_node::New($1);
			free($1.id);
		}
	| T_ID SubscriptList {
			ast_node * nameNode = ast_node::New(var_id_attr{$1.id, $1.lineno});
			free($1.id);
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_ACCESS, nameNode, $2);
		}
	;

SubscriptList : T_L_BRACKET Expr T_R_BRACKET {
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_DIMS, $2);
		}
	| SubscriptList T_L_BRACKET Expr T_R_BRACKET {
			$$ = $1->insert_son_node($3);
		}
	;

ParamDimList : T_L_BRACKET T_R_BRACKET {
			ast_node * zeroNode = new ast_node(digit_int_attr{0, 0});
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_DIMS, zeroNode);
		}
	| T_L_BRACKET Expr T_R_BRACKET {
			$$ = ast_node::New(ast_operator_type::AST_OP_ARRAY_DIMS, $2);
		}
	| ParamDimList T_L_BRACKET Expr T_R_BRACKET {
			$$ = $1->insert_son_node($3);
		}
	;

	ForInit : /* empty */ {
			$$ = nullptr;
		}
	| VarDeclExpr {
			$$ = $1;
		}
	| LVal T_ASSIGN Expr {
			$$ = ast_node::New(ast_operator_type::AST_OP_ASSIGN, $1, $3);
		}
	;

	ForCond : /* empty */ {
			$$ = nullptr;
		}
	| Expr {
			$$ = $1;
		}
	;

	ForStep : /* empty */ {
			$$ = nullptr;
		}
	| LVal T_ASSIGN Expr {
			$$ = ast_node::New(ast_operator_type::AST_OP_ASSIGN, $1, $3);
		}
	| LVal T_INC {
			$$ = ast_node::New(ast_operator_type::AST_OP_INC, $1);
		}
	| LVal T_DEC {
			$$ = ast_node::New(ast_operator_type::AST_OP_DEC, $1);
		}
	;

%%

void yyerror(char * msg)
{
    printf("Line %d: %s\n", yylineno, msg);
}
