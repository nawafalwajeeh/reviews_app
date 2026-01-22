import json
from collections import OrderedDict

def clean_arb_json(file_path):
    print(f"Cleaning {file_path} using JSON parser...")
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            # json.load naturally deduplicates by keeping the LAST occurrence
            data = json.load(f, object_pairs_hook=OrderedDict)
        
        with open(file_path, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"  Successfully cleaned {file_path}")
    except Exception as e:
        print(f"  Error cleaning {file_path}: {e}")

# Also add the missing metadata to intl_en.arb if needed
# But wait, let's just clean them first.

clean_arb_json('assets/l10n/intl_en.arb')
clean_arb_json('assets/l10n/intl_ar.arb')
