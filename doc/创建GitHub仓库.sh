#!/bin/bash

# Script to create GitHub repositories and push code
# You'll need to manually create the repositories on GitHub first

echo "=== Luckee DAO Projects GitHub Setup ==="
echo ""
echo "Please follow these steps:"
echo ""
echo "1. Go to https://github.com/new and create the following repositories:"
echo "   - dd-registry-cw"
echo "   - decentralized_decision"
echo "   - decentralized_decision_frontend"
echo "   - decentralized_decision_vote"
echo "   - luckee-executors"
echo "   - luckee-governance"
echo "   - luckee-question-nft"
echo "   - luckee-security"
echo "   - luckee-storage"
echo "   - luckee-tokenomics"
echo "   - luckee-voting-system"
echo ""
echo "2. For each repository, make sure to:"
echo "   - Set it as Public or Private (your choice)"
echo "   - Do NOT initialize with README, .gitignore, or license"
echo "   - Copy the repository URL (e.g., https://github.com/yourusername/repo-name.git)"
echo ""
echo "3. After creating all repositories, run this script with the GitHub username:"
echo "   ./create_github_repos.sh YOUR_GITHUB_USERNAME"
echo ""

if [ $# -eq 0 ]; then
    echo "Error: Please provide your GitHub username as an argument"
    echo "Usage: $0 YOUR_GITHUB_USERNAME"
    exit 1
fi

GITHUB_USERNAME=$1
BASE_DIR="/home/lc/luckee_dao"

# Array of project directories
PROJECTS=(
    "dd-registry-cw"
    "decentralized_decision"
    "decentralized_decision_frontend"
    "decentralized_decision_vote"
    "luckee-executors"
    "luckee-governance"
    "luckee-question-nft"
    "luckee-security"
    "luckee-storage"
    "luckee-tokenomics"
    "luckee-voting-system"
)

echo "Setting up repositories for GitHub user: $GITHUB_USERNAME"
echo ""

for project in "${PROJECTS[@]}"; do
    echo "=== Setting up $project ==="
    cd "$BASE_DIR/$project"
    
    # Add remote origin
    git remote add origin "https://github.com/$GITHUB_USERNAME/$project.git"
    
    # Rename branch to main (GitHub default)
    git branch -M main
    
    # Push to GitHub
    echo "Pushing $project to GitHub..."
    git push -u origin main
    
    if [ $? -eq 0 ]; then
        echo "✅ Successfully pushed $project"
    else
        echo "❌ Failed to push $project"
        echo "   Make sure the repository exists on GitHub and you have push access"
    fi
    
    echo ""
done

echo "=== Setup Complete ==="
echo "All projects have been pushed to GitHub repositories."
echo "You can now access them at:"
echo "https://github.com/$GITHUB_USERNAME/[project-name]"
