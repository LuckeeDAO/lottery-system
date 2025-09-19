# Neutron 链部署指南

## 概述

本指南提供了在 Neutron 链上部署 Luckee DAO 项目的完整流程，包括测试网（pion-1）和主网（neutron-1）的部署步骤。

## 目录

- [环境准备](#环境准备)
- [网络配置](#网络配置)
- [合约编译](#合约编译)
- [测试网部署](#测试网部署)
- [主网部署](#主网部署)
- [合约验证](#合约验证)
- [故障排除](#故障排除)
- [最佳实践](#最佳实践)

## 环境准备

### 1. 系统要求

- Linux/macOS/Windows (WSL2)
- Rust 1.70+
- Go 1.19+ (用于编译 neutrond)
- jq (用于 JSON 处理)
- curl (用于网络请求)

### 2. 安装 Neutron CLI

#### 方法 1: 从源码编译（推荐）

```bash
# 安装 Go
wget https://go.dev/dl/go1.21.5.linux-amd64.tar.gz
sudo tar -C /usr/local -xzf go1.21.5.linux-amd64.tar.gz
export PATH=$PATH:/usr/local/go/bin

# 克隆并编译 Neutron
git clone https://github.com/neutron-org/neutron.git
cd neutron
make install

# 验证安装
neutrond version
```

#### 方法 2: 使用预编译二进制

```bash
# 下载最新版本
wget https://github.com/neutron-org/neutron/releases/latest/download/neutrond-linux-amd64
chmod +x neutrond-linux-amd64
sudo mv neutrond-linux-amd64 /usr/local/bin/neutrond

# 验证安装
neutrond version
```

### 3. 安装 WASM 优化工具

```bash
# 安装 cosmwasm-opt
cargo install cosmwasm-opt

# 或者安装 wasm-opt
curl -L https://github.com/WebAssembly/binaryen/releases/latest/download/binaryen-version_xxx-linux.tar.gz | tar -xz
sudo cp binaryen-version_xxx/bin/* /usr/local/bin/
```

## 网络配置

### 测试网配置 (pion-1)

```bash
# 配置测试网节点
neutrond config node https://rpc.testnet.neutron.org:443
neutrond config chain-id pion-1

# 验证连接
neutrond status
```

### 主网配置 (neutron-1)

```bash
# 配置主网节点
neutrond config node https://rpc.mainnet.neutron.org:443
neutrond config chain-id neutron-1

# 验证连接
neutrond status
```

## 合约编译

### 1. 编译所有合约

```bash
# 进入项目根目录
cd /home/lc/luckee_dao

# 编译所有合约
cargo build --release --target wasm32-unknown-unknown

# 优化 WASM 文件
find target/wasm32-unknown-unknown/release -name "*.wasm" -exec wasm-opt -Oz {} -o {}.optimized \;
```

### 2. 验证编译结果

```bash
# 检查 WASM 文件大小
ls -lh target/wasm32-unknown-unknown/release/*.wasm

# 验证 WASM 文件格式
file target/wasm32-unknown-unknown/release/*.wasm
```

## 测试网部署

### 1. 准备测试网环境

```bash
# 创建测试网密钥
neutrond keys add testnet-admin --keyring-backend file

# 获取测试代币
curl -X POST https://faucet.testnet.neutron.org/credit \
  -H "Content-Type: application/json" \
  -d '{"address": "YOUR_ADDRESS"}'

# 检查余额
neutrond query bank balances $(neutrond keys show testnet-admin -a --keyring-backend file)
```

### 2. 部署合约

```bash
# 使用测试网部署脚本
cd /home/lc/luckee_dao/doc/scripts
chmod +x deploy-testnet.sh
./deploy-testnet.sh
```

### 3. 验证部署

```bash
# 使用验证脚本
chmod +x verify-deployment.sh
./verify-deployment.sh --network testnet
```

## 主网部署

### 1. 准备主网环境

```bash
# 创建主网密钥（建议使用硬件钱包）
neutrond keys add mainnet-admin --keyring-backend file

# 检查余额
neutrond query bank balances $(neutrond keys show mainnet-admin -a --keyring-backend file)
```

### 2. 部署合约

```bash
# 使用主网部署脚本
cd /home/lc/luckee_dao/doc/scripts
chmod +x deploy-mainnet.sh
./deploy-mainnet.sh
```

### 3. 验证部署

```bash
# 使用验证脚本
chmod +x verify-deployment.sh
./verify-deployment.sh --network mainnet
```

## 合约验证

### 1. 查询合约状态

```bash
# 查询合约配置
neutrond query wasm contract-state smart $CONTRACT_ADDR \
  '{"get_config": {}}' \
  --node $NODE \
  --output json

# 查询合约统计
neutrond query wasm contract-state smart $CONTRACT_ADDR \
  '{"get_contract_stats": {}}' \
  --node $NODE \
  --output json
```

### 2. 测试合约功能

```bash
# 执行测试脚本
chmod +x test-contracts.sh
./test-contracts.sh --network testnet
```

## 故障排除

### 常见问题

1. **连接超时**
   ```bash
   # 检查网络连接
   curl -I https://rpc.testnet.neutron.org:443
   
   # 尝试其他 RPC 节点
   neutrond config node https://rpc-pion.neutron.org:443
   ```

2. **Gas 费用不足**
   ```bash
   # 增加 gas 限制
   --gas 2000000
   
   # 调整 gas 价格
   --gas-prices 0.05untrn
   ```

3. **合约上传失败**
   ```bash
   # 检查 WASM 文件大小
   ls -lh *.wasm
   
   # 重新优化 WASM 文件
   wasm-opt -Oz contract.wasm -o contract.optimized.wasm
   ```

### 日志调试

```bash
# 启用详细日志
export RUST_LOG=debug

# 查看交易详情
neutrond query tx $TX_HASH --output json | jq
```

## 最佳实践

### 1. 安全建议

- 使用硬件钱包存储主网私钥
- 在测试网充分测试后再部署主网
- 定期备份密钥和配置
- 使用多重签名进行重要操作

### 2. 性能优化

- 使用优化后的 WASM 文件
- 合理设置 gas 限制
- 监控网络状态选择最佳 RPC 节点

### 3. 监控和维护

- 定期检查合约状态
- 监控网络升级和硬分叉
- 保持 CLI 工具更新

## 网络参数

| 参数 | 测试网 (pion-1) | 主网 (neutron-1) |
|------|----------------|------------------|
| 链ID | pion-1 | neutron-1 |
| RPC | https://rpc.testnet.neutron.org:443 | https://rpc.mainnet.neutron.org:443 |
| 代币 | untrn | untrn |
| 地址前缀 | neutron1... | neutron1... |
| 水龙头 | https://faucet.testnet.neutron.org | N/A |

## 支持资源

- [Neutron 官方文档](https://docs.neutron.org)
- [Neutron GitHub](https://github.com/neutron-org/neutron)
- [Neutron Discord](https://discord.gg/neutron)
- [CosmWasm 文档](https://docs.cosmwasm.com)

---

**最后更新**: 2024-12-19
**版本**: 1.0.0
