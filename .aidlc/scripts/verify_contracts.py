#!/usr/bin/env python3
"""Conservative static OpenAPI diff and Git migration guard. Not a complete contract test."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
METHODS = {'get','post','put','patch','delete','options','head','trace'}
DESTRUCTIVE = re.compile(
    r'\b(?:DROP\s+(?:TABLE|COLUMN|DATABASE|INDEX)|TRUNCATE\s+TABLE|DELETE\s+FROM)\b|\b(?:DropTable|DropColumn|DropIndex)\s*\(',
    re.IGNORECASE)

class ContractError(Exception):
    pass

def repo_path(value):
    if not value or not isinstance(value, str):
        raise ContractError('Expected a nonempty relative path')
    p = Path(value)
    result = (ROOT / p).resolve()
    if p.is_absolute() or not result.is_relative_to(ROOT.resolve()):
        raise ContractError(f'Path escapes repository: {value}')
    return result

def json_file(p):
    if not p.is_file():
        raise ContractError(f'Missing OpenAPI file: {p}')
    return json.loads(p.read_text(encoding='utf-8'))

def inline_schema(media):
    if not isinstance(media, dict):
        return None
    content = media.get('content') or {}
    for k,v in content.items():
        if 'json' in k.lower() and isinstance(v, dict):
            return v.get('schema')
    return None

def compare_openapi(old, new):
    findings=[]
    oldpaths = old.get('paths') or {}
    newpaths = new.get('paths') or {}
    for route, oldentry in oldpaths.items():
        if route not in newpaths:
            findings.append(f'Removed route: {route}')
            continue
        curr = newpaths[route]
        for method, operation in oldentry.items():
            if method not in METHODS:
                continue
            if method not in curr:
                findings.append(f'Removed method: {method.upper()} {route}')
                continue
            newop = curr[method]
            old_params = list(oldentry.get('parameters',[])) + list(operation.get('parameters',[]))
            new_params = list(curr.get('parameters',[])) + list(newop.get('parameters',[]))
            existing = {(p.get('in'),p.get('name')) for p in old_params if isinstance(p,dict)}
            for param in new_params:
                if isinstance(param,dict) and param.get('required') and (param.get('in'),param.get('name')) not in existing:
                    findings.append(f'New required parameter: {method.upper()} {route} -> {param.get("in")} {param.get("name")}')
            oldresponses = operation.get('responses',{})
            newresponses = newop.get('responses',{})
            for status,response in oldresponses.items():
                if str(status).startswith(('2','3')) and status not in newresponses:
                    findings.append(f'Removed success response {status}: {method.upper()} {route}')
                if status in newresponses:
                    schema_old = inline_schema(response)
                    schema_new = inline_schema(newresponses[status])
                    if isinstance(schema_old,dict) and isinstance(schema_new,dict):
                        props_old = schema_old.get('properties') or {}
                        props_new = schema_new.get('properties') or {}
                        for field in (set(props_old)-set(props_new)):
                            findings.append(f'Removed inline response property {field}: {method.upper()} {route} {status}')
            req_old = inline_schema(operation.get('requestBody',{}))
            req_new = inline_schema(newop.get('requestBody',{}))
            if isinstance(req_old,dict) and isinstance(req_new,dict):
                old_required = set(req_old.get('required',[]))
                new_required = set(req_new.get('required',[]))
                for field in new_required - old_required:
                    findings.append(f'New required inline request property {field}: {method.upper()} {route}')
    return findings

def git(*args):
    p = subprocess.run(['git', *args], cwd=ROOT, capture_output=True, text=True)
    if p.returncode:
        raise ContractError('Git command failed: '+ ' '.join(args)+' :: '+p.stderr.strip())
    return p.stdout

def in_migration(path, directories):
    path = path.replace('\\','/').strip('/')
    return any(path == d or path.startswith(d.rstrip('/')+'/') for d in directories)

def inspect_migrations(base_ref, directories):
    if not directories:
        print('MIGRATIONS NOT CONFIGURED: no migrationDirectories selected.')
        return []
    # Explicitly fail when base ref is unresolved (rather than passing without checking).
    git('rev-parse','--verify',base_ref)
    output = git('diff','--name-status', '--no-renames', base_ref, '--')
    findings=[]
    candidates=set()
    for line in output.splitlines():
        if not line.strip():
            continue
        status,_,file = line.partition('\t')
        if not file or not in_migration(file,directories):
            continue
        if status.startswith(('D','M','T')):
            findings.append(f'Existing migration changed or removed: {status} {file}')
        elif status.startswith('A'):
            candidates.add(file)
    for file in git('ls-files','--others','--exclude-standard').splitlines():
        if in_migration(file,directories):
            candidates.add(file)
    for file in sorted(candidates):
        p=repo_path(file)
        if p.is_file() and p.suffix.lower() in {'.sql','.cs','.py','.java','.ts'}:
            data=p.read_text(encoding='utf-8',errors='replace')
            if DESTRUCTIVE.search(data):
                findings.append(f'Possible destructive migration operation (manual review): {file}')
    print(f'MIGRATIONS INSPECTED: {len(candidates)} new candidate files, base={base_ref}')
    return findings

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base-ref',default='origin/main',help='Existing Git baseline ref; must resolve')
    parser.add_argument('--config',default='.aidlc/tooling.json')
    args=parser.parse_args()
    cfg=json.loads(repo_path(args.config).read_text(encoding='utf-8'))
    contracts=cfg.get('contracts',{})
    baseline=contracts.get('openApiBaseline')
    candidate=contracts.get('openApiCurrent')
    required=bool(contracts.get('requireOpenApi',False))
    findings=[]
    if baseline and candidate:
        before=json_file(repo_path(baseline))
        after=json_file(repo_path(candidate))
        findings+=compare_openapi(before,after)
        print('OPENAPI INSPECTED: static partial comparison only; resolve $refs/consumer tests separately.')
    elif required:
        raise ContractError('OpenAPI is required but baseline/candidate path missing')
    else:
        print('OPENAPI NOT CHECKED: requireOpenApi=false or paths unconfigured. Do not claim API compatibility.')
    directories=contracts.get('migrationDirectories',[])
    for d in directories:
        # Validate containment even if directory does not exist yet.
        repo_path(d)
    findings+=inspect_migrations(args.base_ref,directories)
    for entry in findings:
        print('RISK:', entry)
    if findings:
        raise ContractError(f'{len(findings)} potential breaking/destructive changes found; review and approve')
    print('CHECK COMPLETED: no listed risks found. NOT proof of full API/DB compatibility or security.')
    return 0

if __name__=='__main__':
    try: sys.exit(main())
    except (ContractError,ValueError,OSError,KeyError) as exc:
        print('CONTRACT GATE FAILED:',str(exc),file=sys.stderr)
        sys.exit(1)
