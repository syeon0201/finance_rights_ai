from typing import Dict
import random

def paraphrase(description: str) -> Dict[str, str]:
    """
    paraphrasing 도구. 실제 서비스에선 OpenAI API 등을 사용할 수 있음.
    지금은 더미 데이터로 예시 paraphrasing.
    """
    examples = [
        ("이런 경우 어떻게 해야 하나요?", "이런 문제는 어떻게 해결하나요?"),
        ("이런 상황에서 제 권리는 무엇인가요?", "제 권리가 어떻게 보호되나요?"),
        ("피해를 봤는데 어떻게 대응하죠?", "피해를 입었을 때 절차는 무엇인가요?")
    ]
    q, a = random.choice(examples)
    return {
        "question": q,
        "answer": description + " 따라서 " + a
    }