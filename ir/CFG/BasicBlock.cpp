///
/// @file BasicBlock.cpp
/// @brief 基本块类实现
///

#include <algorithm>

#include "BasicBlock.h"
#include "Function.h"
#include "IRConstant.h"

/// @brief 构造函数
/// @param _func 所属函数
/// @param _id 基本块编号
BasicBlock::BasicBlock(Function * _func, int32_t _id)
    : func(_func), id(_id), entryBlock(false)
{}

/// @brief 添加指令到基本块
/// @param inst 指令
void BasicBlock::addInst(Instruction * inst)
{
    insts.push_back(inst);
}

/// @brief 获取指令列表
/// @return 指令列表引用
std::vector<Instruction *> & BasicBlock::getInsts()
{
    return insts;
}

/// @brief 获取基本块编号
/// @return 编号
int32_t BasicBlock::getId() const
{
    return id;
}

/// @brief 获取所属函数
/// @return 函数指针
Function * BasicBlock::getFunction() const
{
    return func;
}

/// @brief 获取IR名称
/// @return 名称字符串
std::string BasicBlock::getIRName() const
{
    return "BB" + std::to_string(id);
}

/// @brief 添加前驱基本块
/// @param bb 前驱
void BasicBlock::addPredecessor(BasicBlock * bb)
{
    if (std::find(predecessors.begin(), predecessors.end(), bb) == predecessors.end()) {
        predecessors.push_back(bb);
    }
}

/// @brief 添加后继基本块
/// @param bb 后继
void BasicBlock::addSuccessor(BasicBlock * bb)
{
    if (std::find(successors.begin(), successors.end(), bb) == successors.end()) {
        successors.push_back(bb);
    }
}

/// @brief 移除前驱基本块
/// @param bb 前驱
void BasicBlock::removePredecessor(BasicBlock * bb)
{
    predecessors.erase(
        std::remove(predecessors.begin(), predecessors.end(), bb),
        predecessors.end());
}

/// @brief 移除后继基本块
/// @param bb 后继
void BasicBlock::removeSuccessor(BasicBlock * bb)
{
    successors.erase(
        std::remove(successors.begin(), successors.end(), bb),
        successors.end());
}

/// @brief 获取前驱列表
/// @return 前驱列表引用
std::vector<BasicBlock *> & BasicBlock::getPredecessors()
{
    return predecessors;
}

/// @brief 获取后继列表
/// @return 后继列表引用
std::vector<BasicBlock *> & BasicBlock::getSuccessors()
{
    return successors;
}

/// @brief 获取首条指令
/// @return 指令指针
Instruction * BasicBlock::getFirstInst()
{
    return insts.empty() ? nullptr : insts.front();
}

/// @brief 获取最后一条指令
/// @return 指令指针
Instruction * BasicBlock::getLastInst()
{
    return insts.empty() ? nullptr : insts.back();
}

/// @brief 是否是入口基本块
/// @return true/false
bool BasicBlock::isEntry() const
{
    return entryBlock;
}

/// @brief 设置是否是入口基本块
/// @param e true/false
void BasicBlock::setEntry(bool e)
{
    entryBlock = e;
}

/// @brief 基本块内指令文本输出
/// @param str 输出字符串
void BasicBlock::toString(std::string & str)
{
    str = getIRName() + ":";
    for (auto inst : insts) {
        std::string instStr;
        inst->toString(instStr);
        if (!instStr.empty()) {
            str += "\n\t" + instStr;
        }
    }
}

/// @brief 清空所有前驱和后继关系
void BasicBlock::clearEdges()
{
    // 从后继的前驱列表中移除自己
    for (auto succ : successors) {
        succ->removePredecessor(this);
    }
    // 从前驱的后继列表中移除自己
    for (auto pred : predecessors) {
        pred->removeSuccessor(this);
    }
    predecessors.clear();
    successors.clear();
}
