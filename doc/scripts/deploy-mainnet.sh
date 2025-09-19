#!/bin/bash

# Neutron 主网部署脚本
# 用于部署 Luckee DAO 项目到 Neutron 主网 (neutron-1)

set -e

# 配置变量
CHAIN_ID="neutron-1"
NODE="https://rpc.mainnet.neutron.org:443"
GAS_PRICES="0.05untrn"
GAS_ADJUSTMENT="1.5"
KEYRING_BACKEND="file"
PROJECT_ROOT="/home/lc/luckee_dao"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/mainnet.env"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_debug() {
    echo -e "${BLUE}[DEBUG]${NC} $1"
}

# 加载配置文件
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        log_info "加载配置文件: $CONFIG_FILE"
        source "$CONFIG_FILE"
    else
        log_warn "配置文件不存在: $CONFIG_FILE"
        log_info "使用默认配置"
    fi
}

# 安全检查
security_check() {
    log_info "执行安全检查..."
    
    # 检查是否在测试环境
    if [ "$NODE" = "https://rpc.testnet.neutron.org:443" ]; then
        log_error "检测到测试网配置，主网部署已取消"
        exit 1
    fi
    
    # 检查链ID
    if [ "$CHAIN_ID" != "neutron-1" ]; then
        log_error "无效的链ID: $CHAIN_ID，主网应为 neutron-1"
        exit 1
    fi
    
    # 确认部署
    log_warn "您即将部署到 Neutron 主网！"
    log_warn "这将消耗真实的 UNTRN 代币"
    log_warn "请确保您有足够的余额和正确的配置"
    
    read -p "确认继续主网部署？(输入 'MAINNET' 确认): " -r
    if [ "$REPLY" != "MAINNET" ]; then
        log_info "部署已取消"
        exit 0
    fi
    
    log_info "安全检查通过"
}

# 检查依赖
check_dependencies() {
    log_info "检查依赖..."
    
    local missing_deps=()
    
    if ! command -v neutrond &> /dev/null; then
        missing_deps+=("neutrond")
    fi
    
    if ! command -v jq &> /dev/null; then
        missing_deps+=("jq")
    fi
    
    if ! command -v cargo &> /dev/null; then
        missing_deps+=("cargo")
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "缺少依赖: ${missing_deps[*]}"
        log_info "请安装缺少的依赖后重试"
        exit 1
    fi
    
    log_info "依赖检查完成"
}

# 检查网络连接
check_network() {
    log_info "检查网络连接..."
    
    if ! curl -s --connect-timeout 10 "$NODE" > /dev/null; then
        log_error "无法连接到 Neutron 主网节点: $NODE"
        log_info "请检查网络连接或尝试其他 RPC 节点"
        exit 1
    fi
    
    # 检查链状态
    local chain_status=$(neutrond status --node "$NODE" 2>/dev/null || echo "{}")
    local chain_id=$(echo "$chain_status" | jq -r '.node_info.network // "unknown"')
    
    if [ "$chain_id" != "$CHAIN_ID" ]; then
        log_error "链ID不匹配: 期望 $CHAIN_ID, 实际 $chain_id"
        exit 1
    fi
    
    log_info "网络连接正常"
}

# 检查密钥
check_keys() {
    log_info "检查密钥..."
    
    if [ -z "$ADMIN_ADDRESS" ]; then
        log_error "未设置 ADMIN_ADDRESS 环境变量"
        log_info "请设置管理员地址或创建新密钥"
        exit 1
    fi
    
    # 检查地址格式
    if [[ ! "$ADMIN_ADDRESS" =~ ^neutron1[a-z0-9]{38}$ ]]; then
        log_error "无效的地址格式: $ADMIN_ADDRESS"
        exit 1
    fi
    
    log_info "管理员地址: $ADMIN_ADDRESS"
}

# 检查余额
check_balance() {
    log_info "检查账户余额..."
    
    local balance=$(neutrond query bank balances "$ADMIN_ADDRESS" \
        --node "$NODE" \
        --output json 2>/dev/null | jq -r '.balances[] | select(.denom=="untrn") | .amount // "0"')
    
    if [ -z "$balance" ] || [ "$balance" = "0" ]; then
        log_error "账户余额不足，无法部署到主网"
        log_info "请确保账户有足够的 UNTRN 代币"
        exit 1
    fi
    
    # 检查最小余额（建议至少 10 UNTRN）
    local min_balance=10000000  # 10 UNTRN (6 decimals)
    if [ "$balance" -lt "$min_balance" ]; then
        log_warn "余额较低: $balance untrn，建议至少 10 UNTRN"
        
        read -p "是否继续部署？(y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        log_info "账户余额: $balance untrn"
    fi
}

# 编译合约
build_contracts() {
    log_info "开始编译合约..."
    
    cd "$PROJECT_ROOT"
    
    # 清理之前的构建
    cargo clean
    
    # 编译所有合约（使用发布模式）
    log_info "编译所有合约..."
    cargo build --release --target wasm32-unknown-unknown
    
    if [ $? -ne 0 ]; then
        log_error "合约编译失败"
        exit 1
    fi
    
    # 优化 WASM 文件
    log_info "优化 WASM 文件..."
    find target/wasm32-unknown-unknown/release -name "*.wasm" | while read wasm_file; do
        if command -v wasm-opt &> /dev/null; then
            local optimized_file="${wasm_file}.optimized"
            wasm-opt -Oz "$wasm_file" -o "$optimized_file"
            if [ $? -eq 0 ]; then
                log_debug "优化完成: $(basename "$wasm_file")"
            else
                log_warn "优化失败: $(basename "$wasm_file")"
            fi
        else
            log_warn "wasm-opt 未安装，跳过优化"
        fi
    done
    
    log_info "合约编译完成"
}

# 上传合约
upload_contract() {
    local contract_name="$1"
    local wasm_file="$2"
    
    log_info "上传合约: $contract_name"
    
    # 选择优化后的文件（如果存在）
    local optimized_file="${wasm_file}.optimized"
    if [ -f "$optimized_file" ]; then
        wasm_file="$optimized_file"
        log_debug "使用优化后的文件: $(basename "$wasm_file")"
    fi
    
    # 检查文件大小
    local file_size=$(stat -c%s "$wasm_file")
    local file_size_mb=$((file_size / 1024 / 1024))
    log_debug "文件大小: ${file_size_mb}MB"
    
    # 上传合约
    local upload_result=$(neutrond tx wasm store "$wasm_file" \
        --from "$ADMIN_ADDRESS" \
        --chain-id "$CHAIN_ID" \
        --node "$NODE" \
        --gas auto \
        --gas-adjustment "$GAS_ADJUSTMENT" \
        --gas-prices "$GAS_PRICES" \
        --keyring-backend "$KEYRING_BACKEND" \
        --yes \
        --output json)
    
    if [ $? -ne 0 ]; then
        log_error "合约上传失败: $contract_name"
        return 1
    fi
    
    # 提取代码ID
    local code_id=$(echo "$upload_result" | jq -r '.logs[0].events[] | select(.type == "store_code") | .attributes[] | select(.key == "code_id") | .value')
    
    if [ "$code_id" = "null" ] || [ -z "$code_id" ]; then
        log_error "无法提取代码ID: $contract_name"
        return 1
    fi
    
    log_info "合约上传成功: $contract_name (代码ID: $code_id)"
    echo "$code_id" > "$SCRIPT_DIR/.${contract_name}_code_id"
    
    return 0
}

# 实例化合约
instantiate_contract() {
    local contract_name="$1"
    local code_id="$2"
    local init_msg="$3"
    local label="$4"
    
    log_info "实例化合约: $contract_name"
    
    local instantiate_result=$(neutrond tx wasm instantiate "$code_id" "$init_msg" \
        --from "$ADMIN_ADDRESS" \
        --chain-id "$CHAIN_ID" \
        --node "$NODE" \
        --gas auto \
        --gas-adjustment "$GAS_ADJUSTMENT" \
        --gas-prices "$GAS_PRICES" \
        --keyring-backend "$KEYRING_BACKEND" \
        --label "$label" \
        --yes \
        --output json)
    
    if [ $? -ne 0 ]; then
        log_error "合约实例化失败: $contract_name"
        return 1
    fi
    
    # 提取合约地址
    local contract_addr=$(echo "$instantiate_result" | jq -r '.logs[0].events[] | select(.type == "instantiate") | .attributes[] | select(.key == "_contract_address") | .value')
    
    if [ "$contract_addr" = "null" ] || [ -z "$contract_addr" ]; then
        log_error "无法提取合约地址: $contract_name"
        return 1
    fi
    
    log_info "合约实例化成功: $contract_name (地址: $contract_addr)"
    echo "$contract_addr" > "$SCRIPT_DIR/.${contract_name}_address"
    
    return 0
}

# 部署治理合约
deploy_governance() {
    log_info "部署治理合约..."
    
    local wasm_file="$PROJECT_ROOT/target/wasm32-unknown-unknown/release/luckee_governance.wasm"
    
    if [ ! -f "$wasm_file" ]; then
        log_error "治理合约 WASM 文件不存在: $wasm_file"
        return 1
    fi
    
    # 上传合约
    if ! upload_contract "governance" "$wasm_file"; then
        return 1
    fi
    
    # 读取代码ID
    local code_id=$(cat "$SCRIPT_DIR/.governance_code_id")
    
    # 实例化参数
    local init_msg='{
        "admin": "'$ADMIN_ADDRESS'",
        "proposal_deposit": "10000000",
        "voting_period": 604800,
        "quorum": "0.2",
        "threshold": "0.5"
    }'
    
    # 实例化合约
    if ! instantiate_contract "governance" "$code_id" "$init_msg" "Luckee DAO Governance Mainnet"; then
        return 1
    fi
    
    return 0
}

# 部署代币经济合约
deploy_tokenomics() {
    log_info "部署代币经济合约..."
    
    local wasm_file="$PROJECT_ROOT/target/wasm32-unknown-unknown/release/luckee_tokenomics.wasm"
    
    if [ ! -f "$wasm_file" ]; then
        log_error "代币经济合约 WASM 文件不存在: $wasm_file"
        return 1
    fi
    
    # 上传合约
    if ! upload_contract "tokenomics" "$wasm_file"; then
        return 1
    fi
    
    # 读取代码ID
    local code_id=$(cat "$SCRIPT_DIR/.tokenomics_code_id")
    
    # 实例化参数
    local init_msg='{
        "admin": "'$ADMIN_ADDRESS'",
        "token_name": "Luckee Token",
        "token_symbol": "LUCKEE",
        "decimals": 6,
        "initial_supply": "1000000000000",
        "max_supply": "10000000000000"
    }'
    
    # 实例化合约
    if ! instantiate_contract "tokenomics" "$code_id" "$init_msg" "Luckee DAO Tokenomics Mainnet"; then
        return 1
    fi
    
    return 0
}

# 部署投票系统合约
deploy_voting() {
    log_info "部署投票系统合约..."
    
    local wasm_file="$PROJECT_ROOT/target/wasm32-unknown-unknown/release/luckee_voting_system.wasm"
    
    if [ ! -f "$wasm_file" ]; then
        log_error "投票系统合约 WASM 文件不存在: $wasm_file"
        return 1
    fi
    
    # 上传合约
    if ! upload_contract "voting" "$wasm_file"; then
        return 1
    fi
    
    # 读取代码ID
    local code_id=$(cat "$SCRIPT_DIR/.voting_code_id")
    
    # 实例化参数
    local init_msg='{
        "admin": "'$ADMIN_ADDRESS'",
        "voting_period": 604800,
        "min_participants": 10,
        "max_participants": 10000
    }'
    
    # 实例化合约
    if ! instantiate_contract "voting" "$code_id" "$init_msg" "Luckee DAO Voting System Mainnet"; then
        return 1
    fi
    
    return 0
}

# 生成部署报告
generate_report() {
    log_info "生成部署报告..."
    
    local report_file="$SCRIPT_DIR/deployment-report-mainnet-$(date +%Y%m%d-%H%M%S).json"
    
    cat > "$report_file" << EOF
{
    "network": "mainnet",
    "chain_id": "$CHAIN_ID",
    "node": "$NODE",
    "admin_address": "$ADMIN_ADDRESS",
    "deployment_time": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
    "contracts": {
EOF

    # 添加合约信息
    local contracts=("governance" "tokenomics" "voting")
    local first=true
    
    for contract in "${contracts[@]}"; do
        local code_id_file="$SCRIPT_DIR/.${contract}_code_id"
        local addr_file="$SCRIPT_DIR/.${contract}_address"
        
        if [ -f "$code_id_file" ] && [ -f "$addr_file" ]; then
            local code_id=$(cat "$code_id_file")
            local address=$(cat "$addr_file")
            
            if [ "$first" = true ]; then
                first=false
            else
                echo "," >> "$report_file"
            fi
            
            cat >> "$report_file" << EOF
        "$contract": {
            "code_id": "$code_id",
            "address": "$address"
        }
EOF
        fi
    done
    
    cat >> "$report_file" << EOF
    }
}
EOF

    log_info "部署报告已生成: $report_file"
}

# 清理临时文件
cleanup() {
    log_info "清理临时文件..."
    rm -f "$SCRIPT_DIR"/.${contract}_code_id "$SCRIPT_DIR"/.${contract}_address
}

# 主函数
main() {
    log_info "开始部署 Luckee DAO 到 Neutron 主网..."
    
    # 加载配置
    load_config
    
    # 安全检查
    security_check
    
    # 检查依赖
    check_dependencies
    
    # 检查网络
    check_network
    
    # 检查密钥
    check_keys
    
    # 检查余额
    check_balance
    
    # 编译合约
    build_contracts
    
    # 部署合约
    local deploy_success=true
    
    if ! deploy_governance; then
        deploy_success=false
    fi
    
    if ! deploy_tokenomics; then
        deploy_success=false
    fi
    
    if ! deploy_voting; then
        deploy_success=false
    fi
    
    # 生成报告
    generate_report
    
    if [ "$deploy_success" = true ]; then
        log_info "所有合约部署成功！"
        log_info "请查看部署报告了解详细信息"
        log_warn "请妥善保存合约地址和代码ID"
    else
        log_error "部分合约部署失败，请检查日志"
        exit 1
    fi
}

# 信号处理
trap cleanup EXIT

# 运行主函数
main "$@"
