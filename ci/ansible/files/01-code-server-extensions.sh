#!/bin/bash
# Install VS Code extensions from extensions.txt

EXTENSIONS_FILE="/entrypoint.d/extensions.txt"

if [ -f "$EXTENSIONS_FILE" ]; then
    echo "📦 Installing VS Code extensions..."
    while IFS= read -r extension || [ -n "$extension" ]; do
        # Skip comments and empty lines
        [[ "$extension" =~ ^#.*$ ]] && continue
        [[ -z "$extension" ]] && continue

        echo "  Installing: $extension"
        code-server --install-extension "$extension" --force 2>/dev/null || true
    done < "$EXTENSIONS_FILE"
    echo "✅ Extensions installation complete"
else
    echo "⚠️ No extensions.txt found"
fi
