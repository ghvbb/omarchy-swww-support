#!/bin/bash

# Target directory and file
BIN_DIR="$HOME/.local/share/omarchy/bin"
SCRIPT_NAME="omarchy-theme-bg-next.sh"
SCRIPT_PATH="$BIN_DIR/$SCRIPT_NAME"

# Create directory if it doesn't exist
mkdir -p "$BIN_DIR"

# Write the script
cat > "$SCRIPT_PATH" <<'EOF'
#!/bin/bash

THEME_NAME=$(cat "$HOME/.config/omarchy/current/theme.name" 2>/dev/null)
THEME_BACKGROUNDS_PATH="$HOME/.config/omarchy/current/theme/backgrounds/"
USER_BACKGROUNDS_PATH="$HOME/.config/omarchy/backgrounds/$THEME_NAME/"
CURRENT_BACKGROUND_LINK="$HOME/.config/omarchy/current/background"

mapfile -d '' -t BACKGROUNDS < <(find -L "$USER_BACKGROUNDS_PATH" "$THEME_BACKGROUNDS_PATH" -maxdepth 1 -type f -print0 2>/dev/null | sort -z)
TOTAL=${#BACKGROUNDS[@]}

if [[ $TOTAL -eq 0 ]]; then
  notify-send "No background was found for theme" -t 2000
  swww img --color 000000
  exit 0
fi

if [[ -L "$CURRENT_BACKGROUND_LINK" ]]; then
  CURRENT_BACKGROUND=$(readlink "$CURRENT_BACKGROUND_LINK")
else
  CURRENT_BACKGROUND=""
fi

INDEX=-1
for i in "${!BACKGROUNDS[@]}"; do
  if [[ "${BACKGROUNDS[$i]}" == "$CURRENT_BACKGROUND" ]]; then
    INDEX=$i
    break
  fi
done

if [[ $INDEX -eq -1 ]]; then
  NEW_BACKGROUND="${BACKGROUNDS[0]}"
else
  NEXT_INDEX=$(((INDEX + 1) % TOTAL))
  NEW_BACKGROUND="${BACKGROUNDS[$NEXT_INDEX]}"
fi

ln -nsf "$NEW_BACKGROUND" "$CURRENT_BACKGROUND_LINK"

swww img "$CURRENT_BACKGROUND_LINK" \
  --transition-type grow \
  --transition-pos center \
  --transition-duration 0.9 \
  --transition-fps 120
EOF

# Make it executable
chmod +x "$SCRIPT_PATH"

# Simple progress animation
echo "Installing..."
for i in {1..3}; do
    sleep 0.5
    echo -n "."
done
sleep 0.5
echo -e "\n--------------- 100%"
echo "Now swaybg removed! Enjoy your swww engine"
