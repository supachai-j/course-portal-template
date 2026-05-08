#!/usr/bin/env bash
# setup.sh — replace {{TOKENS}} in this template with values for your course.
# Run once, immediately after cloning.

set -euo pipefail

if [ -d ".git" ]; then
  echo "⚠️  .git/ exists. Run 'rm -rf .git' first if you want a fresh history."
fi

echo
echo "═══════════════════════════════════════════════════════════"
echo "  course-portal-template — interactive setup"
echo "═══════════════════════════════════════════════════════════"
echo

read -rp "Course name (English, e.g. 'Kubernetes 101')             : " COURSE_NAME
read -rp "Course name (Thai, e.g. 'Kubernetes เจาะลึกเชิงเทคนิค')  : " COURSE_NAME_TH
read -rp "Repo slug (kebab-case, e.g. 'kubernetes-101')            : " SLUG
read -rp "Tagline (English, ≤80 chars)                             : " TAGLINE
read -rp "Tagline (Thai, ≤80 chars)                                : " TAGLINE_TH
read -rp "Author (e.g. 'Supachai Jaturaprom')                      : " AUTHOR
read -rp "Author handle (GitHub username, e.g. 'supachai-j')       : " AUTHOR_HANDLE
read -rp "Domain description (one paragraph, for wiki SCHEMA.md)   : " DOMAIN_DESCRIPTION

REPO_URL="https://github.com/${AUTHOR_HANDLE}/${SLUG}"
LIVE_URL="https://${AUTHOR_HANDLE}.github.io/${SLUG}/"

echo
echo "Replacing tokens with:"
echo "  COURSE_NAME         = $COURSE_NAME"
echo "  COURSE_NAME_TH      = $COURSE_NAME_TH"
echo "  SLUG                = $SLUG"
echo "  TAGLINE             = $TAGLINE"
echo "  AUTHOR              = $AUTHOR"
echo "  REPO_URL            = $REPO_URL"
echo "  LIVE_URL            = $LIVE_URL"
echo

read -rp "Proceed? [y/N] " confirm
case "$confirm" in
  y|Y) ;;
  *) echo "Aborted."; exit 0 ;;
esac

# Cross-platform sed (BSD/macOS vs GNU/Linux)
if [[ "$(uname)" == "Darwin" ]]; then SED_INPLACE=(-i '' -E); else SED_INPLACE=(-i -E); fi

# Files to process
TARGET_FILES=$(find . -type f \( -name "*.html" -o -name "*.md" \) \
  ! -path "./.git/*" ! -path "./node_modules/*" ! -name "setup.sh" ! -name "README.md")

# Escape replacement strings for sed
escape() { printf '%s' "$1" | sed -e 's/[\/&|]/\\&/g'; }

E_COURSE_NAME=$(escape "$COURSE_NAME")
E_COURSE_NAME_TH=$(escape "$COURSE_NAME_TH")
E_SLUG=$(escape "$SLUG")
E_TAGLINE=$(escape "$TAGLINE")
E_TAGLINE_TH=$(escape "$TAGLINE_TH")
E_AUTHOR=$(escape "$AUTHOR")
E_AUTHOR_HANDLE=$(escape "$AUTHOR_HANDLE")
E_DOMAIN_DESCRIPTION=$(escape "$DOMAIN_DESCRIPTION")
E_REPO_URL=$(escape "$REPO_URL")
E_LIVE_URL=$(escape "$LIVE_URL")

while IFS= read -r f; do
  sed "${SED_INPLACE[@]}" \
    "s|\\{\\{COURSE_NAME_TH\\}\\}|${E_COURSE_NAME_TH}|g; \
     s|\\{\\{COURSE_NAME\\}\\}|${E_COURSE_NAME}|g; \
     s|\\{\\{SLUG\\}\\}|${E_SLUG}|g; \
     s|\\{\\{TAGLINE_TH\\}\\}|${E_TAGLINE_TH}|g; \
     s|\\{\\{TAGLINE\\}\\}|${E_TAGLINE}|g; \
     s|\\{\\{AUTHOR_HANDLE\\}\\}|${E_AUTHOR_HANDLE}|g; \
     s|\\{\\{AUTHOR\\}\\}|${E_AUTHOR}|g; \
     s|\\{\\{DOMAIN_DESCRIPTION\\}\\}|${E_DOMAIN_DESCRIPTION}|g; \
     s|\\{\\{REPO_URL\\}\\}|${E_REPO_URL}|g; \
     s|\\{\\{LIVE_URL\\}\\}|${E_LIVE_URL}|g" \
    "$f"
done <<< "$TARGET_FILES"

# Replace this README so it reflects the new course (move template README to TEMPLATE-README.md)
if [ -f "README.md" ]; then mv README.md TEMPLATE-README.md 2>/dev/null || true; fi
cat > README.md <<EOF
# ${COURSE_NAME}

> ${TAGLINE}

${DOMAIN_DESCRIPTION}

🌐 **Live:** ${LIVE_URL}

## What's inside

- \`index.html\` — landing page
- \`course-en.html\` / \`course-th.html\` — self-paced courses
- \`slides/\` — reveal.js decks
- \`wiki/\` — cited knowledge pages
- \`raw/\` — primary sources (verbatim, never edited)

## Build

No build step. Open \`index.html\` in a browser, or push to GitHub Pages.

## License

Prose CC-BY-4.0 · Code Apache-2.0

---

_This course was scaffolded from [course-portal-template](https://github.com/supachai-j/course-portal-template). Original template README is preserved at \`TEMPLATE-README.md\`._
EOF

# Self-delete (the setup script is one-shot)
echo
echo "✓ Tokens replaced across HTML/Markdown files."
echo "✓ TEMPLATE-README.md preserved · README.md regenerated."
echo
echo "Next steps:"
echo "  1. rm setup.sh           # one-shot script, no longer needed"
echo "  2. Capture primary sources into raw/"
echo "  3. Write wiki/ pages with citations"
echo "  4. Fill in module bodies in course-en.html"
echo "  5. git init -b main && git add . && git commit -m 'Initial: ${COURSE_NAME}'"
echo "  6. gh repo create ${AUTHOR_HANDLE}/${SLUG} --public --source=. --push"
echo "  7. gh api -X POST /repos/${AUTHOR_HANDLE}/${SLUG}/pages \\"
echo "       -f \"build_type=legacy\" -f \"source[branch]=main\" -f \"source[path]=/\""
echo
