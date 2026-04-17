#!/bin/bash
# Install and configure mise tools

# Install mise if not present
if ! command -v mise &> /dev/null; then
    echo "📦 Installing mise..."
    curl https://mise.run | sh
    echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
fi

echo "🔧 Configuring mise tools..."
~/.local/bin/mise install --yes 2>/dev/null || true
echo "✅ Mise configuration complete"
