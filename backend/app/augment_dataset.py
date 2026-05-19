import json
import random

with open('consumer_rights_augmented.json', 'r', encoding='utf-8') as f:
    original_data = json.load(f)

augmented_data = []

for i, original_item in enumerate(original_data):
   
    augmented_data.append(original_item)
    
    augmented_item1 = original_item.copy()
    question = original_item['question']
    
    variations = [
        question.replace('어떻게 대응해야 하나요?', '어떻게 해결할 수 있나요?'),
        question.replace('어떻게 대응해야 하나요?', '어떤 방법으로 대처해야 하나요?'),
        question.replace('어떻게 대응해야 하나요?', '어떤 절차로 해결하나요?'),
        question.replace('어떻게 대응해야 하나요?', '어떤 권리구제 방법이 있나요?'),
        question.replace('어떻게 대응해야 하나요?', '어떤 보호조치를 받을 수 있나요?')
    ]
    
    augmented_item1['question'] = random.choice(variations)
    augmented_data.append(augmented_item1)
    
    augmented_item2 = original_item.copy()
    answer = original_item['answer']
    
    answer_variations = [
        answer.replace('KB국민은행 고객님, 안녕하세요.', '안녕하세요. KB국민은행입니다.'),
        answer.replace('KB국민은행 고객님, 안녕하세요.', 'KB국민은행 고객센터입니다.'),
        answer.replace('KB국민은행 고객님, 안녕하세요.', '안녕하세요. 금융권리보호 상담입니다.')
    ]
    
    if 'KB국민은행 고객님, 안녕하세요.' in answer:
        augmented_item2['answer'] = random.choice(answer_variations)
    else:
    
        augmented_item2['answer'] = answer.replace('안녕하세요.', '안녕하세요. KB국민은행입니다.')
    
    augmented_data.append(augmented_item2)

with open('consumer_rights_augmented.json', 'w', encoding='utf-8') as f:
    json.dump(augmented_data, f, ensure_ascii=False, indent=2)

print(f"총 {len(augmented_data)}개의 데이터셋이 생성되었습니다.")
print(f"원본: {len(original_data)}개, 증강 후: {len(augmented_data)}개") 