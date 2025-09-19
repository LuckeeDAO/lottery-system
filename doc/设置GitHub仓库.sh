#!/bin/bash

# LuckeeDAO项目GitHub仓库创建和推送脚本
# 此脚本将自动创建所有项目的GitHub仓库并推送代码
# 支持独立仓库分离和传统项目结构
#
# 使用方法:
#   ./设置GitHub仓库.sh                    # 交互式模式
#   ./设置GitHub仓库.sh 1                  # 抽奖系统项目模式
#   ./设置GitHub仓库.sh 2                  # 传统项目模式
#   ./设置GitHub仓库.sh 3                  # 全部模式
#
# 模式说明:
#   1) 抽奖系统项目 - 处理新的抽奖系统相关项目
#   2) 传统项目模式 - 处理现有的LuckeeDAO项目
#   3) 全部模式 - 处理所有项目
#
# 所有项目统一使用 LuckeeDAO 组织地址

echo "=== LuckeeDAO项目GitHub仓库设置 ==="
echo ""

# 检查GitHub CLI是否安装
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI (gh) 未安装，正在安装..."
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt update
    sudo apt install gh -y
fi

# 检查GitHub CLI认证状态
if ! gh auth status &> /dev/null; then
    echo "❌ 请先登录GitHub CLI:"
    echo "   运行: gh auth login"
    echo "   选择: GitHub.com"
    echo "   协议: SSH"
    exit 1
fi

# 所有项目列表（统一使用LuckeeDAO组织）
declare -A all_projects=(
    # 抽奖系统相关项目
    ["reward-types"]="LuckeeDAO/reward-types"
    ["reward-nft-contract"]="LuckeeDAO/reward-nft-contract"
    ["small-scale-single-target-contract"]="LuckeeDAO/single-target-lottery-contract"
    ["lottery-system"]="LuckeeDAO/lottery-system"
    
    # 传统项目
    ["dd-registry-cw"]="LuckeeDAO/dd-registry-cw"
    ["decentralized_decision"]="LuckeeDAO/decentralized_decision"
    ["decentralized_decision_frontend"]="LuckeeDAO/decentralized_decision_frontend"
    ["decentralized_decision_vote"]="LuckeeDAO/decentralized_decision_vote"
    ["luckee-executors"]="LuckeeDAO/luckee-executors"
    ["luckee-governance"]="LuckeeDAO/luckee-governance"
    ["luckee-question-nft"]="LuckeeDAO/luckee-question-nft"
    ["luckee-security"]="LuckeeDAO/luckee-security"
    ["luckee-storage"]="LuckeeDAO/luckee-storage"
    ["luckee-tokenomics"]="LuckeeDAO/luckee-tokenomics"
    ["luckee-voting-system"]="LuckeeDAO/luckee-voting-system"
)

BASE_DIR="/home/lc/luckee_dao"

# 元仓库处理函数
handle_meta_repository() {
    local project="$1"
    local repo_name="$2"
    
    echo "📦 创建元仓库: $project"
    
    # 创建临时目录
    local temp_dir="/tmp/luckee-dao-meta-repo"
    mkdir -p "$temp_dir"
    cd "$temp_dir"
    
    # 克隆或创建元仓库
    if gh repo view "$repo_name" &> /dev/null; then
        echo "✅ 元仓库已存在: $repo_name"
        git clone "https://github.com/$repo_name.git" "$project"
        cd "$project"
    else
        echo "📦 创建元仓库: $repo_name"
        if gh repo create "$repo_name" --public --description "抽奖系统元仓库 - 统一管理所有抽奖系统相关仓库" --clone=false; then
            echo "✅ 成功创建元仓库: $repo_name"
            git init "$project"
            cd "$project"
            git remote add origin "https://github.com/$repo_name.git"
        else
            echo "❌ 创建元仓库失败: $repo_name"
            return 1
        fi
    fi
    
    # 复制根目录文件
    cp "$BASE_DIR/README.md" .
    cp -r "$BASE_DIR/doc" .
    
    # 添加子模块（如果其他仓库已存在）
    echo "🔗 添加子模块..."
    if gh repo view "luckee-dao/reward-types" &> /dev/null; then
        git submodule add "https://github.com/luckee-dao/reward-types.git" reward-types
    fi
    if gh repo view "luckee-dao/reward-nft-contract" &> /dev/null; then
        git submodule add "https://github.com/luckee-dao/reward-nft-contract.git" reward-nft-contract
    fi
    if gh repo view "luckee-dao/single-target-lottery-contract" &> /dev/null; then
        git submodule add "https://github.com/luckee-dao/single-target-lottery-contract.git" single-target-lottery-contract
    fi
    
    # 提交并推送
    git add .
    git commit -m "Initial commit: Lottery system meta-repository

- 统一管理所有抽奖系统相关仓库
- 包含子模块引用
- 完整的项目文档
- 独立仓库部署指南"
    
    git push -u origin main
    echo "✅ 成功推送元仓库: $project"
    
    # 清理临时目录
    cd "$BASE_DIR"
    rm -rf "$temp_dir"
}

# 选择处理模式
# 支持命令行参数
if [ $# -eq 0 ]; then
    echo "请选择处理模式："
    echo "1) 抽奖系统项目 - 处理新的抽奖系统相关项目"
    echo "2) 传统项目 - 处理现有的LuckeeDAO项目"
    echo "3) 全部模式 - 处理所有项目"
    echo ""
    read -p "请输入选择 (1-3): " mode
else
    mode="$1"
    echo "使用命令行参数: $mode"
fi

# 定义抽奖系统项目列表
lottery_projects=("reward-types" "reward-nft-contract" "small-scale-single-target-contract" "lottery-system")

# 定义传统项目列表
legacy_projects=("dd-registry-cw" "decentralized_decision" "decentralized_decision_frontend" "decentralized_decision_vote" "luckee-executors" "luckee-governance" "luckee-question-nft" "luckee-security" "luckee-storage" "luckee-tokenomics" "luckee-voting-system")

case $mode in
    1)
        echo "=== 抽奖系统项目模式 ==="
        projects=("${lottery_projects[@]}")
        project_repos=()
        for project in "${lottery_projects[@]}"; do
            project_repos+=("${all_projects[$project]}")
        done
        ;;
    2)
        echo "=== 传统项目模式 ==="
        projects=("${legacy_projects[@]}")
        project_repos=()
        for project in "${legacy_projects[@]}"; do
            project_repos+=("${all_projects[$project]}")
        done
        ;;
    3)
        echo "=== 全部模式 ==="
        projects=("${!all_projects[@]}")
        project_repos=("${all_projects[@]}")
        ;;
    *)
        echo "❌ 无效选择，退出"
        exit 1
        ;;
esac

echo "开始处理项目..."
echo ""

# 处理每个项目
for i in "${!projects[@]}"; do
    project="${projects[$i]}"
    repo_name="${project_repos[$i]}"
    echo "=== 处理项目: $project ==="
    
    # 特殊处理：lottery-system 是元仓库，需要特殊处理
    if [ "$project" = "lottery-system" ]; then
        echo "📦 处理元仓库: $project"
        handle_meta_repository "$project" "$repo_name"
        continue
    fi
    
    # 检查项目目录是否存在
    if [ ! -d "$BASE_DIR/$project" ]; then
        echo "❌ 项目目录不存在: $project"
        continue
    fi
    
    cd "$BASE_DIR/$project"
    
    # 检查是否已经是git仓库
    if [ ! -d ".git" ]; then
        echo "❌ 不是git仓库: $project"
        continue
    fi
    
    # 确保有提交
    if [ -z "$(git log --oneline 2>/dev/null)" ]; then
        echo "📝 添加所有文件并创建初始提交..."
        git add .
        git commit -m "初始化提交"
    fi
    
    # 重命名分支为main（如果当前不是main）
    current_branch=$(git branch --show-current)
    if [ "$current_branch" != "main" ]; then
        echo "🔄 重命名分支从 $current_branch 到 main..."
        git branch -M main
    fi
    
    # 检查GitHub仓库是否存在
    echo "🔍 检查GitHub仓库是否存在: $repo_name"
    
    if gh repo view "$repo_name" &> /dev/null; then
        echo "✅ 仓库已存在: $repo_name"
    else
        echo "📦 创建GitHub仓库: $repo_name"
        # 根据项目类型设置不同的描述
        case $project in
            "reward-types")
                description="奖品类型库 - 为抽奖系统提供统一的类型定义"
                ;;
            "reward-nft-contract")
                description="奖品NFT合约 - 独立的奖品NFT铸造和管理服务"
                ;;
            "single-target-lottery-contract")
                description="单目标抽奖合约 - 小规模单目标决策智能合约"
                ;;
            *)
                description="LuckeeDAO $project 项目"
                ;;
        esac
        
        if gh repo create "$repo_name" --public --description "$description" --clone=false; then
            echo "✅ 成功创建仓库: $repo_name"
        else
            echo "❌ 创建仓库失败: $repo_name"
            continue
        fi
    fi
    
    # 设置远程仓库
    echo "🔗 设置远程仓库..."
    git remote remove origin 2>/dev/null || true
    git remote add origin "https://github.com/$repo_name.git"
    
    # 推送到GitHub
    echo "📤 推送到GitHub..."
    if git push -u origin main; then
        echo "✅ 成功推送 $project 到 GitHub"
    else
        echo "❌ 推送失败 $project - 请检查权限设置"
        echo "   仓库地址: git@github.com:$repo_name.git"
    fi
    
    echo ""
done

echo "=== 设置完成 ==="
echo ""
echo "所有项目已处理完成。如果某些项目推送失败，请确保："
echo "1. GitHub CLI已正确认证 (gh auth login)"
echo "2. SSH密钥已正确配置"
echo "3. 有推送权限到相应的GitHub组织"
echo ""

# 显示创建的仓库地址
echo "📋 创建的仓库地址："
for i in "${!projects[@]}"; do
    project="${projects[$i]}"
    repo_name="${project_repos[$i]}"
    echo "  $project: https://github.com/$repo_name"
done

echo ""
echo "🎉 独立仓库分离完成！"
echo ""
echo "📚 下一步操作："
echo "1. 检查各仓库的内容是否正确"
echo "2. 更新各仓库的依赖关系（如需要）"
echo "3. 设置各仓库的CI/CD"
echo "4. 更新文档和README"
echo ""
echo "📖 详细说明请参考："
echo "  - doc/独立仓库分离指南.md"
echo "  - doc/独立仓库部署详细指南.md"
