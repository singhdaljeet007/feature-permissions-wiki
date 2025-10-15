#!/bin/bash

# GitHub Wiki Conversion Script
# Converts existing markdown documentation to GitHub Wiki format

set -e

echo "🚀 Converting documentation to GitHub Wiki format..."

# Source and destination directories
SOURCE_DIR="../"
WIKI_DIR="."

# Function to convert markdown links to wiki links
convert_links() {
    local file=$1
    # Convert [Text](File.md) to [[Page Name]]
    sed -i.bak 's/\[([^]]*)\](\([^)]*\)\.md)/[[\1]]/g' "$file"
    # Remove .bak files
    rm -f "${file}.bak"
}

# Function to create wiki page name from file name
wiki_page_name() {
    local filename=$1
    # Remove .md extension
    local name="${filename%.md}"
    # Replace underscores and spaces with hyphens
    name="${name//_/-}"
    name="${name// /-}"
    echo "$name"
}

echo "📝 Creating wiki pages..."

# Copy and convert core pages
cp "../clickup/page-01-overview.md" "./Quick-Start-Guide.md"
cp "../clickup/page-02-core-concepts.md" "./Core-Concepts.md"
cp "../clickup/page-03-jwt-authentication.md" "./JWT-Authentication.md"
cp "../clickup/page-08-api-reference.md" "./API-Reference.md"
cp "../clickup/page-16-quick-reference.md" "./Quick-Reference.md"
cp "../clickup/page-17-hierarchical-permissions.md" "./Hierarchical-Permissions-Detailed.md"

# Copy NEW hierarchical permissions pages (already in wiki format)
echo "🆕 Copying new hierarchical permissions documentation..."
# Note: Hierarchical-Permissions.md and Whats-New.md are already in wiki format
# They don't need to be copied as they're already in this directory

# Copy comprehensive guides
cp "../NAVIGATION_MIGRATION_GUIDE.md" "./Navigation-Migration-Guide.md"
cp "../IMPLEMENTATION_GUIDE.md" "./Implementation-Guide.md"
cp "../JWT_AUTHENTICATION.md" "./JWT-Authentication-Extended.md"
cp "../CHEAT_SHEET.md" "./Troubleshooting.md"

# Copy NEW hierarchical system guides
cp "../HIERARCHICAL_PERMISSIONS.md" "./Hierarchical-Permissions-Complete.md"
cp "../OWNERSHIP_HIERARCHY.md" "./Ownership-Hierarchy-Guide.md"
cp "../COMPLETE_USAGE_GUIDE.md" "./Complete-Usage-Guide.md"

echo "✅ Wiki pages created!"
echo ""
echo "📂 Generated files:"
ls -1 *.md | grep -v "^Home.md" | grep -v "^_Sidebar.md" | grep -v "WIKI_SETUP_GUIDE.md" | grep -v "README.md"

echo ""
echo "🆕 New hierarchical permissions files:"
echo "  - Hierarchical-Permissions.md (already in wiki format)"
echo "  - Whats-New.md (already in wiki format)"
echo "  - Hierarchical-Permissions-Complete.md (from main docs)"
echo "  - Ownership-Hierarchy-Guide.md (from main docs)"
echo "  - Complete-Usage-Guide.md (from main docs)"
echo "  - Hierarchical-Permissions-Detailed.md (from ClickUp page-17)"

echo ""
echo "🎯 Next steps:"
echo "1. Review all generated files (including new hierarchical docs)"
echo "2. Clone wiki: git clone https://github.com/your-org/repo.wiki.git"
echo "3. Copy ALL files: cp *.md ../repo.wiki/"
echo "4. Push with message:"
echo "   cd ../repo.wiki"
echo "   git add ."
echo "   git commit -m 'Add hierarchical permissions and ownership cascade documentation'"
echo "   git push"
echo ""
echo "📊 Summary:"
echo "  - Core pages: 5"
echo "  - Comprehensive guides: 4"
echo "  - 🆕 Hierarchical system docs: 6"
echo "  - Total wiki pages: 15+"
echo ""
echo "✨ Done! Ready to push to GitHub Wiki!"

