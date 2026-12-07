#!/usr/bin/env python3
"""Static scaffold validation. Does not execute project commands or edit files."""
import argparse
import json
from pathlib import Path
import re
import sys

REQUIRED = [
    'AGENTS.md', '.aidlc/config.yaml', '.aidlc/tooling.json',
    '.aidlc/policies/approval-gates.md', '.aidlc/policies/security-policy.md',
    '.aidlc/templates/spec-template.md',
    '.aidlc/lifecycles/05-sprint-delivery.md',
    '.aidlc/templates/sprint-plan-template.md',
    '.aidlc/templates/sprint-review-retro-template.md',
    '.agents/skills/superpowers/SKILL.md',
    'docs/README.md', 'docs/requirements/PRD.md',
    'docs/sprints/README.md', 'docs/sprints/sprint-1.md',
    'docs/sprints/sprint-2.md', 'docs/sprints/sprint-3.md',
    'docs/architecture/system-overview.md', 'docs/api/api-contracts.md',
    'docs/development/testing-guide.md', 'docs/deployment/rollback-guide.md',
    'docs/security/authentication-authorization.md',
    '.github/workflows/quality-audit.yml',
    '.github/workflows/aidlc-gate-verification.yml',
]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
    args = parser.parse_args()
    root = args.root.resolve()
    errors = []
    for rel in REQUIRED:
        p = root / rel
        if not p.is_file() or not p.read_text(encoding='utf-8').strip():
            errors.append(f'Missing or empty: {rel}')
    tooling_path = root / '.aidlc/tooling.json'
    try:
        data = json.loads(tooling_path.read_text(encoding='utf-8'))
        if data.get('schemaVersion') != 1:
            errors.append('tooling.json schemaVersion must be 1')
        if not isinstance(data.get('contracts', {}), dict):
            errors.append('tooling.json contracts must be a JSON object')
    except (OSError, ValueError, TypeError) as exc:
        errors.append(f'Invalid JSON {tooling_path}: {exc}')
    skill = root / '.agents/skills/superpowers/SKILL.md'
    if skill.is_file():
        content = skill.read_text(encoding='utf-8')
        if not re.search(r'\A---\s*\n(?:.|\n)*?^name:\s*superpowers\s*$', content, re.M):
            errors.append('SKILL.md missing required YAML name frontmatter')
        if not re.search(r'^description:\s*\S+', content, re.M):
            errors.append('SKILL.md missing description frontmatter')
    for workflow in (root / '.github/workflows').glob('*.yml'):
        content = workflow.read_text(encoding='utf-8')
        if re.search(r'(?m)^\s*pull_request_target\s*:', content):
            errors.append(f'Unsafe pull_request_target trigger: {workflow.name}')
    if errors:
        print('STATIC VALIDATION FAILED')
        for error in errors:
            print('ERROR:', error)
        return 1
    print(f'STATIC VALIDATION PASS: required scaffold files and adapter JSON valid in {root}')
    print('NOTE: This is NOT a build/test/security pass for the application.')
    return 0

if __name__ == '__main__':
    sys.exit(main())
