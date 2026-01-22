import os
import re

def find_hardcoded_strings(directory):
    # Regex to find double or single quoted strings that aren't obviously localized
    # Exclude: empty strings, numbers, single characters, common UI constants like 'center', 'ar', 'en'
    # Exclude lines that already have AppLocalizations or txt references
    # Exclude imports, enums, keys for JSON, etc.
    
    # This is a heuristic and will need manual review
    pattern = re.compile(r"['\"]([^'\"\n]{2,})['\"]")
    
    results = {}
    
    exclude_dirs = {'.git', '.dart_tool', 'generated'}
    exclude_terms = {
        'appName', 'ar', 'en', 'center', 'sa', 'saudi', 'saudi_arabia', 
        'null', 'none', 'auto', 'bold', 'normal', 'medium', 'sw', 'sh',
        'http', 'https', 'firebase', 'firestore', 'storage', 'auth',
        'package:', 'dart:', 'as', 'is', 'get', 'set', 'true', 'false',
        'ltr', 'rtl', 'main', 'context', 'state', 'widget', 'super',
        'const', 'final', 'static', 'class', 'void', 'dynamic'
    }

    for root, dirs, files in os.walk(directory):
        dirs[:] = [d for d in dirs if d not in exclude_dirs]
        for file in files:
            if file.endswith('.dart'):
                path = os.path.join(root, file)
                with open(path, 'r', encoding='utf-8', errors='ignore') as f:
                    lines = f.readlines()
                    
                file_hits = []
                for i, line in enumerate(lines, 1):
                    # Skip common non-UI lines
                    if 'import' in line or 'export' in line or 'enum' in line:
                        continue
                    if 'AppLocalizations' in line or 'txt.' in line:
                        continue
                    if line.strip().startswith('//') or line.strip().startswith('/*'):
                        continue
                        
                    matches = pattern.findall(line)
                    for match in matches:
                        clean_match = match.strip().lower()
                        if len(clean_match) < 3: continue
                        if clean_match in exclude_terms: continue
                        if any(c.isdigit() for c in clean_match) and len(clean_match) < 5: continue
                        if '/' in clean_match or '\\' in clean_match: continue # likely paths
                        if '@' in clean_match: continue # likely emails
                        
                        file_hits.append((i, match))
                
                if file_hits:
                    results[path] = file_hits
                    
    return results

active_dir = r'c:\Users\pro\StudioProjects\reviews_app\lib'
hardcoded = find_hardcoded_strings(active_dir)

print(f"Audit of {active_dir}:")
total_count = 0
for path, hits in sorted(hardcoded.items()):
    # Show only first 5 per file to avoid noise
    print(f"\n{path} ({len(hits)} hits):")
    for line_no, val in hits[:10]:
        print(f"  [{line_no}] {val}")
    if len(hits) > 10:
        print(f"  ... and {len(hits)-10} more")
    total_count += len(hits)

print(f"\nTotal potential hardcoded strings found: {total_count}")
