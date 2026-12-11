#!/usr/bin/env bash
# Validate skill frontmatter and relative markdown links under ai-tooling/skills/.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python3 - "$ROOT/skills" <<'EOF'
import os
import re
import sys

skills_root = sys.argv[1]
errors = []

if not os.path.isdir(skills_root):
    sys.exit(0)

ALLOWED_BOOL = {"true", "false"}
LINK_RE = re.compile(r'\[[^\]]*\]\(([^)]+)\)')


def parse_frontmatter(path, text):
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        errors.append(f"{path}: missing opening '---' frontmatter delimiter")
        return None
    end_idx = None
    for i in range(1, len(lines)):
        if lines[i].strip() == "---":
            end_idx = i
            break
    if end_idx is None:
        errors.append(f"{path}: missing closing '---' frontmatter delimiter")
        return None

    data = {}
    for line_no, raw in enumerate(lines[1:end_idx], start=2):
        if not raw.strip() or raw.lstrip().startswith("#"):
            continue
        m = re.match(r'^([A-Za-z0-9_-]+):(.*)$', raw)
        if not m:
            errors.append(f"{path}:{line_no}: invalid frontmatter line: {raw!r}")
            continue
        key, val = m.group(1), m.group(2).strip()
        if not val:
            errors.append(f"{path}:{line_no}: empty value for frontmatter key '{key}'")
            continue
        # Catch unquoted ': ' inside scalar values (breaks strict YAML parsers)
        is_quoted = (
            (val.startswith('"') and val.endswith('"') and len(val) >= 2)
            or (val.startswith("'") and val.endswith("'") and len(val) >= 2)
        )
        if not is_quoted and ": " in val:
            errors.append(
                f"{path}:{line_no}: unquoted ': ' in '{key}' value; quote the string"
            )
        if is_quoted:
            val = val[1:-1]
        data[key] = val
    return data


def check_links(md_path, text):
    in_fence = False
    base_dir = os.path.dirname(md_path)
    for line_no, line in enumerate(text.splitlines(), start=1):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        for match in LINK_RE.finditer(line):
            target = match.group(1).strip().split()[0]
            if (
                not target
                or target.startswith(("http://", "https://", "mailto:", "#"))
                or target.startswith("<")
            ):
                continue
            rel_path = target.split("#", 1)[0]
            if not rel_path:
                continue
            resolved = os.path.normpath(os.path.join(base_dir, rel_path))
            if not os.path.exists(resolved):
                errors.append(
                    f"{md_path}:{line_no}: broken relative link '{target}'"
                )


for entry in sorted(os.listdir(skills_root)):
    skill_dir = os.path.join(skills_root, entry)
    if not os.path.isdir(skill_dir):
        continue
    skill_md = os.path.join(skill_dir, "SKILL.md")
    if not os.path.isfile(skill_md):
        errors.append(f"{skill_dir}: missing SKILL.md")
        continue

    with open(skill_md, "r", encoding="utf-8") as f:
        text = f.read()

    fm = parse_frontmatter(skill_md, text)
    if fm is not None:
        if "name" not in fm:
            errors.append(f"{skill_md}: missing required 'name' field")
        elif fm["name"] != entry:
            errors.append(
                f"{skill_md}: frontmatter name '{fm['name']}' does not match folder '{entry}'"
            )
        if "description" not in fm:
            errors.append(f"{skill_md}: missing required 'description' field")
        if "disable-model-invocation" in fm and fm["disable-model-invocation"] not in ALLOWED_BOOL:
            errors.append(
                f"{skill_md}: 'disable-model-invocation' must be true or false"
            )

    for root, _, files in os.walk(skill_dir):
        for fname in sorted(files):
            if fname.endswith(".md"):
                p = os.path.join(root, fname)
                with open(p, "r", encoding="utf-8") as f:
                    check_links(p, f.read())

if errors:
    for err in errors:
        print(err, file=sys.stderr)
    sys.exit(1)

print(f"ok: validated {len([d for d in os.listdir(skills_root) if os.path.isdir(os.path.join(skills_root, d))])} skills")
EOF
