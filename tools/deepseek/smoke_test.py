# -*- coding: utf-8 -*-
"""DeepSeek /chat/completions 冒烟测试：验证能返回 1~3 个问题的 JSON 数组。

用法：
    set DEEPSEEK_API_KEY=sk-xxxx        (PowerShell: $env:DEEPSEEK_API_KEY="sk-xxxx")
    python tools/deepseek/smoke_test.py

可选环境变量：DEEPSEEK_BASE_URL（默认 https://api.deepseek.com）、DEEPSEEK_MODEL（默认 deepseek-chat）
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

API_KEY = (os.environ.get("DEEPSEEK_API_KEY") or "").strip()
BASE_URL = (os.environ.get("DEEPSEEK_BASE_URL") or "https://api.deepseek.com").rstrip("/")
MODEL = os.environ.get("DEEPSEEK_MODEL") or "deepseek-chat"
TIMEOUT = 8  # 与技术栈约定一致：8 秒超时后走静态模板降级

SYSTEM_PROMPT = (
    "你是一位温和的提问者。围绕用户给出的议题与卡牌，只输出 1~3 个开放式问题。"
    '严格输出 JSON 字符串数组，例如 ["问题1","问题2"]。'
    "不要给出结论、不诊断、不预测、不加任何解释或 Markdown 标记。"
)
USER_PROMPT = "议题：自我认知\n卡牌：恐惧、镜子里的人\n用户表达：最近总觉得自己不够好。"


def main() -> int:
    if not API_KEY:
        print("[FAIL] 未设置 DEEPSEEK_API_KEY 环境变量")
        return 2

    payload = {
        "model": MODEL,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": USER_PROMPT},
        ],
        "temperature": 0.7,
        "max_tokens": 300,
        "stream": False,
    }
    endpoint = f"{BASE_URL}/chat/completions"
    req = urllib.request.Request(
        endpoint,
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {API_KEY}",
        },
        method="POST",
    )

    print(f"POST {endpoint}  model={MODEL}  timeout={TIMEOUT}s")
    started = time.time()
    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        print(f"[FAIL] HTTP {e.code}: {e.read().decode('utf-8', 'ignore')[:400]}")
        return 1
    except Exception as e:  # 超时/网络异常
        print(f"[FAIL] 请求异常: {type(e).__name__}: {e}")
        return 1

    cost_ms = int((time.time() - started) * 1000)
    content = body["choices"][0]["message"]["content"]
    usage = body.get("usage", {})
    print(f"[OK] HTTP 200  耗时 {cost_ms}ms  tokens: prompt={usage.get('prompt_tokens')} "
          f"completion={usage.get('completion_tokens')}")
    print("--- 原始 content ---")
    print(content)

    try:
        parsed = json.loads(content)
    except json.JSONDecodeError:
        print("[FAIL] content 不是合法 JSON（服务端应在此场景降级为静态模板）")
        return 1

    if not isinstance(parsed, list):
        print(f"[FAIL] content 不是 JSON 数组，实际为 {type(parsed).__name__}")
        return 1
    if not 1 <= len(parsed) <= 3:
        print(f"[FAIL] 数组长度 {len(parsed)} 不在 1~3 区间")
        return 1
    if not all(isinstance(q, str) and q.strip() for q in parsed):
        print("[FAIL] 数组元素存在非字符串或空字符串")
        return 1

    print(f"\n[PASS] 返回 JSON 数组，共 {len(parsed)} 个问题：")
    for i, q in enumerate(parsed, 1):
        print(f"  {i}. {q}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
