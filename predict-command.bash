#!/usr/bin/env bash

# Bash Command Prediction Plugin
# 使用历史命令和输出预测下一个命令

# 配置变量
export PREDICT_CMD_HISTORY_FILE="${HOME}/.predict_cmd_history"
export PREDICT_CMD_MAX_HISTORY=100
export PREDICT_CMD_API_KEY="${ZSH_PREDICT_API_KEY:-}"
export PREDICT_CMD_API_URL="${ZSH_PREDICT_API_URL:-https://api.openai.com/v1/chat/completions}"
export PREDICT_CMD_MODEL="${ZSH_PREDICT_MODEL:-gpt-3.5-turbo}"

# 初始化历史文件
[[ ! -f "$PREDICT_CMD_HISTORY_FILE" ]] && touch "$PREDICT_CMD_HISTORY_FILE"

# 捕获命令和输出的函数
__predict_cmd_capture() {
    local cmd="$1"
    local output="$2"
    local timestamp=$(date +%s)
    
    # 转义特殊字符
    cmd="${cmd//\\/\\\\}"
    cmd="${cmd//\"/\\\"}"
    output="${output//\\/\\\\}"
    output="${output//\"/\\\"}"
    output="${output//$'\n'/\\n}"
    
    # 写入历史文件（JSON格式）
    echo "{\"timestamp\":$timestamp,\"command\":\"$cmd\",\"output\":\"$output\"}" >> "$PREDICT_CMD_HISTORY_FILE"
    
    # 保持文件大小限制
    if [[ $(wc -l < "$PREDICT_CMD_HISTORY_FILE") -gt $PREDICT_CMD_MAX_HISTORY ]]; then
        tail -n $PREDICT_CMD_MAX_HISTORY "$PREDICT_CMD_HISTORY_FILE" > "${PREDICT_CMD_HISTORY_FILE}.tmp"
        mv "${PREDICT_CMD_HISTORY_FILE}.tmp" "$PREDICT_CMD_HISTORY_FILE"
    fi
}

# Bash的命令捕获（使用DEBUG trap）
__predict_cmd_debug_trap() {
    export __PREDICT_CMD_LAST_CMD="$BASH_COMMAND"
}

# PROMPT_COMMAND中捕获输出
__predict_cmd_prompt_command() {
    local last_exit_code=$?
    if [[ -n "$__PREDICT_CMD_LAST_CMD" ]] && [[ "$__PREDICT_CMD_LAST_CMD" != "__predict_cmd_prompt_command" ]]; then
        __predict_cmd_capture "$__PREDICT_CMD_LAST_CMD" "exit_code:$last_exit_code"
        unset __PREDICT_CMD_LAST_CMD
    fi
}

# 获取历史命令上下文
__predict_cmd_get_context() {
    local context=""
    local count=0
    
    # 读取最近的历史记录
    if [[ -f "$PREDICT_CMD_HISTORY_FILE" ]]; then
        while IFS= read -r line && [[ $count -lt 10 ]]; do
            context="${line}
${context}"
            ((count++))
        done < <(tail -n 10 "$PREDICT_CMD_HISTORY_FILE")
    fi
    
    # 添加当前目录信息
    context="${context}
Current directory: $(pwd)
Current time: $(date)"
    
    echo "$context"
}

# 调用LLM API预测命令
__predict_cmd_call_llm() {
    local context="$1"
    
    # 检查API密钥
    if [[ -z "$PREDICT_CMD_API_KEY" ]]; then
        echo "Error: Please set ZSH_PREDICT_API_KEY environment variable"
        return 1
    fi
    
    # 构建请求
    local prompt="Based on the following command history in a terminal session, predict the most likely next commands the user might want to run. Return up to 5 predictions as a simple numbered list.

History:
$context

Predictions:"
    
    # 转义JSON中的特殊字符
    prompt="${prompt//\\/\\\\}"
    prompt="${prompt//\"/\\\"}"
    prompt="${prompt//$'\n'/\\n}"
    
    local request_body="{
        \"model\": \"$PREDICT_CMD_MODEL\",
        \"messages\": [
            {\"role\": \"system\", \"content\": \"You are a command line assistant that predicts the next terminal commands based on history.\"},
            {\"role\": \"user\", \"content\": \"$prompt\"}
        ],
        \"temperature\": 0.7,
        \"max_tokens\": 200
    }"
    
    # 调用API
    local response=$(curl -s -X POST "$PREDICT_CMD_API_URL" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $PREDICT_CMD_API_KEY" \
        -d "$request_body" 2>/dev/null)
    
    # 解析响应
    if [[ -n "$response" ]]; then
        echo "$response" | grep -o '"content":"[^"]*"' | sed 's/"content":"//;s/"$//' | sed 's/\\n/\n/g'
    else
        echo "Error: Failed to get predictions"
        return 1
    fi
}

# 主预测函数
predict-next-command() {
    echo "Analyzing command history..."
    
    # 获取历史上下文
    local context=$(__predict_cmd_get_context)
    
    # 调用LLM获取预测
    local predictions=$(__predict_cmd_call_llm "$context")
    
    if [[ $? -ne 0 ]]; then
        echo "$predictions"
        return 1
    fi
    
    # 解析预测结果为数组
    local options=()
    while IFS= read -r line; do
        # 清理格式（移除编号等）
        line=$(echo "$line" | sed 's/^[0-9]*\.\s*//' | sed 's/^\s*//' | sed 's/\s*$//')
        [[ -n "$line" ]] && options+=("$line")
    done <<< "$predictions"
    
    # 如果没有预测结果
    if [[ ${#options[@]} -eq 0 ]]; then
        echo "No predictions available"
        return 1
    fi
    
    # 显示选项菜单
    echo ""
    echo "Predicted commands:"
    local i=1
    for opt in "${options[@]}"; do
        echo "  $i) $opt"
        ((i++))
    done
    echo "  0) Cancel"
    
    # 读取用户选择
    echo -n ""
    echo -n "Select option (0-${#options[@]}): "
    read -r choice
    
    # 处理用户选择
    if [[ "$choice" =~ ^[0-9]+$ ]]; then
        if [[ $choice -eq 0 ]]; then
            echo "Cancelled"
            return 0
        elif [[ $choice -ge 1 && $choice -le ${#options[@]} ]]; then
            local selected="${options[$((choice-1))]}"
            echo "Executing: $selected"
            
            # 执行选中的命令
            eval "$selected"
        else
            echo "Invalid selection"
            return 1
        fi
    else
        echo "Invalid input"
        return 1
    fi
}

# Readline绑定函数（用于快捷键）
__predict_cmd_readline_binding() {
    # 保存当前命令行
    local current_line="$READLINE_LINE"
    local current_point="$READLINE_POINT"
    
    # 清除当前行并执行预测
    echo ""
    predict-next-command
    
    # 如果用户取消，恢复原命令行
    if [[ $? -ne 0 ]]; then
        READLINE_LINE="$current_line"
        READLINE_POINT="$current_point"
    fi
}

# 设置Bash钩子
if [[ -n "$BASH_VERSION" ]]; then
    # 设置DEBUG trap来捕获命令
    trap '__predict_cmd_debug_trap' DEBUG
    
    # 添加到PROMPT_COMMAND
    if [[ -z "$PROMPT_COMMAND" ]]; then
        PROMPT_COMMAND="__predict_cmd_prompt_command"
    else
        PROMPT_COMMAND="$PROMPT_COMMAND; __predict_cmd_prompt_command"
    fi
    
    # 绑定快捷键 (Ctrl+P)
    bind -x '"\C-p": "__predict_cmd_readline_binding"'
    
    # 导出函数
    export -f predict-next-command
    export -f __predict_cmd_capture
    export -f __predict_cmd_get_context
    export -f __predict_cmd_call_llm
    export -f __predict_cmd_debug_trap
    export -f __predict_cmd_prompt_command
    export -f __predict_cmd_readline_binding
fi

# 提示信息
echo "Predict Command Plugin loaded (Bash version). Use Ctrl+P or run 'predict-next-command' to get predictions."