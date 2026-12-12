#!/bin/bash

# Build/Maintenance Script for ZTH Survival App
# This script:
#   1. Validates data files and guide links
#   2. Checks the core shell and increments CACHE_VERSION
#   3. Reports statistics

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "ZTH Survival App Build/Maintenance Script"
echo "=========================================="
echo ""

# ============================================================================
# Step 1: Validate data files
# ============================================================================
echo ""
echo "Step 1: Validating data files..."

VALIDATION_ERRORS=0

python3 << 'PYEOF'
import os
import json
from pathlib import Path
import sys

base_dir = os.getcwd()
validation_errors = []

# 1. Check that all JSON files in data/ are valid JSON
print("  Checking JSON validity...")
data_dir = os.path.join(base_dir, 'data')
if os.path.isdir(data_dir):
    for filename in os.listdir(data_dir):
        if filename.endswith('.json'):
            filepath = os.path.join(data_dir, filename)
            try:
                with open(filepath, 'r') as f:
                    json.load(f)
                print(f"    ✓ {filename}")
            except json.JSONDecodeError as e:
                error_msg = f"Invalid JSON in {filename}: {str(e)}"
                validation_errors.append(error_msg)
                print(f"    ✗ {error_msg}")

# 2. (Removed) salvage_data.json validation — file deprecated, salvage data now in skills_merged.json

# 3. Check that all guide files referenced in master-skills-db.json exist
print("  Checking guide file references...")
master_db_path = os.path.join(data_dir, 'master-skills-db.json')
if os.path.isfile(master_db_path):
    try:
        with open(master_db_path, 'r') as f:
            master_db = json.load(f)
        
        guides_dir = os.path.join(base_dir, 'guides')
        missing_guides = []
        
        # Handle both list and dict formats
        items_to_check = []
        if isinstance(master_db, list):
            items_to_check = master_db
        elif isinstance(master_db, dict):
            # Could be a dict with skills or other structure
            # Try to extract items that have guide_file
            def extract_items_with_guides(obj):
                items = []
                if isinstance(obj, dict):
                    for key, val in obj.items():
                        if isinstance(val, dict):
                            if 'guide_file' in val:
                                items.append(val)
                            items.extend(extract_items_with_guides(val))
                        elif isinstance(val, list):
                            items.extend(extract_items_with_guides(val))
                elif isinstance(obj, list):
                    for item in obj:
                        items.extend(extract_items_with_guides(item))
                return items
            
            items_to_check = extract_items_with_guides(master_db)
        
        for skill in items_to_check:
            if isinstance(skill, dict) and 'guide_file' in skill and skill['guide_file']:
                guide_file = skill['guide_file']
                # Normalize path
                if not guide_file.startswith('./'):
                    guide_file = './' + guide_file
                
                # Remove the './' prefix for file checking
                file_to_check = guide_file.lstrip('./')
                full_path = os.path.join(base_dir, file_to_check)
                
                if not os.path.isfile(full_path):
                    missing_guides.append((skill.get('name', 'Unknown'), guide_file))
        
        if missing_guides:
            for skill_name, guide_file in missing_guides:
                error_msg = f"Referenced guide missing: {guide_file} (from skill: {skill_name})"
                validation_errors.append(error_msg)
                print(f"    ✗ {error_msg}")
        else:
            print("    ✓ All guide file references valid")
    except Exception as e:
        error_msg = f"Error validating master-skills-db.json: {str(e)}"
        validation_errors.append(error_msg)
        print(f"    ✗ {error_msg}")

# Summary
print("")
if validation_errors:
    print(f"VALIDATION ERRORS FOUND: {len(validation_errors)}")
    for error in validation_errors:
        print(f"  - {error}")
    sys.exit(1)
else:
    print("✓ All validation checks passed")
    sys.exit(0)

PYEOF

# Use the same file resolution and validation as the standalone gate.
node scripts/validate.js

echo "Step 2: Checking the core shell and updating the service worker..."
python3 <<'PYEOF'
from pathlib import Path
import re

worker = Path("sw.js")
source = worker.read_text(encoding="utf-8")
versions = re.findall(r"^const CACHE_VERSION = 'v([0-9]+)';$", source, re.M)
arrays = re.findall(r"^const CORE_CACHE_URLS = \[(.*?)^\];", source, re.M | re.S)
if len(versions) != 1 or len(arrays) != 1:
    raise SystemExit("Expected one CACHE_VERSION and one CORE_CACHE_URLS list")

# Only the core shell is precached. Guides and data use their own on-demand caches.
urls = []
for line in arrays[0].splitlines():
    line = line.strip()
    if not line or line.startswith("//"):
        continue
    entry = re.fullmatch(r"""['"](\./[^'"]+)['"],?""", line)
    if not entry:
        raise SystemExit(f"Unexpected CORE_CACHE_URLS entry: {line}")
    url = entry.group(1)
    if ".." in Path(url).parts or not Path(url).is_file():
        raise SystemExit(f"Missing or invalid core shell file: {url}")
    urls.append(url)
if not urls or len(urls) != len(set(urls)):
    raise SystemExit("Empty or duplicate core shell entries")

old = versions[0]
new = int(old) + 1
updated = source.replace(f"const CACHE_VERSION = 'v{old}';", f"const CACHE_VERSION = 'v{new}';", 1)
worker.write_text(updated, encoding="utf-8")
print(f"Cache version bumped: v{old} -> v{new}")
print(f"Step 3: {len(urls)} core files, {len(list(Path('guides').glob('*.html')))} guides, "
      f"{len(list(Path('tools').glob('*.html')))} tools")
PYEOF
