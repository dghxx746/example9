///
/// @file CFG.h
/// @brief 控制流图类
///
#pragma once

#include <vector>
#include <map>
#include <set>
#include <string>

#include "BasicBlock.h"

class Function;
class Instruction;
class LabelInstruction;

///
/// @brief 控制流图：表示基本块之间的控制流关系
///
class CFG {

public:
    /// @brief 构造函数
    /// @param _func 所属函数
    CFG(Function * _func);

    /// @brief 析构函数
    ~CFG();

    /// @brief 从线性IR构建CFG
    void buildFromLinearIR();

    /// @brief 可达性分析，删除不可达基本块
    void removeUnreachableBlocks();

    /// @brief 合并单后继且单前驱的基本块
    void mergeSingleSuccessorBlocks();

    /// @brief 删除只有Label+goto的基本块
    void removeTrivialBlocks();

    /// @brief 删除只有一条Label指令的基本块
    void removeSingleLabelBlocks();

    /// @brief 删除无用Label指令
    void removeUselessLabels();

    /// @brief 执行所有优化
    void optimize();

    /// @brief 输出CFG文本
    /// @param str 输出字符串
    void toString(std::string & str);

    /// @brief 使用Graphviz输出CFG图片
    /// @param filePath 输出文件路径
    void outputGraph(const std::string & filePath);

    /// @brief 获取基本块列表
    /// @return 基本块列表引用
    std::vector<BasicBlock *> & getBlocks();

    /// @brief 获取入口基本块
    /// @return 入口基本块指针
    BasicBlock * getEntryBlock();

private:
    /// @brief 所属函数
    Function * func;

    /// @brief 基本块列表（有序）
    std::vector<BasicBlock *> blocks;

    /// @brief 入口基本块
    BasicBlock * entryBlock = nullptr;

    /// @brief Label指令到基本块的映射
    std::map<Instruction *, BasicBlock *> labelToBlock;

    /// @brief 基本块ID计数器
    int32_t nextBlockId = 0;

    /// @brief 重新编号基本块
    void renumberBlocks();

    /// @brief 重建线性IR指令序列（从基本块还原）
    void rebuildLinearIR();

    /// @brief 收集所有被引用的Label集合
    std::set<Instruction *> collectReferencedLabels();
};
