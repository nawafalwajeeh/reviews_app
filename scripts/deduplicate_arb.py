import json
import os

def deduplicate_arb(file_path):
    if not os.path.exists(file_path):
        print(f"File not found: {file_path}")
        return

    with open(file_path, 'r', encoding='utf-8') as f:
        try:
            # We can't use json.load directly if there are duplicate keys because it will just take the last one.
            # But that's actually what we want! Or maybe we want to know which one we are keeping.
            # ARB files sometimes have @key metadata.
            
            lines = f.readlines()
            # Basic deduplication: just load it. Python's json.loads will keep the LAST occurrence.
            # This is usually what happens when you append new stuff to the end.
            content = "".join(lines)
            data = json.loads(content)
            
            # Sort keys for better organization
            sorted_data = dict(sorted(data.items()))
            
            # Move @@locale to the top if it exists
            if "@@locale" in sorted_data:
                locale_val = sorted_data.pop("@@locale")
                new_data = {"@@locale": locale_val}
                new_data.update(sorted_data)
                sorted_data = new_data

            with open(file_path, 'w', encoding='utf-8') as f_out:
                json.dump(sorted_data, f_out, ensure_ascii=False, indent=2)
            
            print(f"Successfully deduplicated {file_path}")
        except Exception as e:
            print(f"Error processing {file_path}: {e}")

if __name__ == "__main__":
    deduplicate_arb(r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_en.arb")
    deduplicate_arb(r"c:\Users\pro\StudioProjects\reviews_app\assets\l10n\intl_ar.arb")
