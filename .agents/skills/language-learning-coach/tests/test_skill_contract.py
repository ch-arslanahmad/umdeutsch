from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
SKILL = (ROOT / "SKILL.md").read_text(encoding="utf-8")
REFERENCES = ROOT / "references"


def reference(name):
    return (REFERENCES / name).read_text(encoding="utf-8")


class SkillContractTests(unittest.TestCase):
    def test_zero_beginner_positioning_and_neutral_goal_question(self):
        self.assertIn("# 零基础 A2 语言教练", SKILL)
        self.assertIn("你学韩语最想先做到什么？", SKILL)
        self.assertIn("旅行只是可选路线之一", SKILL)

    def test_free_environment_precedes_course_route(self):
        environment = SKILL.index("## 先准备免费声音环境")
        course = SKILL.index("## 运行零基础 A2 快速路线")
        self.assertLess(environment, course)
        self.assertIn("不得要求 API Key、信用卡、云端付费 TTS、订阅或按量计费服务", SKILL)

    def test_windows_system_speech_is_not_edge_tts(self):
        self.assertIn("System.Speech.Synthesis.SpeechSynthesizer", SKILL)
        self.assertIn("不要把 Windows 系统语音称为 Edge TTS", SKILL)

    def test_recording_upload_is_not_a_required_or_scored_path(self):
        self.assertIn("默认不要求用户上传 MP3 或录音", SKILL)
        self.assertIn("不使用百分制", SKILL)
        self.assertNotIn("## 分析用户录音", SKILL)
        self.assertNotIn("内容准确 `0–30`", SKILL)

    def test_internal_skill_resources_are_paths_not_dead_markdown_links(self):
        self.assertIsNone(re.search(r"\[[^]]+\]\([^)]+\)", SKILL))

    def test_skill_stays_short_enough_for_host_platforms(self):
        self.assertLessEqual(len(SKILL), 6500)
        description = re.search(r"^description: (.+)$", SKILL, re.MULTILINE).group(1)
        self.assertLessEqual(len(description), 1024)
        for trigger in ("学韩语", "learn a language", "language tutor", "語学", "언어 학습", "aprender idiomas"):
            self.assertIn(trigger, description)

    def test_every_referenced_file_exists(self):
        for path in set(re.findall(r"`(references/[^`]+\.md)`", SKILL)):
            self.assertTrue((ROOT / path).is_file(), path)
        for name in (
            "evidence-recording.md",
            "workspace-maintenance.md",
            "source-verification.md",
            "troubleshooting.md",
        ):
            self.assertIn(f"references/{name}", SKILL)

    def test_errors_are_explained_in_plain_language_first(self):
        self.assertIn("先用一句用户能懂的话说明发生了什么、下一步怎么做，再按需给技术细节", SKILL)
        guide = reference("troubleshooting.md")
        for topic in ("管理声音", "Windows 语音包安装失败", "联网后备", "验证没通过", "工作区不可写", "换了电脑", "需要迁移"):
            self.assertIn(topic, guide)
        self.assertIn("不能要求 API Key、信用卡、付费云端语音或订阅", guide)

    def test_moved_evidence_rules_stay_guarded(self):
        evidence = reference("evidence-recording.md")
        for rule in (
            "`self_report` 只记录练习动作，不能把任何能力升到 `new` 以上",
            "TTS 不能给发音掌握背书",
            "罗马字既不证明目标文字写作，也不证明可听口语",
            "证据日期使用实际环境日期，不因用户说“第二天了”而自行推进",
            "用户看着完整中文句子回忆目标语应记 `intent/cued`，从完整含义选项中选择应记 `full/recognized`",
            "只有同一模式累计在至少两个不同真实课次被实际观察到，才标为 `recurring`",
            "内部筛查至少要求五个模板定义的不同 A2 核心域用五个不同核心语块达到延迟通过或现实通过，必须包含 `communication_repair`",
            "结论固定注明“正式 CEFR 未确认”",
            "只有文件名、附件占位符、链接或转写时，不能声称听过原音",
        ):
            self.assertIn(rule, evidence)

    def test_moved_workspace_and_source_rules_stay_guarded(self):
        workspace = reference("workspace-maintenance.md")
        self.assertIn("python3 <skill-dir>/scripts/migrate_workspace.py <workspace-dir>", workspace)
        self.assertIn("微沉浸默认设为 `off`，不得根据既有习惯字段擅自推断已同意", workspace)
        self.assertIn("不得删除用户旧证据来追求通过", workspace)
        self.assertIn("不要默认制作孤立的“单词＝翻译”卡", workspace)
        sources = reference("source-verification.md")
        self.assertIn("未通过验证的文件不得交付", sources)
        self.assertIn("不以中文谐音冒充发音，不把合成语音称为母语者", sources)
        self.assertIn("不能只看到扩展名或非空文件就声称音频可用", sources)
        self.assertIn("不得用纯文字冒充声音输入", sources)


if __name__ == "__main__":
    unittest.main()
