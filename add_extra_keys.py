import json
import os

en_path = r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_en.arb"
ar_path = r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_ar.arb"

def add_extra_keys(path, lang):
    with open(path, 'r', encoding='utf-8-sig') as f:
        data = json.load(f)
    
    extra_en = {
        "topCreators": "Top Creators",
        "filterByCreator": "Filter by Creator",
        "searchCreatorsHint": "Search creators...",
        "noCreatorsFound": "No creators found",
        "all": "All"
    }

    extra_ar = {
        "topCreators": "كبار المبدعين",
        "filterByCreator": "تصفية حسب المنشئ",
        "searchCreatorsHint": "البحث عن منشئ...",
        "noCreatorsFound": "لا يوجد منشئون بهذا الاسم",
        "all": "الكل"
    }

    correct_extra = extra_en if lang == 'en' else extra_ar
    data.update(correct_extra)
    
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

add_extra_keys(en_path, 'en')
add_extra_keys(ar_path, 'ar')

print("Extra keys added to ARB files successfully.")
