# Neutron Cosmopark 设置指南

## 概述
Cosmopark 是 Neutron 提供的本地 IBC 开发环境，包含 Neutron 节点、Gaia 节点（Cosmos Hub）、Hermes IBC Relayer 和 Neutron ICQ Relayer。

## 前置要求
- Go 1.23 或更高版本
- Docker 和 Docker Compose
- Git

## 设置步骤

### 1. 克隆必要的仓库
```bash
# 创建父目录
mkdir -p ~/neutron-dev
cd ~/neutron-dev

# 克隆所有必要的仓库
git clone -b main https://github.com/neutron-org/neutron.git
git clone https://github.com/neutron-org/neutron-integration-tests.git
git clone https://github.com/neutron-org/neutron-query-relayer.git
git clone https://github.com/cosmos/gaia.git
cd gaia && git checkout v23.1.1 && cd ..
```

### 2. 构建 Docker 镜像
```bash
cd neutron-integration-tests/setup
make build-all
```

### 3. 下载 Neutron DAO 合约
```bash
npx @neutron-org/get-artifacts neutron-dao -b main -d contracts
```

### 4. 启动 Cosmopark
```bash
make start-cosmopark
```

### 5. 验证环境
```bash
# 检查容器状态
docker ps

# 检查 Neutron 节点状态
curl -s http://localhost:26657/status | jq '.result.node_info.network'

# 检查 Gaia 节点状态
curl -s http://localhost:26658/status | jq '.result.node_info.network'

# 检查 REST API
curl -s http://localhost:1317/cosmos/base/tendermint/v1beta1/node_info | jq
```

## 网络配置参数

### Neutron Cosmopark (本地)
- **RPC URL**: `http://localhost:26657`
- **REST URL**: `http://localhost:1317`
- **gRPC URL**: `localhost:9090`
- **Chain ID**: `neutron-cosmopark-1` (启动后通过 RPC 确认)
- **Denom**: `untrn`
- **Gas Price**: `0.025untrn`
- **Bech32 Prefix**: `neutron`

### Gaia Cosmopark (本地)
- **RPC URL**: `http://localhost:26658`
- **REST URL**: `http://localhost:1318`
- **gRPC URL**: `localhost:9091`
- **Chain ID**: `gaia-cosmopark-1` (启动后通过 RPC 确认)
- **Denom**: `uatom`
- **Gas Price**: `0.025uatom`
- **Bech32 Prefix**: `cosmos`

## 使用示例

### 1. 检查网络连接
```bash
# 获取 Neutron 链 ID
curl -s http://localhost:26657/status | jq -r '.result.node_info.network'

# 获取当前区块高度
curl -s http://localhost:26657/status | jq -r '.result.sync_info.latest_block_height'

# 获取节点信息
curl -s http://localhost:1317/cosmos/base/tendermint/v1beta1/node_info | jq
```

### 2. 使用 neutrond CLI
```bash
# 设置配置
neutrond config chain-id neutron-cosmopark-1
neutrond config node http://localhost:26657

# 检查账户
neutrond keys list

# 查询余额
neutrond query bank balances $(neutrond keys show alice -a)
```

### 3. 在代码中使用
```rust
use blockchain_store::{BlockchainManager, BlockchainConfig, BlockchainType};

// 创建 Cosmopark 配置
let config = NetworkConfig {
    name: "Neutron Cosmopark".to_string(),
    rpc_url: "http://localhost:26657".to_string(),
    chain_id: Some("neutron-cosmopark-1".to_string()),
    gas_price: Some("0.025untrn".to_string()),
    gas_limit: Some(200000),
    timeout_seconds: 30,
    retry_attempts: 3,
};
```

## 故障排除

### 常见问题
1. **端口冲突**: 确保端口 26657, 26658, 1317, 1318, 9090, 9091 未被占用
2. **Docker 权限**: 确保用户有 Docker 权限
3. **Go 版本**: 确保使用 Go 1.23+
4. **内存不足**: Cosmopark 需要至少 4GB 可用内存

### 日志查看
```bash
# 查看所有容器日志
docker-compose logs -f

# 查看特定容器日志
docker logs -f neutron-cosmopark-neutron-1
docker logs -f neutron-cosmopark-gaia-1
docker logs -f neutron-cosmopark-hermes-1
```

### 重置环境
```bash
# 停止所有容器
docker-compose down

# 清理数据卷
docker-compose down -v

# 重新启动
make start-cosmopark
```

## 开发建议

1. **使用本地环境**: Cosmopark 提供完整的 IBC 环境，适合开发和测试
2. **监控资源**: 定期检查 Docker 容器资源使用情况
3. **备份数据**: 重要数据及时备份到外部存储
4. **版本控制**: 保持 Neutron 和相关组件版本同步

## 相关链接
- [Neutron 官方文档](https://docs.neutron.org/)
- [Cosmopark 教程](https://docs.neutron.org/developers/tutorials/onboarding/cosmopark)
- [Neutron GitHub](https://github.com/neutron-org/neutron)
- [Cosmos SDK 文档](https://docs.cosmos.network/)
