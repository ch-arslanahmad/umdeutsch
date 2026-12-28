# 更新记录

## 1.2.2（2026-09-25）

- 五语 README 开头的定位从“Codex Skill”改为 Codex 和 Claude Code 都能用的 Agent Skill。
- 按微软官方支持页核对 Windows 语音功能名：日语“音声合成”、韩语“텍스트 음성 변환”无误，西语改为官方名称“Texto a voz”。
- 删除 README 已不再引用的旧版旅行头图 `assets/readme/travel-hero.webp`。

## 1.2.1（2026-09-25）

- 按 macOS 26 系统本地化字符串核对五语 README 的菜单名：韩语“음성 콘텐츠”更正为系统实际名称“콘텐츠 말하기”，英语 System voice 大小写与系统一致，英、日、韩、西语补上菜单项末尾的省略号。
- 日、韩、西语 README 的 Windows 语音功能后括注英文原名 Text-to-speech，方便对照界面查找。

## 1.2.0（2026-09-25）

本版只调整组织方式和可读性，教学方法、证据标准、安全与费用边界不变。

### 更精简的主文件

- `SKILL.md` 从 11104 字符精简到 6500 字符以内，只保留定位、免费声音环境、路由、首次建档、语言特征检查、A2 路线骨架、互动课程主线、反馈循环、掌握阶梯、课程强度、状态文件清单和硬性红线，避免在宿主平台被截断。
- 细则按需读取，原文逐字移入：
  - `references/evidence-recording.md`：A2 任务地图与内部筛查、回答媒介、表现记录格式、提示级别、反复错误队列、录音反馈边界。
  - `references/workspace-maintenance.md`：状态文件字段、读写原则、旧工作区迁移、写入后验证、Anki 导出。
  - `references/source-verification.md`：免费声音环境完整规则、有声输入门槛、来源核实清单。
  - `references/session-protocols.md` 与 `references/language-adaptation.md` 补入建档、课程主线、课程强度和语言特征检查的完整原句。
- frontmatter description 收紧措辞，补充中、英、日、韩、西班牙语触发词。

### 报错更好懂

- 新增 `references/troubleshooting.md`：没有声音、macOS 下载声音、Windows 语音包安装失败、联网后备失败、音频验证不通过、工作区不可写、换电脑或换工具继续学习、旧进度需要迁移、进度检查报错，每条按“现象 → 原因 → 用户下一步 → 给 AI 执行”排列。
- `SKILL.md` 新增规则：脚本或环境报错时，先用一句用户能懂的话说明发生了什么和下一步，再按需给技术细节。
- `generate_tts.py`、`validate_audio.py`、`validate_workspace.py` 在原有技术报错行之后追加一行 `HINT:`，用大白话说明原因和下一步；原有输出前缀和退出码不变。

### 文档

- 五语 README 新增常见问题一节，并补充 Claude Code 安装方式。
- 仓库结构说明补上新增文件。

### 测试

- 契约测试改为同时守护 `SKILL.md` 与移入 references 的规则，并检查 `SKILL.md` 长度、description 长度与触发词、引用文件存在。
- 为三个脚本的 `HINT:` 输出补充单元测试。
