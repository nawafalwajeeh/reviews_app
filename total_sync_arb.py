import json
import re
import os

def extract_keys_from_dart(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Updated regex to match the pattern: String get key => _localizedValues[...]?['key'] ?? 'default';
    # Also handle parameters: String func(type param) => (_localizedValues[...]?['key'] ?? '...').replaceAll(...)
    
    keys_data = {}
    
    # Match standard getters
    getter_pattern = re.compile(r"String get ([a-zA-Z0-9_]+) =>\s+_localizedValues\[locale\.languageCode\]\?\['([a-zA-Z0-9_]+)'\] \?\?\s+'([^']+)';")
    for match in getter_pattern.finditer(content):
        prop_name, dict_key, default_val = match.groups()
        keys_data[dict_key] = default_val

    # Match parameterized getters (like appVersion)
    param_pattern = re.compile(r"String ([a-zA-Z0-9_]+)\(String [^)]+\) =>\s+\(_localizedValues\[locale\.languageCode\]\?\['([a-zA-Z0-9_]+)'\] \?\?\s+'([^']+)'\)")
    for match in param_pattern.finditer(content):
        prop_name, dict_key, default_val = match.groups()
        keys_data[dict_key] = default_val
        
    return keys_data

def get_placeholders(s):
    return re.findall(r'\{([a-zA-Z0-9_]+)\}', s)

def sync_arb(keys_data, arb_path, locale_code, custom_translations=None):
    if os.path.exists(arb_path):
        with open(arb_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
    else:
        data = {"@@locale": locale_code}
    
    new_data = {"@@locale": locale_code}
    
    # Sort keys for consistency
    sorted_keys = sorted(keys_data.keys())
    
    for key in sorted_keys:
        default_val = keys_data[key]
        
        # Determine value (existing > custom > default)
        val = data.get(key)
        if custom_translations and key in custom_translations:
            val = custom_translations[key]
        
        if not val:
            val = default_val
            
        new_data[key] = val
        
        # Handle placeholders/metadata
        phs = get_placeholders(val)
        if phs:
            meta = data.get(f'@{key}', {"placeholders": {}})
            for ph in phs:
                if ph not in meta["placeholders"]:
                    ph_type = "int" if ph in ["count", "points", "amount"] else "String"
                    meta["placeholders"][ph] = {"type": ph_type}
            new_data[f'@{key}'] = meta
            
    with open(arb_path, 'w', encoding='utf-8') as f:
        json.dump(new_data, f, ensure_ascii=False, indent=2)

# Arabic Custom Translations for New Keys
ar_translations = {
    "appIdentity": "هوية التطبيق",
    "discoverShareRate": "اكتشف، شارك، وقيّم",
    "ourMission": "مهمتنا",
    "ourMissionDescription": "مهمتنا هي تمكين المستخدمين من العثور على أفضل الأماكن والخدمات من خلال مراجعات حقيقية وتوصيات موثوقة من المجتمع.",
    "whyUseOurApp": "لماذا تستخدم تطبيقنا؟",
    "smartRecommendations": "توصيات ذكية",
    "smartRecommendationsDescription": "نظام ذكي يقترح لك الأماكن بناءً على اهتماماتك.",
    "trustedCommunityDescription": "تواصل مع منشئي محتوى حقيقيين وتابع مراجعاتهم.",
    "smartWishlist": "حفظ المفضلات",
    "smartWishlistDescription": "احفظ الأماكن التي تعجبك للعودة إليها لاحقاً بسهولة.",
    "whatCanYouDo": "ماذا يمكنك أن تفعل؟",
    "whatCanYouDoDescription": "يمكنك إضافة أماكن جديدة، كتابة مراجعات، نشر صور وفيديوهات، وبناء سمعتك كمنشئ محتوى موثوق في منطقتك.",
    "appVersion": "الإصدار {version}",
    "selectPaymentMethod": "اختر طريقة الدفع",
    "kuraimiBank": "بنك الكريمي",
    "paypal": "بايبال",
    "googlePay": "جوجل باي",
    "applePay": "أبل باي",
    "visa": "فيزا",
    "masterCard": "ماستر كارد",
    "paytm": "بي تي إم",
    "paystack": "باستاك",
    "creditCard": "بطاقة ائتمان",
    "guestUser": "مستخدم زائر",
    "guestEmail": "guest@gmail.com",
    "mediaSavedToGallery": "تم حفظ الوسائط في المعرض",
    "failedToSaveMedia": "فشل حفظ الوسائط",
    "downloadingMedia": "جاري التحميل...",
    "settings": "الإعدادات",
    "quality": "الجودة",
    "auto": "تلقائي",
    "playbackSpeed": "سرعة التشغيل",
    "playbackSpeedTitle": "سرعة التشغيل",
    "qualityTitle": "الجودة",
    "latestReviews": "آخر مراجعات المجتمع"
}

# Execution
dart_path = r'c:\Users\pro\StudioProjects\reviews_app\lib\localization\app_localizations.dart'
en_path = r'c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_en.arb'
ar_path = r'c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_ar.arb'

print("Extracting master keys from Dart...")
master_keys = extract_keys_from_dart(dart_path)
print(f"Total keys extracted: {len(master_keys)}")

print("Syncing English ARB...")
sync_arb(master_keys, en_path, 'en')

print("Syncing Arabic ARB...")
sync_arb(master_keys, ar_path, 'ar', ar_translations)

print("Synchronization complete.")
