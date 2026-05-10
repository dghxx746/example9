///
/// @file IRGenerator.h
/// @brief AST遍历产生线性IR的头文件
/// @author zenglj (zenglj@live.com)
/// @version 1.2
/// @date 2024-11-29
///
/// @copyright Copyright (c) 2024
///
/// @par 修改日志:
/// <table>
/// <tr><th>Date       <th>Version <th>Author  <th>Description
/// <tr><td>2024-09-29 <td>1.0     <td>zenglj  <td>新建
/// <tr><td>2024-11-23 <td>1.1     <td>zenglj  <td>表达式版增强
/// <tr><td>2024-11-29 <td>1.2     <td>zenglj  <td>控制流与布尔表达式增强
/// </table>
///
#pragma once

#include <unordered_map>
#include <stack>

#include "AST.h"
#include "Module.h"

class LabelInstruction;

/// @brief AST遍历产生线性IR类
class IRGenerator {

public:
	/// @brief 构造函数
	/// @param root
	/// @param _module
	IRGenerator(ast_node * root, Module * _module);

	/// @brief 析构函数
	~IRGenerator() = default;

	/// @brief 运行产生IR
	bool run();

protected:
	/* 原有handler */
	bool ir_compile_unit(ast_node * node);
	bool ir_mul(ast_node * node);
	bool ir_div(ast_node * node);
	bool ir_mod(ast_node * node);
	bool ir_neg(ast_node * node);
	bool ir_function_define(ast_node * node);
	bool ir_function_formal_params(ast_node * node);
	bool ir_function_call(ast_node * node);
	bool ir_block(ast_node * node);
	bool ir_add(ast_node * node);
	bool ir_sub(ast_node * node);
	bool ir_assign(ast_node * node);
	bool ir_return(ast_node * node);
	bool ir_leaf_node_type(ast_node * node);
	bool ir_leaf_node_var_id(ast_node * node);
	bool ir_leaf_node_uint(ast_node * node);
	bool ir_leaf_node_float(ast_node * node);
	bool ir_declare_statment(ast_node * node);
	bool ir_variable_declare(ast_node * node);
	bool ir_default(ast_node * node);

	/* 关系运算符 */
	bool ir_eq(ast_node * node);
	bool ir_ne(ast_node * node);
	bool ir_lt(ast_node * node);
	bool ir_gt(ast_node * node);
	bool ir_le(ast_node * node);
	bool ir_ge(ast_node * node);

	/* 逻辑运算符（短路求值） */
	bool ir_land(ast_node * node);
	bool ir_lor(ast_node * node);
	bool ir_lnot(ast_node * node);

	/* 控制流 */
	bool ir_if(ast_node * node);
	bool ir_while(ast_node * node);
	bool ir_for(ast_node * node);
	bool ir_break(ast_node * node);
	bool ir_continue(ast_node * node);

	/* 自增自减 */
	bool ir_inc(ast_node * node);
	bool ir_dec(ast_node * node);

	/* 数组 */
	bool ir_array_dims(ast_node * node);
	bool ir_array_access(ast_node * node);

	/// @brief 计算数组元素地址（不含load），返回地址Value，指令加入blockInsts
	Value * computeArrayAddr(ast_node * accessNode, InterCode & blockInsts);

	/// @brief 根据AST的节点运算符查找对应的翻译函数并执行翻译动作
	/// @param node AST节点
	/// @return 成功返回node节点，否则返回nullptr
	ast_node * ir_visit_ast_node(ast_node * node);

	/// @brief 关系/逻辑表达式产生结果值后，若设置了真假出口标签则发射条件分支
	void emitCondBranch(ast_node * node);

	/// @brief 创建一个新的标签指令
	LabelInstruction * newLabel();

	/// @brief AST的节点操作函数
	typedef bool (IRGenerator::*ast2ir_handler_t)(ast_node *);

	/// @brief AST节点运算符与动作函数关联的映射表
	std::unordered_map<ast_operator_type, ast2ir_handler_t> ast2ir_handlers;

private:
	/// @brief 抽象语法树的根
	ast_node * root;

	/// @brief 符号表:模块
	Module * module;

	/// @brief 标签编号计数器
	int32_t nextLabelId = 0;

	/// @brief break 目标标签栈
	std::stack<LabelInstruction *> breakLabelStack;

	/// @brief continue 目标标签栈
	std::stack<LabelInstruction *> continueLabelStack;
};
