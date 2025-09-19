#!/bin/bash

# 合约测试脚本
# 用于测试 Neutron 链上的合约功能

set -e

# 配置变量
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE=""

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

# 显示帮助信息
show_help() {
    cat << EOF
合约测试脚本

用法: $0 [选项]

选项:
    --network <network>     指定网络 (testnet/mainnet)
    --config <file>         指定配置文件
    --contract <name>       指定要测试的合约
    --address <addr>        指定合约地址
    --help                  显示此帮助信息

示例:
    $0 --network testnet
    $0 --network mainnet --contract governance
    $0 --address neutron1abc123...

EOF
}

# 解析命令行参数
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --network)
                NETWORK="$2"
                shift 2
                ;;
            --config)
                CONFIG_FILE="$2"
                shift 2
                ;;
            --contract)
                CONTRACT_NAME="$2"
                shift 2
                ;;
            --address)
                CONTRACT_ADDRESS="$2"
                shift 2
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                log_error "未知参数: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# 加载配置
load_config() {
    if [ -n "$CONFIG_FILE" ] && [ -f "$CONFIG_FILE" ]; then
        log_info "加载配置文件: $CONFIG_FILE"
        source "$CONFIG_FILE"
    elif [ -n "$NETWORK" ]; then
        local config_file="$SCRIPT_DIR/config/${NETWORK}.env"
        if [ -f "$config_file" ]; then
            log_info "加载网络配置: $config_file"
            source "$config_file"
        else
            log_warn "配置文件不存在: $config_file"
        fi
    else
        log_warn "未指定配置文件或网络"
    fi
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
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "缺少依赖: ${missing_deps[*]}"
        exit 1
    fi
    
    log_info "依赖检查完成"
}

# 测试治理合约
test_governance_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过治理合约测试: 未提供合约地址"
        return 0
    fi
    
    log_info "测试治理合约: $contract_addr"
    
    # 测试查询配置
    log_info "测试查询配置..."
    local config_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"get_config": {}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "配置查询成功"
        echo "$config_result" | jq '.'
    else
        log_error "配置查询失败"
        return 1
    fi
    
    # 测试创建提案
    log_info "测试创建提案..."
    local create_proposal_msg='{
        "create_proposal": {
            "title": "Test Proposal",
            "description": "This is a test proposal",
            "proposal_type": "text",
            "expiration": 86400
        }
    }'
    
    local proposal_result=$(neutrond tx wasm execute "$contract_addr" "$create_proposal_msg" \
        --from "$ADMIN_ADDRESS" \
        --chain-id "$CHAIN_ID" \
        --node "$NODE" \
        --gas auto \
        --gas-adjustment "$GAS_ADJUSTMENT" \
        --gas-prices "$GAS_PRICES" \
        --keyring-backend "$KEYRING_BACKEND" \
        --yes \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "提案创建成功"
        echo "$proposal_result" | jq '.'
    else
        log_warn "提案创建失败（可能是权限问题）"
    fi
    
    # 测试查询提案列表
    log_info "测试查询提案列表..."
    local proposals_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"list_proposals": {"limit": 10}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "提案列表查询成功"
        echo "$proposals_result" | jq '.'
    else
        log_warn "提案列表查询失败"
    fi
}

# 测试代币经济合约
test_tokenomics_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过代币经济合约测试: 未提供合约地址"
        return 0
    fi
    
    log_info "测试代币经济合约: $contract_addr"
    
    # 测试查询代币信息
    log_info "测试查询代币信息..."
    local token_info_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"get_token_info": {}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "代币信息查询成功"
        echo "$token_info_result" | jq '.'
    else
        log_error "代币信息查询失败"
        return 1
    fi
    
    # 测试查询余额
    log_info "测试查询余额..."
    local balance_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"balance": {"address": "'$ADMIN_ADDRESS'"}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "余额查询成功"
        echo "$balance_result" | jq '.'
    else
        log_warn "余额查询失败"
    fi
    
    # 测试转账（如果支持）
    log_info "测试转账功能..."
    local transfer_msg='{
        "transfer": {
            "recipient": "'$ADMIN_ADDRESS'",
            "amount": "1000000"
        }
    }'
    
    local transfer_result=$(neutrond tx wasm execute "$contract_addr" "$transfer_msg" \
        --from "$ADMIN_ADDRESS" \
        --chain-id "$CHAIN_ID" \
        --node "$NODE" \
        --gas auto \
        --gas-adjustment "$GAS_ADJUSTMENT" \
        --gas-prices "$GAS_PRICES" \
        --keyring-backend "$KEYRING_BACKEND" \
        --yes \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "转账成功"
        echo "$transfer_result" | jq '.'
    else
        log_warn "转账失败（可能是权限问题或余额不足）"
    fi
}

# 测试投票系统合约
test_voting_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过投票系统合约测试: 未提供合约地址"
        return 0
    fi
    
    log_info "测试投票系统合约: $contract_addr"
    
    # 测试查询配置
    log_info "测试查询配置..."
    local config_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"get_config": {}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "配置查询成功"
        echo "$config_result" | jq '.'
    else
        log_error "配置查询失败"
        return 1
    fi
    
    # 测试创建投票
    log_info "测试创建投票..."
    local create_vote_msg='{
        "create_vote": {
            "title": "Test Vote",
            "description": "This is a test vote",
            "options": ["Option A", "Option B", "Option C"],
            "duration": 3600
        }
    }'
    
    local vote_result=$(neutrond tx wasm execute "$contract_addr" "$create_vote_msg" \
        --from "$ADMIN_ADDRESS" \
        --chain-id "$CHAIN_ID" \
        --node "$NODE" \
        --gas auto \
        --gas-adjustment "$GAS_ADJUSTMENT" \
        --gas-prices "$GAS_PRICES" \
        --keyring-backend "$KEYRING_BACKEND" \
        --yes \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "投票创建成功"
        echo "$vote_result" | jq '.'
    else
        log_warn "投票创建失败（可能是权限问题）"
    fi
    
    # 测试查询投票列表
    log_info "测试查询投票列表..."
    local votes_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        '{"list_votes": {"limit": 10}}' \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "投票列表查询成功"
        echo "$votes_result" | jq '.'
    else
        log_warn "投票列表查询失败"
    fi
}

# 生成测试报告
generate_test_report() {
    local report_file="$SCRIPT_DIR/test-report-$(date +%Y%m%d-%H%M%S).json"
    
    log_info "生成测试报告: $report_file"
    
    cat > "$report_file" << EOF
{
    "test_time": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
    "network": "${NETWORK:-unknown}",
    "node": "${NODE:-unknown}",
    "admin_address": "${ADMIN_ADDRESS:-unknown}",
    "test_results": {
        "status": "completed"
    }
}
EOF

    log_info "测试报告已生成: $report_file"
}

# 主函数
main() {
    log_info "开始合约功能测试..."
    
    # 解析参数
    parse_args "$@"
    
    # 加载配置
    load_config
    
    # 检查依赖
    check_dependencies
    
    # 根据合约类型进行测试
    case "$CONTRACT_NAME" in
        "governance")
            test_governance_contract "$CONTRACT_ADDRESS"
            ;;
        "tokenomics")
            test_tokenomics_contract "$CONTRACT_ADDRESS"
            ;;
        "voting")
            test_voting_contract "$CONTRACT_ADDRESS"
            ;;
        *)
            # 测试所有合约
            if [ -n "$CONTRACT_ADDRESS" ]; then
                test_governance_contract "$CONTRACT_ADDRESS"
                test_tokenomics_contract "$CONTRACT_ADDRESS"
                test_voting_contract "$CONTRACT_ADDRESS"
            else
                log_warn "未指定要测试的合约"
            fi
            ;;
    esac
    
    # 生成测试报告
    generate_test_report
    
    log_info "测试完成！"
}

# 运行主函数
main "$@"
