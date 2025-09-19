# Neutron 部署脚本

本目录包含了用于在 Neutron 链上部署和测试 Luckee DAO 项目的所有脚本和配置文件。

## 目录结构

```
scripts/
├── README.md                    # 本文档
├── deploy-testnet.sh           # 测试网部署脚本
├── deploy-mainnet.sh           # 主网部署脚本
├── verify-deployment.sh        # 部署验证脚本
├── test-contracts.sh           # 合约测试脚本
└── config/                     # 配置文件目录
    ├── testnet.env             # 测试网配置
    └── mainnet.env             # 主网配置
```

## 快速开始

### 1. 环境准备

确保已安装以下工具：
- `neutrond` - Neutron CLI 工具
- `jq` - JSON 处理工具
- `cargo` - Rust 编译工具
- `wasm-opt` - WASM 优化工具（可选）

### 2. 配置设置

复制并修改配置文件：

```bash
# 测试网配置
cp config/testnet.env.example config/testnet.env
# 编辑配置文件，设置您的管理员地址
vim config/testnet.env

# 主网配置
cp config/mainnet.env.example config/mainnet.env
# 编辑配置文件，设置您的管理员地址
vim config/mainnet.env
```

### 3. 部署到测试网

```bash
# 设置环境变量
export ADMIN_ADDRESS="neutron1your_address_here"

# 运行测试网部署
chmod +x deploy-testnet.sh
./deploy-testnet.sh
```

### 4. 验证部署

```bash
# 验证所有合约
chmod +x verify-deployment.sh
./verify-deployment.sh --network testnet

# 验证特定合约
./verify-deployment.sh --address neutron1contract_address_here
```

### 5. 测试合约功能

```bash
# 测试所有合约
chmod +x test-contracts.sh
./test-contracts.sh --network testnet

# 测试特定合约
./test-contracts.sh --contract governance --address neutron1contract_address_here
```

## 脚本详细说明

### 部署脚本

#### `deploy-testnet.sh`
- **用途**: 部署合约到 Neutron 测试网 (pion-1)
- **功能**:
  - 自动编译所有合约
  - 优化 WASM 文件
  - 上传合约代码
  - 实例化合约
  - 生成部署报告

#### `deploy-mainnet.sh`
- **用途**: 部署合约到 Neutron 主网 (neutron-1)
- **功能**:
  - 安全检查（防止误部署到测试网）
  - 余额检查
  - 部署所有合约
  - 生成部署报告

### 验证脚本

#### `verify-deployment.sh`
- **用途**: 验证合约部署状态
- **功能**:
  - 验证网络连接
  - 验证代码ID
  - 验证合约地址
  - 测试合约查询
  - 生成验证报告

### 测试脚本

#### `test-contracts.sh`
- **用途**: 测试合约功能
- **功能**:
  - 测试治理合约（创建提案、投票等）
  - 测试代币经济合约（转账、查询余额等）
  - 测试投票系统合约（创建投票、参与投票等）
  - 生成测试报告

## 配置文件说明

### 测试网配置 (`config/testnet.env`)

```bash
# 网络配置
export CHAIN_ID="pion-1"
export NODE="https://rpc.testnet.neutron.org:443"
export GAS_PRICES="0.025untrn"
export GAS_ADJUSTMENT="1.4"

# 管理员配置
export ADMIN_ADDRESS="neutron1your_address_here"
export KEYRING_BACKEND="file"

# 合约配置
export GOVERNANCE_PROPOSAL_DEPOSIT="1000000"
export GOVERNANCE_VOTING_PERIOD="86400"
export GOVERNANCE_QUORUM="0.1"
export GOVERNANCE_THRESHOLD="0.5"
```

### 主网配置 (`config/mainnet.env`)

```bash
# 网络配置
export CHAIN_ID="neutron-1"
export NODE="https://rpc.mainnet.neutron.org:443"
export GAS_PRICES="0.05untrn"
export GAS_ADJUSTMENT="1.5"

# 管理员配置
export ADMIN_ADDRESS="neutron1your_address_here"
export KEYRING_BACKEND="file"

# 合约配置（更保守的设置）
export GOVERNANCE_PROPOSAL_DEPOSIT="10000000"
export GOVERNANCE_VOTING_PERIOD="604800"
export GOVERNANCE_QUORUM="0.2"
export GOVERNANCE_THRESHOLD="0.5"
```

## 使用示例

### 1. 完整部署流程

```bash
# 1. 准备环境
export ADMIN_ADDRESS="neutron1your_address_here"

# 2. 部署到测试网
./deploy-testnet.sh

# 3. 验证部署
./verify-deployment.sh --network testnet

# 4. 测试功能
./test-contracts.sh --network testnet

# 5. 部署到主网（谨慎操作）
./deploy-mainnet.sh
```

### 2. 单独测试合约

```bash
# 测试治理合约
./test-contracts.sh --contract governance --address neutron1governance_address

# 测试代币经济合约
./test-contracts.sh --contract tokenomics --address neutron1tokenomics_address

# 测试投票系统合约
./test-contracts.sh --contract voting --address neutron1voting_address
```

### 3. 验证特定合约

```bash
# 验证合约地址
./verify-deployment.sh --address neutron1contract_address

# 验证代码ID
./verify-deployment.sh --code-id 123

# 验证特定合约类型
./verify-deployment.sh --contract governance --address neutron1governance_address
```

## 故障排除

### 常见问题

1. **连接超时**
   ```bash
   # 检查网络连接
   curl -I https://rpc.testnet.neutron.org:443
   
   # 尝试其他 RPC 节点
   export NODE="https://rpc-pion.neutron.org:443"
   ```

2. **Gas 费用不足**
   ```bash
   # 增加 gas 限制
   export GAS_ADJUSTMENT="2.0"
   
   # 调整 gas 价格
   export GAS_PRICES="0.05untrn"
   ```

3. **合约上传失败**
   ```bash
   # 检查 WASM 文件大小
   ls -lh target/wasm32-unknown-unknown/release/*.wasm
   
   # 重新优化 WASM 文件
   wasm-opt -Oz contract.wasm -o contract.optimized.wasm
   ```

4. **权限错误**
   ```bash
   # 检查密钥权限
   neutrond keys show admin --keyring-backend file
   
   # 检查地址格式
   echo $ADMIN_ADDRESS | grep -E "^neutron1[a-z0-9]{38}$"
   ```

### 调试模式

启用详细日志：

```bash
export RUST_LOG=debug
export NEUTROND_LOG_LEVEL=debug
```

## 安全注意事项

### 测试网部署
- 使用测试代币，无实际价值损失风险
- 可以随意测试和重新部署
- 建议充分测试后再部署主网

### 主网部署
- **极其谨慎**：使用真实代币，有实际价值损失风险
- 建议先在测试网充分测试
- 使用硬件钱包存储私钥
- 备份所有重要信息（地址、代码ID等）
- 考虑使用多重签名

## 报告文件

脚本运行后会生成以下报告文件：

- `deployment-report-testnet-YYYYMMDD-HHMMSS.json` - 测试网部署报告
- `deployment-report-mainnet-YYYYMMDD-HHMMSS.json` - 主网部署报告
- `verification-report-YYYYMMDD-HHMMSS.json` - 验证报告
- `test-report-YYYYMMDD-HHMMSS.json` - 测试报告

## 支持

如果遇到问题，请：

1. 检查日志输出
2. 查看报告文件
3. 参考 Neutron 官方文档
4. 在项目仓库提交 Issue

## 更新日志

- **v1.0.0** (2024-12-19)
  - 初始版本
  - 支持测试网和主网部署
  - 包含完整的验证和测试功能

---

**注意**: 本脚本仅用于 Luckee DAO 项目，请根据实际需求进行调整。
