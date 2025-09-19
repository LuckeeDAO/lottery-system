# GitHub仓库设置脚本使用说明

## 脚本概述

`设置GitHub仓库.sh` 是一个自动化脚本，用于创建和配置LuckeeDAO项目的GitHub仓库。该脚本支持两种模式：

1. **独立仓库模式**（推荐）- 处理新的抽奖系统相关项目
2. **传统项目模式** - 处理现有的LuckeeDAO项目
3. **全部模式** - 处理所有项目

## 功能特点

### ✅ **独立仓库模式**
- 创建 `luckee-dao/reward-types` - 奖品类型库
- 创建 `luckee-dao/reward-nft-contract` - 奖品NFT合约
- 创建 `luckee-dao/single-target-lottery-contract` - 单目标抽奖合约
- 创建 `luckee-dao/lottery-system` - 元仓库（包含子模块）

### ✅ **传统项目模式**
- 处理现有的LuckeeDAO组织下的所有项目
- 保持原有的项目结构和命名

### ✅ **智能处理**
- 自动检测GitHub CLI安装状态
- 自动处理Git仓库初始化
- 自动设置远程仓库
- 智能描述生成

## 使用方法

### 1. 前置条件

#### 安装GitHub CLI
```bash
# 如果未安装，脚本会自动安装
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh -y
```

#### 认证GitHub CLI
```bash
gh auth login
# 选择: GitHub.com
# 协议: SSH
```

### 2. 运行脚本

```bash
cd /home/lc/luckee_dao/doc
chmod +x 设置GitHub仓库.sh
./设置GitHub仓库.sh
```

### 3. 选择模式

脚本会提示选择处理模式：

```
请选择处理模式：
1) 独立仓库模式（推荐）- 处理新的抽奖系统相关项目
2) 传统项目模式 - 处理现有的LuckeeDAO项目
3) 全部模式 - 处理所有项目

请输入选择 (1-3):
```

## 独立仓库模式详解

### 创建的项目

#### 1. `luckee-dao/reward-types`
- **功能**: 奖品类型库
- **描述**: 奖品类型库 - 为抽奖系统提供统一的类型定义
- **特点**: 纯类型定义，无业务逻辑

#### 2. `luckee-dao/reward-nft-contract`
- **功能**: 奖品NFT合约
- **描述**: 奖品NFT合约 - 独立的奖品NFT铸造和管理服务
- **特点**: 基于CW721标准

#### 3. `luckee-dao/single-target-lottery-contract`
- **功能**: 单目标抽奖合约
- **描述**: 单目标抽奖合约 - 小规模单目标决策智能合约
- **特点**: 主控合约，集成其他组件

#### 4. `luckee-dao/lottery-system`
- **功能**: 元仓库
- **描述**: 抽奖系统元仓库 - 统一管理所有抽奖系统相关仓库
- **特点**: 包含子模块引用

### 元仓库特殊处理

元仓库会：
1. 复制根目录的 `README.md` 和 `doc/` 目录
2. 自动添加子模块引用（如果其他仓库已存在）
3. 创建完整的项目文档结构

## 脚本执行流程

### 1. 环境检查
- 检查GitHub CLI是否安装
- 检查GitHub CLI认证状态
- 提示用户选择处理模式

### 2. 项目处理
对每个项目执行以下步骤：
1. 检查项目目录是否存在
2. 检查是否为Git仓库
3. 确保有初始提交
4. 重命名分支为main
5. 检查GitHub仓库是否存在
6. 创建GitHub仓库（如需要）
7. 设置远程仓库
8. 推送到GitHub

### 3. 特殊处理
- 元仓库：创建临时目录，复制文件，添加子模块
- 独立仓库：设置特定的仓库描述

## 输出示例

### 成功执行
```
=== LuckeeDAO项目GitHub仓库设置 ===

请选择处理模式：
1) 独立仓库模式（推荐）- 处理新的抽奖系统相关项目
2) 传统项目模式 - 处理现有的LuckeeDAO项目
3) 全部模式 - 处理所有项目

请输入选择 (1-3): 1

=== 独立仓库模式 ===
开始处理项目...

=== 处理项目: reward-types ===
📝 添加所有文件并创建初始提交...
🔄 重命名分支从 master 到 main...
🔍 检查GitHub仓库是否存在: luckee-dao/reward-types
📦 创建GitHub仓库: luckee-dao/reward-types
✅ 成功创建仓库: luckee-dao/reward-types
🔗 设置远程仓库...
📤 推送到GitHub...
✅ 成功推送 reward-types 到 GitHub

=== 设置完成 ===

📋 创建的仓库地址：
  reward-types: https://github.com/luckee-dao/reward-types
  reward-nft-contract: https://github.com/luckee-dao/reward-nft-contract
  single-target-lottery-contract: https://github.com/luckee-dao/single-target-lottery-contract
  lottery-system: https://github.com/luckee-dao/lottery-system

🎉 独立仓库分离完成！

📚 下一步操作：
1. 检查各仓库的内容是否正确
2. 更新各仓库的依赖关系（如需要）
3. 设置各仓库的CI/CD
4. 更新文档和README

📖 详细说明请参考：
  - doc/独立仓库分离指南.md
  - doc/独立仓库部署详细指南.md
```

## 故障排除

### 常见问题

#### 1. GitHub CLI未认证
```
❌ 请先登录GitHub CLI:
   运行: gh auth login
   选择: GitHub.com
   协议: SSH
```
**解决方案**: 运行 `gh auth login` 并按照提示操作

#### 2. 推送权限不足
```
❌ 推送失败 reward-types - 请检查权限设置
   仓库地址: git@github.com:luckee-dao/reward-types.git
```
**解决方案**: 确保有推送权限到相应的GitHub组织

#### 3. SSH密钥问题
**解决方案**: 确保SSH密钥已正确配置并添加到GitHub账户

### 调试模式

如果需要查看详细的执行过程，可以在脚本开头添加：
```bash
set -x  # 启用调试模式
```

## 注意事项

1. **权限要求**: 需要有创建仓库的权限
2. **网络连接**: 确保网络连接正常
3. **磁盘空间**: 确保有足够的磁盘空间
4. **备份**: 建议在运行前备份重要数据

## 相关文档

- [独立仓库分离指南](./独立仓库分离指南.md)
- [独立仓库部署详细指南](./独立仓库部署详细指南.md)
- [项目README](../README.md)

---

**注意**: 本脚本会创建公开的GitHub仓库，请确保代码内容适合公开。
