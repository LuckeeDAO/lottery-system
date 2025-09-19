# Neutron 快速开始指南

## 概述

本指南将帮助您快速在 Neutron 链上部署 Luckee DAO 项目。

## 前置要求

1. **安装 Neutron CLI**
   ```bash
   # 方法1: 从源码编译
   git clone https://github.com/neutron-org/neutron.git
   cd neutron
   make install
   
   # 方法2: 下载预编译二进制
   wget https://github.com/neutron-org/neutron/releases/latest/download/neutrond-linux-amd64
   chmod +x neutrond-linux-amd64
   sudo mv neutrond-linux-amd64 /usr/local/bin/neutrond
   ```

2. **安装其他依赖**
   ```bash
   # 安装 jq
   sudo apt-get install jq
   
   # 安装 wasm-opt (可选)
   cargo install cosmwasm-opt
   ```

## 快速部署

### 1. 测试网部署

```bash
# 进入脚本目录
cd /home/lc/luckee_dao/doc/scripts

# 创建测试网密钥
neutrond keys add testnet-admin --keyring-backend file

# 获取测试代币
curl -X POST https://faucet.testnet.neutron.org/credit \
  -H "Content-Type: application/json" \
  -d '{"address": "YOUR_ADDRESS_HERE"}'

# 设置环境变量
export ADMIN_ADDRESS="neutron1your_address_here"

# 运行测试网部署
./deploy-testnet.sh
```

### 2. 验证部署

```bash
# 验证所有合约
./verify-deployment.sh --network testnet

# 测试合约功能
./test-contracts.sh --network testnet
```

### 3. 主网部署（谨慎操作）

```bash
# 设置主网环境变量
export ADMIN_ADDRESS="neutron1your_mainnet_address"

# 运行主网部署（需要确认）
./deploy-mainnet.sh
```

## 配置文件

### 测试网配置
编辑 `config/testnet.env`:
```bash
export ADMIN_ADDRESS="neutron1your_address_here"
export CHAIN_ID="pion-1"
export NODE="https://rpc.testnet.neutron.org:443"
```

### 主网配置
编辑 `config/mainnet.env`:
```bash
export ADMIN_ADDRESS="neutron1your_address_here"
export CHAIN_ID="neutron-1"
export NODE="https://rpc.mainnet.neutron.org:443"
```

## 常用命令

### 检查网络状态
```bash
neutrond status --node https://rpc.testnet.neutron.org:443
```

### 查询账户余额
```bash
neutrond query bank balances $ADMIN_ADDRESS --node $NODE
```

### 查询合约状态
```bash
neutrond query wasm contract-state smart $CONTRACT_ADDRESS \
  '{"get_config": {}}' --node $NODE
```

## 故障排除

### 1. 连接问题
```bash
# 检查网络连接
curl -I https://rpc.testnet.neutron.org:443

# 尝试其他 RPC 节点
export NODE="https://rpc-pion.neutron.org:443"
```

### 2. Gas 问题
```bash
# 增加 gas 限制
export GAS_ADJUSTMENT="2.0"

# 调整 gas 价格
export GAS_PRICES="0.05untrn"
```

### 3. 权限问题
```bash
# 检查密钥
neutrond keys show admin --keyring-backend file

# 检查地址格式
echo $ADMIN_ADDRESS | grep -E "^neutron1[a-z0-9]{38}$"
```

## 安全提醒

- **测试网**: 可以随意测试，无实际价值损失风险
- **主网**: 极其谨慎，使用真实代币，建议先在测试网充分测试
- **私钥安全**: 使用硬件钱包存储主网私钥
- **备份**: 保存所有重要的地址和代码ID

## 获取帮助

- 查看详细文档: `doc/NEUTRON_DEPLOYMENT_GUIDE.md`
- 查看脚本说明: `doc/scripts/README.md`
- Neutron 官方文档: https://docs.neutron.org

---

**开始部署**: 运行 `./deploy-testnet.sh` 开始您的 Neutron 之旅！
