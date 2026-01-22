import json
import os

def deduplicate_arb(file_path):
    print(f"Processing {file_path}...")
    with open(file_path, 'r', encoding='utf-8') as f:
        try:
            data = json.load(f)
        except json.JSONDecodeError as e:
            print(f"Error decoding JSON in {file_path}: {e}")
            # Try a manual fix if it's just duplicate keys causing issues in some parsers
            # But json.load usually handles them by taking the last one or erroring if strict
            # Let's try to read it as lines and detect duplicates
            f.seek(0)
            lines = f.readlines()
            new_data = {}
            for line in lines:
                if '"' in line and ':' in line:
                    try:
                        key = line.split('"')[1]
                        value = line.split(': ')[1].strip().rstrip(',').strip('"')
                        new_data[key] = value
                    except:
                        continue
            data = new_data

    # Sorting keys
    sorted_data = dict(sorted(data.items()))

    with open(file_path, 'w', encoding='utf-8') as f:
        json.dump(sorted_data, f, ensure_ascii=False, indent=2)
    print(f"Finished {file_path}")

if __name__ == "__main__":
    files = [f for f in os.listdir('.') if f.endswith('.arb')]
    for file in files:
        deduplicate_arb(file)
