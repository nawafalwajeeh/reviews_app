import json
import os

def find_duplicates(file_path):
    print(f"Checking {file_path}...")
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    keys = {}
    duplicates = []
    for i, line in enumerate(lines):
        line = line.strip()
        if line.startswith('"') and '":' in line:
            key = line.split('":')[0].strip('"')
            if key in keys:
                duplicates.append((key, keys[key] + 1, i + 1))
            else:
                keys[key] = i
    
    if duplicates:
        print("Duplicates found:")
        for key, first, second in duplicates:
            print(f"  - Key '{key}' found at lines {first} and {second}")
    else:
        print("No duplicates found.")

find_duplicates('assets/l10n/intl_en.arb')
find_duplicates('assets/l10n/intl_ar.arb')
