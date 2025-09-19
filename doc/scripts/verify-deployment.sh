#!/bin/bash

# 合约部署验证脚本
# 用于验证 Neutron 链上的合约部署状态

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
合约部署验证脚本

用法: $0 [选项]

选项:
    --network <network>     指定网络 (testnet/mainnet)
    --config <file>         指定配置文件
    --contract <name>       指定要验证的合约
    --address <addr>        指定合约地址
    --code-id <id>          指定代码ID
    --help                  显示此帮助信息

示例:
    $0 --network testnet
    $0 --network mainnet --contract governance
    $0 --address neutron1abc123...
    $0 --code-id 123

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
            --code-id)
                CODE_ID="$2"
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

# 验证网络连接
verify_network() {
    log_info "验证网络连接..."
    
    if [ -z "$NODE" ]; then
        log_error "未设置 NODE 环境变量"
        exit 1
    fi
    
    if ! curl -s --connect-timeout 10 "$NODE" > /dev/null; then
        log_error "无法连接到节点: $NODE"
        exit 1
    fi
    
    # 检查链状态
    local chain_status=$(neutrond status --node "$NODE" 2>/dev/null || echo "{}")
    local chain_id=$(echo "$chain_status" | jq -r '.node_info.network // "unknown"')
    
    log_info "网络连接正常 (链ID: $chain_id)"
}

# 验证代码ID
verify_code_id() {
    local code_id="$1"
    
    if [ -z "$code_id" ]; then
        log_error "代码ID不能为空"
        return 1
    fi
    
    log_info "验证代码ID: $code_id"
    
    local code_info=$(neutrond query wasm code "$code_id" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -ne 0 ]; then
        log_error "代码ID验证失败: $code_id"
        return 1
    fi
    
    local creator=$(echo "$code_info" | jq -r '.creator // "unknown"')
    local instantiate_permission=$(echo "$code_info" | jq -r '.instantiate_permission // "unknown"')
    
    log_info "代码ID验证成功"
    log_debug "创建者: $creator"
    log_debug "实例化权限: $instantiate_permission"
    
    return 0
}

# 验证合约地址
verify_contract_address() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_error "合约地址不能为空"
        return 1
    fi
    
    log_info "验证合约地址: $contract_addr"
    
    # 检查地址格式
    if [[ ! "$contract_addr" =~ ^neutron1[a-z0-9]{38}$ ]]; then
        log_error "无效的地址格式: $contract_addr"
        return 1
    fi
    
    # 查询合约信息
    local contract_info=$(neutrond query wasm contract "$contract_addr" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -ne 0 ]; then
        log_error "合约地址验证失败: $contract_addr"
        return 1
    fi
    
    local code_id=$(echo "$contract_info" | jq -r '.code_id // "unknown"')
    local creator=$(echo "$contract_info" | jq -r '.creator // "unknown"')
    local admin=$(echo "$contract_info" | jq -r '.admin // "none"')
    local label=$(echo "$contract_info" | jq -r '.label // "unknown"')
    
    log_info "合约地址验证成功"
    log_debug "代码ID: $code_id"
    log_debug "创建者: $creator"
    log_debug "管理员: $admin"
    log_debug "标签: $label"
    
    return 0
}

# 测试合约查询
test_contract_queries() {
    local contract_addr="$1"
    local contract_name="$2"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过合约查询测试: 未提供合约地址"
        return 0
    fi
    
    log_info "测试合约查询: $contract_name"
    
    # 测试基本查询
    local queries=(
        '{"get_config": {}}'
        '{"get_contract_stats": {}}'
    )
    
    for query in "${queries[@]}"; do
        log_debug "执行查询: $query"
        
        local result=$(neutrond query wasm contract-state smart "$contract_addr" \
            "$query" \
            --node "$NODE" \
            --output json 2>/dev/null)
        
        if [ $? -eq 0 ]; then
            log_debug "查询成功"
            echo "$result" | jq '.' 2>/dev/null || echo "$result"
        else
            log_warn "查询失败: $query"
        fi
    done
}

# 验证治理合约
verify_governance_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过治理合约验证: 未提供合约地址"
        return 0
    fi
    
    log_info "验证治理合约..."
    
    # 查询治理配置
    local config_query='{"get_config": {}}'
    local config_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        "$config_query" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "治理合约配置查询成功"
        echo "$config_result" | jq '.'
    else
        log_warn "治理合约配置查询失败"
    fi
    
    # 查询提案列表
    local proposals_query='{"list_proposals": {"limit": 10}}'
    local proposals_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        "$proposals_query" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "治理合约提案查询成功"
        echo "$proposals_result" | jq '.'
    else
        log_warn "治理合约提案查询失败"
    fi
}

# 验证代币经济合约
verify_tokenomics_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过代币经济合约验证: 未提供合约地址"
        return 0
    fi
    
    log_info "验证代币经济合约..."
    
    # 查询代币信息
    local token_info_query='{"get_token_info": {}}'
    local token_info_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        "$token_info_query" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "代币信息查询成功"
        echo "$token_info_result" | jq '.'
    else
        log_warn "代币信息查询失败"
    fi
    
    # 查询余额
    local balance_query='{"balance": {"address": "'$ADMIN_ADDRESS'"}}'
    local balance_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        "$balance_query" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "余额查询成功"
        echo "$balance_result" | jq '.'
    else
        log_warn "余额查询失败"
    fi
}

# 验证投票系统合约
verify_voting_contract() {
    local contract_addr="$1"
    
    if [ -z "$contract_addr" ]; then
        log_warn "跳过投票系统合约验证: 未提供合约地址"
        return 0
    fi
    
    log_info "验证投票系统合约..."
    
    # 查询投票配置
    local config_query='{"get_config": {}}'
    local config_result=$(neutrond query wasm contract-state smart "$contract_addr" \
        "$config_query" \
        --node "$NODE" \
        --output json 2>/dev/null)
    
    if [ $? -eq 0 ]; then
        log_info "投票系统配置查询成功"
        echo "$config_result" | jq '.'
    else
        log_warn "投票系统配置查询失败"
    fi
}

# 生成验证报告
generate_verification_report() {
    local report_file="$SCRIPT_DIR/verification-report-$(date +%Y%m%d-%H%M%S).json"
    
    log_info "生成验证报告: $report_file"
    
    cat > "$report_file" << EOF
{
    "verification_time": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
    "network": "${NETWORK:-unknown}",
    "node": "${NODE:-unknown}",
    "admin_address": "${ADMIN_ADDRESS:-unknown}",
    "verification_results": {
EOF

    # 这里可以添加具体的验证结果
    cat >> "$report_file" << EOF
        "status": "completed"
    }
}
EOF

    log_info "验证报告已生成: $report_file"
}

# 主函数
main() {
    log_info "开始合约部署验证..."
    
    # 解析参数
    parse_args "$@"
    
    # 加载配置
    load_config
    
    # 检查依赖
    check_dependencies
    
    # 验证网络
    verify_network
    
    # 验证代码ID（如果提供）
    if [ -n "$CODE_ID" ]; then
        verify_code_id "$CODE_ID"
    fi
    
    # 验证合约地址（如果提供）
    if [ -n "$CONTRACT_ADDRESS" ]; then
        verify_contract_address "$CONTRACT_ADDRESS"
        
        # 测试合约查询
        test_contract_queries "$CONTRACT_ADDRESS" "${CONTRACT_NAME:-unknown}"
        
        # 根据合约类型进行特定验证
        case "$CONTRACT_NAME" in
            "governance")
                verify_governance_contract "$CONTRACT_ADDRESS"
                ;;
            "tokenomics")
                verify_tokenomics_contract "$CONTRACT_ADDRESS"
                ;;
            "voting")
                verify_voting_contract "$CONTRACT_ADDRESS"
                ;;
        esac
    fi
    
    # 生成验证报告
    generate_verification_report
    
    log_info "验证完成！"
}

# 运行主函数
main "$@"
