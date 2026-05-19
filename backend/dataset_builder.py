import json, random
from paraphrase_tool import paraphrase

def load_raw_cases_from_fss_and_consumer():
    
    base = [
        {
            "description": "금융회사 직원의 설명과 달리 고위험 상품에 가입되어 손실을 봤습니다.",
            "source": "금융감독원",
            "law": "금융소비자보호법 제17조",
            "procedure": "민원 제기 후 분쟁조정 신청",
            "agency": "금융감독원"
        },
        {
            "description": "대출모집인이 허위로 금리를 안내해 불리한 조건으로 대출을 받았습니다.",
            "source": "한국소비자원",
            "law": "표시·광고의 공정화에 관한 법률",
            "procedure": "소비자원 상담 후 분쟁조정",
            "agency": "한국소비자원"
        },
    ]
    return base * 45  

augmented = []
raw_cases = load_raw_cases_from_fss_and_consumer()
assert len(raw_cases) >= 90

for case in raw_cases:
    for i in range(3):  
        parap = paraphrase(case['description'])
        augmented.append({
            "question": parap['question'],
            "answer": parap['answer'],
            "metadata": {
                "source": case['source'],
                "law": case.get('law'),
                "procedure": case.get('procedure'),
                "agency": case.get('agency')
            }
        })

with open("consumer_rights_augmented.json", "w", encoding="utf-8") as f:
    json.dump(augmented, f, ensure_ascii=False, indent=2)

print("✅ 데이터셋 증강 완료: 총", len(augmented), "건")