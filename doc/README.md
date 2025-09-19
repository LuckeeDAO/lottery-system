# Luckee DAO 项目文档

本目录包含 Luckee DAO 项目的所有技术文档和指南。

## 📚 文档索引

### 🏗️ 架构设计
- [独立仓库分离指南](./独立仓库分离指南.md) - 快速了解如何将项目分离为独立仓库
- [独立仓库部署详细指南](./独立仓库部署详细指南.md) - 详细的独立仓库部署步骤和最佳实践

### 🛠️ 工具脚本
- [GitHub仓库设置脚本使用说明](./GitHub仓库设置脚本使用说明.md) - 自动化GitHub仓库创建和配置脚本
- [设置GitHub仓库.sh](./设置GitHub仓库.sh) - 可执行的GitHub仓库设置脚本

### 📋 项目结构
```
luckee_dao/
├── doc/                           # 项目文档
│   ├── README.md                  # 文档索引（本文件）
│   ├── 独立仓库分离指南.md        # 快速分离指南
│   └── 独立仓库部署详细指南.md    # 详细部署指南
├── reward-types/                  # 奖品类型库
├── reward-nft-contract/           # 奖品NFT合约
├── small-scale-single-target-contract/  # 单目标抽奖主控合约
└── scripts/                      # 部署脚本
```

### 🚀 快速开始

#### 1. 了解项目结构
- 阅读 [独立仓库分离指南](./独立仓库分离指南.md) 了解项目架构

#### 2. 独立部署
- 按照 [独立仓库部署详细指南](./独立仓库部署详细指南.md) 进行独立仓库部署

#### 3. 开发指南
- 各子项目都有独立的 README.md 文件
- 查看各项目的 `examples/` 目录了解使用方法

### 📖 文档说明

#### 独立仓库分离指南
- **用途**: 快速了解项目是否支持独立仓库分离
- **适用人群**: 项目管理者、架构师
- **内容**: 项目结构分析、分离可行性、快速步骤

#### 独立仓库部署详细指南
- **用途**: 详细的独立仓库部署步骤
- **适用人群**: 开发者、DevOps工程师
- **内容**: 完整的迁移步骤、依赖关系更新、最佳实践

### 🔗 相关链接

- [项目主仓库](https://github.com/luckee-dao/lottery-system)
- [奖品类型库](https://github.com/luckee-dao/reward-types)
- [奖品NFT合约](https://github.com/luckee-dao/reward-nft-contract)
- [单目标抽奖合约](https://github.com/luckee-dao/single-target-lottery-contract)

### 📝 文档维护

- 文档使用中文编写，便于团队理解
- 定期更新文档以反映项目变化
- 如有问题或建议，请提交 Issue 或 PR

---

**注意**: 本文档目录结构已优化，所有技术文档都集中在此目录下，便于管理和查找。