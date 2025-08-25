#!/usr/bin/env bash

# Installation script for ZSH Predict Command Plugin

echo "Installing ZSH Predict Command Plugin..."

# 检测shell类型
CURRENT_SHELL=$(basename "$SHELL")
PLUGIN_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_NAME="zsh-predict-command"

# Oh My Zsh安装函数
install_for_oh_my_zsh() {
    echo "Installing for Oh My Zsh..."
    
    # 检查Oh My Zsh是否安装
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        echo "Oh My Zsh not found at ~/.oh-my-zsh"
        echo "Please install Oh My Zsh first: https://ohmyz.sh/"
        return 1
    fi
    
    # Oh My Zsh自定义插件目录
    OH_MY_ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    TARGET_DIR="$OH_MY_ZSH_CUSTOM/plugins/$PLUGIN_NAME"
    
    # 创建插件目录
    echo "Creating plugin directory at $TARGET_DIR..."
    mkdir -p "$TARGET_DIR"
    
    # 复制插件文件
    echo "Copying plugin files..."
    cp "$PLUGIN_DIR/predict-command.plugin.zsh" "$TARGET_DIR/${PLUGIN_NAME}.plugin.zsh"
    cp "$PLUGIN_DIR/zsh-predict-command.plugin.zsh" "$TARGET_DIR/" 2>/dev/null || true
    cp "$PLUGIN_DIR/README.md" "$TARGET_DIR/README.md" 2>/dev/null || true
    
    # 检查.zshrc中的plugins配置
    if ! grep -q "^plugins=.*$PLUGIN_NAME" "$HOME/.zshrc"; then
        echo ""
        echo "To activate the plugin, add '$PLUGIN_NAME' to the plugins array in your ~/.zshrc:"
        echo ""
        echo "  plugins=(... $PLUGIN_NAME)"
        echo ""
        echo "Then restart your shell or run: source ~/.zshrc"
    else
        echo "Plugin already added to .zshrc plugins list"
    fi
    
    echo "Installation complete for Oh My Zsh!"
    echo "Plugin installed at: $TARGET_DIR"
}

# 标准ZSH安装函数
install_for_zsh() {
    echo "Installing for standard ZSH..."
    
    # 检查.zshrc文件
    if [[ ! -f "$HOME/.zshrc" ]]; then
        echo "Creating .zshrc..."
        touch "$HOME/.zshrc"
    fi
    
    # 检查是否已安装
    if grep -q "predict-command.plugin.zsh" "$HOME/.zshrc"; then
        echo "Plugin already installed in .zshrc"
    else
        echo "" >> "$HOME/.zshrc"
        echo "# ZSH Predict Command Plugin" >> "$HOME/.zshrc"
        echo "source $PLUGIN_DIR/predict-command.plugin.zsh" >> "$HOME/.zshrc"
        echo "Added to .zshrc"
    fi
    
    echo "Installation complete for ZSH!"
    echo "Please restart your shell or run: source ~/.zshrc"
}

# Bash安装函数
install_for_bash() {
    echo "Installing for Bash..."
    
    # 检查.bashrc文件
    if [[ ! -f "$HOME/.bashrc" ]]; then
        echo "Creating .bashrc..."
        touch "$HOME/.bashrc"
    fi
    
    # 检查是否已安装
    if grep -q "predict-command.bash" "$HOME/.bashrc"; then
        echo "Plugin already installed in .bashrc"
    else
        echo "" >> "$HOME/.bashrc"
        echo "# ZSH Predict Command Plugin" >> "$HOME/.bashrc"
        echo "source $PLUGIN_DIR/predict-command.bash" >> "$HOME/.bashrc"
        echo "Added to .bashrc"
    fi
    
    echo "Installation complete for Bash!"
    echo "Please restart your shell or run: source ~/.bashrc"
}

# 配置API密钥
setup_api_key() {
    echo ""
    echo "API Configuration:"
    echo "=================="
    
    if [[ -z "$ZSH_PREDICT_API_KEY" ]]; then
        echo "No ZSH_PREDICT_API_KEY found in environment."
        echo "Please add the following to your shell configuration file:"
        echo ""
        echo "export ZSH_PREDICT_API_KEY='your-api-key-here'"
        echo ""
        echo "You can also configure:"
        echo "export ZSH_PREDICT_API_URL='your-api-url'  # Default: https://api.openai.com/v1/chat/completions"
        echo "export ZSH_PREDICT_MODEL='your-model-name'  # Default: gpt-3.5-turbo"
    else
        echo "ZSH_PREDICT_API_KEY found in environment."
    fi
}

# 主安装流程
echo "Detected shell: $CURRENT_SHELL"
echo ""
echo "Please choose installation type:"
echo "1) Oh My Zsh (recommended for ZSH users)"
echo "2) Standard ZSH"
echo "3) Bash"
echo "4) Auto-detect"

read -p "Enter choice (1-4): " choice

case $choice in
    1)
        install_for_oh_my_zsh
        ;;
    2)
        install_for_zsh
        ;;
    3)
        install_for_bash
        ;;
    4)
        # 自动检测
        if [[ -d "$HOME/.oh-my-zsh" ]] && [[ "$CURRENT_SHELL" == "zsh" ]]; then
            echo "Oh My Zsh detected!"
            install_for_oh_my_zsh
        elif [[ "$CURRENT_SHELL" == "zsh" ]]; then
            install_for_zsh
        elif [[ "$CURRENT_SHELL" == "bash" ]]; then
            install_for_bash
        else
            echo "Could not auto-detect. Please choose manually."
            exit 1
        fi
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

# 设置API密钥
setup_api_key

echo ""
echo "=========================================="
echo "Installation complete!"
echo ""
echo "Usage:"
echo "  - Press Ctrl+P to get command predictions"
echo "  - Or run: predict-next-command"
echo ""
echo "Configuration:"
echo "  - History file: ~/.predict_cmd_history"
echo "  - Max history: 100 commands (configurable)"
echo ""
echo "For Oh My Zsh users:"
echo "  - Plugin location: ~/.oh-my-zsh/custom/plugins/zsh-predict-command"
echo "  - Add 'zsh-predict-command' to plugins array in ~/.zshrc"
echo "=========================================="