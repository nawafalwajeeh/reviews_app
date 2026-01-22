import os
import re
import io

def find_hardcoded_strings(directory):
    # Heuristic for potential UI strings:
    # 1. Multi-word strings
    # 2. Strings starting with Capital letter
    # 3. Strings with punctuation
    # 4. Strings that are not in excluded patterns
    
    # Regex for strings: "text" or 'text'
    # Avoiding escaped quotes and empty strings
    pattern = re.compile(r"(?<!\\)['\"]([^'\"\n]{3,})(?<!\\)['\"]")
    
    results = {}
    
    # Directories to focus on (UI-heavy)
    focus_dirs = ['screens', 'widgets']
    # Directories to avoid (data/logic heavy)
    avoid_dirs = ['repositories', 'services', 'generated', 'models', 'controllers', 'utils']

    exclude_terms = {
        'appName', 'ar', 'en', 'center', 'sa', 'saudi', 'saudi_arabia',
        'null', 'none', 'auto', 'bold', 'normal', 'medium', 'sw', 'sh',
        'http', 'https', 'firebase', 'firestore', 'storage', 'auth',
        'package:', 'dart:', 'as', 'is', 'get', 'set', 'true', 'false',
        'ltr', 'rtl', 'main', 'context', 'state', 'widget', 'super',
        'const', 'final', 'static', 'class', 'void', 'dynamic', 'key',
        'value', 'id', 'name', 'type', 'label', 'hint', 'title', 'subTitle'
    }

    for root, dirs, files in os.walk(directory):
        # Determine if we should focus on this directory
        rel_root = os.path.relpath(root, directory)
        parts = rel_root.split(os.sep)
        
        should_process = any(fd in parts for fd in focus_dirs)
        should_avoid = any(ad in parts for ad in avoid_dirs)
        
        if not should_process and should_avoid:
            continue

        for file in files:
            if file.endswith('.dart'):
                path = os.path.join(root, file)
                try:
                    with open(path, 'r', encoding='utf-8', errors='ignore') as f:
                        lines = f.readlines()
                except:
                    continue
                    
                file_hits = []
                for i, line in enumerate(lines, 1):
                    # Filtering out common non-UI lines
                    line_strip = line.strip()
                    if line_strip.startswith('import ') or line_strip.startswith('export ') or line_strip.startswith('enum '):
                        continue
                    if 'AppLocalizations' in line or 'txt.' in line:
                        continue
                    if line_strip.startswith('//') or line_strip.startswith('/*'):
                        continue
                    if 'debugPrint' in line or 'print(' in line:
                        continue
                    if 'log(' in line:
                        continue
                    if '.doc(' in line or '.collection(' in line: # Firestore paths
                        continue
                    if 'Icon(' in line or 'Image.asset(' in line or 'Image.network(' in line:
                        continue
                    if 'SvgPicture.asset(' in line:
                        continue
                    if 'Colors.' in line or 'FontWeight.' in line:
                        continue
                    if 'MainAxisAlignment.' in line or 'CrossAxisAlignment.' in line:
                        continue
                        
                    matches = pattern.findall(line)
                    for match in matches:
                        if not match: continue
                        clean_match = match.strip()
                        lower_match = clean_match.lower()
                        
                        # Heuristic for actual UI text
                        has_space = ' ' in clean_match
                        starts_cap = clean_match and clean_match[0].isupper()
                        has_punct = any(char in clean_match for char in '!?.,-')
                        
                        if not (has_space or starts_cap or has_punct):
                            continue
                            
                        if len(lower_match) < 4 and not has_space: continue
                        if lower_match in exclude_terms: continue
                        if any(c.isdigit() for c in lower_match) and len(lower_match) < 6: continue
                        if '/' in clean_match or '\\' in clean_match: continue
                        if '@' in clean_match: continue
                        if clean_match.startswith('assets/'): continue
                        
                        file_hits.append((i, clean_match))
                
                if file_hits:
                    results[path] = file_hits
                    
    return results

# Write results to a UTF-8 file to avoid console encoding issues
def report_results(results, output_path):
    with io.open(output_path, 'w', encoding='utf-8') as f:
        f.write(u"=== Hardcoded String Audit ===\n\n")
        total = 0
        for path in sorted(results.keys()):
            hits = results[path]
            f.write(u"\n{} ({} potential strings):\n".format(path, len(hits)))
            for line_no, val in hits:
                f.write(u"  [{}] {}\n".format(line_no, val))
            total += len(hits)
        f.write(u"\nTotal found: {}\n".format(total))

active_dir = r'c:\Users\pro\StudioProjects\reviews_app\lib'
hardcoded = find_hardcoded_strings(active_dir)
report_results(hardcoded, 'hardcoded_report.txt')

print("Audit complete. Results written to hardcoded_report.txt")
