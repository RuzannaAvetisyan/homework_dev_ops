# Simple settings

# 1 = print actions only, 0 = actually move files
DRY_RUN=0

# Skip hidden files starting with dot (1 = skip, 0 = process)
SKIP_HIDDEN=1

# What to skip entirely
EXCLUDE_NAMES=("module" "system_file" "config.sh" "rules.sh" "organize.sh")

# Destination folders
IMG_DIR="images"
DOC_DIR="docs"
SHELL_DIR="scripts"
OTHER_DIR="other"

# Extension lists
IMG_EXTS=("jpg" "jpeg" "png" "gif")
DOC_EXTS=("txt" "md")
SHELL_EXTS=("sh")
