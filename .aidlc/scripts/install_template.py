#!/usr/bin/env python3
"""Preview/copy missing template files into a target repo. NEVER overwrites or deletes."""
import argparse
from pathlib import Path
import shutil
import sys

SOURCE = Path(__file__).resolve().parents[2]
SKIP_TOP = {'.git', '__pycache__'}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--target', type=Path, required=True, help='Existing repository root directory')
    parser.add_argument('--apply', action='store_true', help='Copy missing files; otherwise dry-run')
    args=parser.parse_args()
    target=args.target.resolve()
    if not target.is_dir() or target == SOURCE or target == Path(target.anchor):
        parser.error('Target must be an existing folder different from template/system root.')
    copied=skipped=0
    for file in sorted(SOURCE.rglob('*')):
        if not file.is_file():
            continue
        rel=file.relative_to(SOURCE)
        if any(part in SKIP_TOP for part in rel.parts) or file.suffix == '.pyc':
            continue
        dest=target/rel
        if dest.exists():
            print('SKIP (exists):',rel)
            skipped+=1
            continue
        # Parent folder may be a symlink; block escapes outside target.
        if not dest.resolve().is_relative_to(target):
            print('ERROR: target path escapes repository:',rel,file=sys.stderr)
            return 1
        print(('ADD: ' if args.apply else 'WOULD ADD: ') + str(rel))
        if args.apply:
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(file,dest)
        copied+=1
    print(f'{"APPLY" if args.apply else "PREVIEW"}: {copied} new files; {skipped} existing files skipped (not overwritten).')
    return 0

if __name__=='__main__':
    sys.exit(main())
