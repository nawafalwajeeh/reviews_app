import json
import os
from collections import OrderedDict

def sync_arbs(root_file_path):
    print(f"🔄 Starting ARB synchronization using {root_file_path} as base...")
    
    with open(root_file_path, 'r', encoding='utf-8') as f:
        en_data = json.load(f, object_pairs_hook=OrderedDict)
    
    l10n_dir = os.path.dirname(root_file_path)
    arb_files = [f for f in os.listdir(l10n_dir) if f.endswith('.arb') and f != os.path.basename(root_file_path)]
    
    for arb_file in arb_files:
        path = os.path.join(l10n_dir, arb_file)
        print(f"  Syncing {arb_file}...")
        
        try:
            with open(path, 'r', encoding='utf-8') as f:
                target_data = json.load(f, object_pairs_hook=OrderedDict)
            
            # Add missing keys
            added_count = 0
            for key, value in en_data.items():
                if key not in target_data:
                    target_data[key] = value
                    added_count += 1
            
            # Maintain a consistent order (matching english file)
            synced_data = OrderedDict()
            # Start with locale info
            if "@@locale" in target_data:
                synced_data["@@locale"] = target_data["@@locale"]
            
            for key in en_data.keys():
                if key != "@@locale":
                    if key in target_data:
                        synced_data[key] = target_data[key]
                    else:
                        synced_data[key] = en_data[key] # Should already be covered by the loop above but safer
            
            with open(path, 'w', encoding='utf-8') as f:
                json.dump(synced_data, f, ensure_ascii=False, indent=2)
            
            print(f"    Done. Added {added_count} missing keys.")
            
        except Exception as e:
            print(f"    ❌ Error syncing {arb_file}: {e}")

if __name__ == "__main__":
    sync_arbs('assets/l10n/intl_en.arb')
