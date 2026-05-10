///
/// @file BasicBlock.h
/// @brief 基本块类
///
#pragma once

#include <vector>
#include <string>

#include "Instruction.h"

class Function;

///
/// @brief 基本块：满足以下条件的最大连续指令序列
/// 1. 控制流只能从第一个指令进入
/// 2. 除最后一条指令外，控制流不会跳转或停机
///
class BasicBlock {

public:
    /// @brief 构造函数
    /// @param _func 所属函数
    /// @param _id 基本块编号
    BasicBlock(Function * _func, int32_t _id);

    /// @brief 析构函数
    ~BasicBlock() = default;

    /// @brief 添加指令到基本块
    /// @param inst 指令
    void addInst(Instruction * inst);

    /// @brief 获取指令列表
    /// @return 指令列表引用
    std::vector<Instruction *> & getInsts();

    /// @brief 获取基本块编号
    /// @return 编号
    int32_t getId() const;

    /// @brief 获取所属函数
    /// @return 函数指针
    Function * getFunction() const;

    /// @brief 获取IR名称（用于Graphviz输出）
    /// @return 名称字符串
    std::string getIRName() const;

    /// @brief 添加前驱基本块
    /// @param bb 前驱
    void addPredecessor(BasicBlock * bb);

    /// @brief 添加后继基本块
    /// @param bb 后继
    void addSuccessor(BasicBlock * bb);

    /// @brief 移除前驱基本块
    /// @param bb 前驱
    void removePredecessor(BasicBlock * bb);

    /// @brief 移除后继基本块
    /// @param bb 后继
    void removeSuccessor(BasicBlock * bb);

    /// @brief 获取前驱列表
    /// @return 前驱列表引用
    std::vector<BasicBlock *> & getPredecessors();

    /// @brief 获取后继列表
    /// @return 后继列表引用
    std::vector<BasicBlock *> & getSuccessors();

    /// @brief 获取首条指令
    /// @return 指令指针，空则返回nullptr
    Instruction * getFirstInst();

    /// @brief 获取最后一条指令
    /// @return 指令指针，空则返回nullptr
    Instruction * getLastInst();

    /// @brief 是否是入口基本块
    /// @return true/false
    bool isEntry() const;

    /// @brief 设置是否是入口基本块
    /// @param e true/false
    void setEntry(bool e);

    /// @brief 基本块内指令文本输出
    /// @param str 输出字符串
    void toString(std::string & str);

    /// @brief 清空所有前驱和后继关系
    void clearEdges();

private:
    /// @brief 所属函数
    Function * func;

    /// @brief 基本块编号
    int32_t id;

    /// @brief 指令列表
    std::vector<Instruction *> insts;

    /// @brief 前驱基本块列表
    std::vector<BasicBlock *> predecessors;

    /// @brief 后继基本块列表
    std::vector<BasicBlock *> successors;

    /// @brief 是否是入口基本块
    bool entryBlock = false;
};
