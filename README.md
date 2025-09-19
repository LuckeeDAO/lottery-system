# Luckee DAO Lottery System

一个完整的去中心化抽奖系统，支持单目标和多目标抽奖，具有独立的奖品NFT管理功能。

## 项目结构

```
luckee_dao/
├── Cargo.toml                    # 根工作空间配置
├── Cargo.lock                    # 工作空间锁文件
├── README.md                     # 项目说明文档
├── reward-types/                 # 奖品系统共享类型库
│   ├── Cargo.toml
│   └── src/
│       └── lib.rs               # 奖品相关类型定义
├── reward-nft-contract/          # 独立奖品NFT合约
│   ├── Cargo.toml
│   ├── schema.rs
│   └── src/
│       └── lib.rs               # 奖品NFT铸造和管理
├── small-scale-single-target-contract/  # 单目标抽奖主控合约
│   ├── Cargo.toml
│   ├── schema.rs
│   ├── scripts/                 # 部署脚本
│   │   ├── deploy-neutron-mainnet.sh
│   │   └── deploy-neutron-testnet.sh
│   ├── examples/
│   │   └── usage.rs             # 使用示例
│   ├── tests/
│   │   └── integration_tests.rs # 集成测试
│   ├── single-target-nft-meta/  # 投票NFT元数据合约
│   │   ├── Cargo.toml
│   │   └── src/
│   │       └── lib.rs           # 参与者NFT管理
│   └── src/
│       └── lib.rs               # 主控合约逻辑
└── luckee-voting-system/         # 投票算法库（独立项目）
    ├── algorithms/
    │   ├── single-target/       # 单目标算法
    │   └── multi-target/        # 多目标算法
    └── interfaces/
        └── voting-interface/    # 投票接口
```

## 核心组件

### 1. 奖品类型库 (`reward-types`)
- **功能**: 定义奖品系统的共享类型
- **特点**: 支持单目标和多目标抽奖的奖品管理
- **主要类型**:
  - `VotingReward`: 投票奖励信息
  - `RewardMetadata`: 奖品元数据
  - `RewardAttribute`: 奖品属性
  - `MultiRewardInfo`: 多奖品信息
  - `DistributionStrategy`: 奖品分配策略

### 2. 奖品NFT合约 (`reward-nft-contract`)
- **功能**: 独立的奖品NFT铸造和管理
- **特点**: 与主控合约分离，支持多目标抽奖
- **主要功能**:
  - 奖品NFT铸造
  - 批量铸造
  - 奖品元数据管理
  - 多奖品分配
  - 奖品统计查询

### 3. 单目标抽奖主控合约 (`small-scale-single-target-contract`)
- **功能**: 单目标抽奖的核心逻辑
- **特点**: 支持<100人的小规模抽奖
- **主要功能**:
  - 抽奖会话管理
  - 比特承诺投票
  - 时间控制（区块高度/时间间隔）
  - 参与者管理
  - 奖品NFT集成

### 4. 投票NFT元数据合约 (`single-target-nft-meta`)
- **功能**: 参与者NFT管理
- **特点**: 存储投票信息和参与者数据
- **主要功能**:
  - 参与者NFT铸造
  - 投票承诺和揭示存储
  - 动态参与者管理

## 架构优势

### 1. 模块化设计
- **关注点分离**: 每个合约专注于特定功能
- **独立部署**: 各组件可以独立部署和升级
- **可扩展性**: 易于添加新功能和算法

### 2. 多目标抽奖支持
- **奖品类型库**: 统一的奖品类型定义
- **独立奖品合约**: 支持复杂的奖品分配策略
- **灵活配置**: 支持不同的分配模式

### 3. 安全性
- **比特承诺模型**: 确保投票的公平性和不可预测性
- **权限控制**: 严格的权限验证机制
- **输入验证**: 完整的参数验证

## 使用场景

### 1. 单目标抽奖
- **游戏抽奖**: 游戏内物品抽奖
- **社区活动**: 社区成员抽奖
- **营销活动**: 营销推广抽奖

### 2. 多目标抽奖
- **排名奖励**: 按排名分配不同奖品
- **权重分配**: 按权重比例分配奖品
- **自定义分配**: 自定义分配规则

## 部署说明

### 1. 开发环境
```bash
# 检查编译
cargo check

# 运行测试
cargo test

# 运行示例
cargo run --example usage
```

### 2. 合约部署顺序
1. 部署 `reward-types` (类型库)
2. 部署 `reward-nft-contract` (奖品NFT合约)
3. 部署 `single-target-nft-meta` (投票NFT合约)
4. 部署 `small-scale-single-target-contract` (主控合约)

### 3. 配置说明
- 设置奖品NFT合约地址
- 配置时间控制参数
- 设置参与者限制
- 配置费用参数

## 技术特点

### 1. CosmWasm兼容
- 基于CosmWasm 1.5
- 支持多链部署
- 标准NFT接口

### 2. 性能优化
- 高效的存储结构
- 批量操作支持
- 优化的查询接口

### 3. 开发友好
- 完整的类型定义
- 详细的文档注释
- 丰富的示例代码

## 未来扩展

### 1. 多目标抽奖合约
- 基于现有架构
- 复用奖品类型库
- 集成奖品NFT合约

### 2. 高级功能
- 动态奖品池
- 实时奖品更新
- 跨链奖品转移

### 3. 治理功能
- DAO治理集成
- 参数投票修改
- 合约升级管理

## 许可证

MIT License - 详见各组件目录中的LICENSE文件

## 贡献

欢迎提交Issue和Pull Request来改进这个项目。

## 联系方式

- 项目主页: https://luckee-dao.com
- GitHub: https://github.com/luckee-dao/lottery-system
- 邮箱: team@luckee-dao.com
