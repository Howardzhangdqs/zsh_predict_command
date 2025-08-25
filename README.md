# ZSH Predict Command

一个智能的命令行预测插件，支持 ZSH (含 Oh My Zsh) 和 Bash。通过分析终端历史命令和输出，使用大语言模型预测下一个可能执行的命令。

## 功能特性

- 📝 自动捕获命令历史和输出结果
- 🤖 使用 LLM API 智能预测下一个命令
- 🎯 提供多个预测选项供用户选择
- ⌨️ 支持快捷键快速调用（Ctrl+P）
- 🐚 同时支持 ZSH、Oh My Zsh 和 Bash
- 🔧 可自定义 API 配置

## 安装

### Oh My Zsh 用户（推荐）

#### 方法1：使用安装脚本

```bash
# 克隆仓库
git clone https://github.com/Howardzhangdqs/zsh_predict_command.git
cd zsh_predict_command

# 运行安装脚本
chmod +x install.sh
./install.sh
# 选择选项 1 (Oh My Zsh) 或 4 (自动检测)
```

#### 方法2：手动安装

```bash
# 克隆到 Oh My Zsh 自定义插件目录
git clone https://github.com/Howardzhangdqs/zsh_predict_command.git \
  ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-predict-command

# 在 ~/.zshrc 中添加插件
# 找到 plugins=(...) 并添加 zsh-predict-command
plugins=(... zsh-predict-command)

# 重新加载配置
source ~/.zshrc
```

### 标准 ZSH 用户

#### 自动安装

```bash
# 克隆仓库
git clone https://github.com/Howardzhangdqs/zsh_predict_command.git
cd zsh_predict_command

# 运行安装脚本
chmod +x install.sh
./install.sh
# 选择选项 2 (Standard ZSH)
```

#### 手动安装

在 `~/.zshrc` 中添加：

```bash
source /path/to/zsh_predict_command/predict-command.plugin.zsh
```

### Bash 用户

#### 自动安装

```bash
# 克隆仓库
git clone https://github.com/Howardzhangdqs/zsh_predict_command.git
cd zsh_predict_command

# 运行安装脚本
chmod +x install.sh
./install.sh
# 选择选项 3 (Bash)
```

#### 手动安装

在 `~/.bashrc` 中添加：

```bash
source /path/to/zsh_predict_command/predict-command.bash
```

## 配置

### 必需的环境变量

```bash
# API 密钥（必需）
export ZSH_PREDICT_API_KEY='your-api-key-here'

# API URL（可选，默认为 OpenAI）
export ZSH_PREDICT_API_URL='https://api.openai.com/v1/chat/completions'

# 模型名称（可选，默认为 gpt-3.5-turbo）
export ZSH_PREDICT_MODEL='gpt-3.5-turbo'
```

### 其他配置

插件会使用以下默认配置：

- 历史文件位置：`~/.predict_cmd_history`
- 最大历史记录数：100 条命令
- 预测数量：最多 5 个选项

## 使用方法

### 方法 1：快捷键

按 `Ctrl+P` 即可触发命令预测。

### 方法 2：命令

直接运行：

```bash
predict-next-command
```

### 使用流程

1. 插件会分析最近的命令历史
2. 调用 LLM API 生成预测
3. 显示预测选项菜单
4. 输入数字选择要执行的命令
5. 自动执行选中的命令

## 工作原理

1. **命令捕获**：使用 shell 钩子（ZSH 的 preexec/precmd，Bash 的 DEBUG trap）自动记录每个执行的命令
2. **历史存储**：将命令和输出以 JSON 格式存储在本地文件中
3. **上下文构建**：收集最近 10 条命令历史、当前目录等信息
4. **智能预测**：调用 LLM API 分析上下文并生成预测
5. **交互选择**：提供菜单界面让用户选择合适的命令

## 文件结构

```
zsh_predict_command/
├── predict-command.plugin.zsh  # ZSH 插件主文件（兼容 Oh My Zsh）
├── predict-command.bash        # Bash 插件主文件
├── install.sh                  # 安装脚本
└── README.md                   # 本文档
```

### Oh My Zsh 插件位置

安装后插件位于：
```
~/.oh-my-zsh/custom/plugins/zsh-predict-command/
```

## 支持的 LLM API

默认支持 OpenAI API，但可以通过修改环境变量使用其他兼容的 API：

- OpenAI GPT 系列
- Azure OpenAI
- 其他兼容 OpenAI API 格式的服务

## 故障排除

### API 密钥未设置

如果看到错误 "Please set ZSH_PREDICT_API_KEY environment variable"，请确保已设置环境变量：

```bash
export ZSH_PREDICT_API_KEY='your-api-key'
```

### 快捷键不工作

- ZSH/Oh My Zsh：确保插件已正确加载，可以运行 `bindkey | grep '\^P'` 检查
- Bash：确保使用的是 Bash 4.0 或更高版本

### 预测不准确

- 确保有足够的命令历史（至少执行 5-10 个命令）
- 检查历史文件 `~/.predict_cmd_history` 是否正常记录

### Oh My Zsh 插件未加载

确保在 `~/.zshrc` 的 `plugins` 数组中添加了 `zsh-predict-command`：

```bash
plugins=(git zsh-predict-command other-plugins...)
```

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！