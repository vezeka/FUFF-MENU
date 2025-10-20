#!/bin/bash

# FUFF-MENU Setup & Configuration Script
# Vérifie les dépendances et configure les chemins des wordlists

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
BOLD='\033[1m'

echo -e "${BOLD}${BLUE}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║           FUFF-MENU Setup & Configuration             ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}\n"

# Check ffuf installation
echo -e "${YELLOW}[*] Vérification de ffuf...${NC}"
if command -v ffuf &> /dev/null; then
    FFUF_VERSION=$(ffuf -V 2>&1 | head -1)
    echo -e "${GREEN}[✓] ffuf est installé: $FFUF_VERSION${NC}"
else
    echo -e "${RED}[✗] ffuf n'est pas installé${NC}"
    echo -e "${YELLOW}[*] Installation recommandée:${NC}"
    echo "    sudo apt update && sudo apt install ffuf"
    echo "    OU"
    echo "    go install github.com/ffuf/ffuf@latest"
    exit 1
fi

# Detect SecLists location
echo -e "\n${YELLOW}[*] Recherche de SecLists...${NC}"

POSSIBLE_PATHS=(
    "/usr/share/wordlists/seclists"
    "/usr/share/seclists"
    "/opt/SecLists"
    "$HOME/SecLists"
    "$HOME/wordlists/seclists"
    "/opt/wordlists/seclists"
)

SECLISTS_PATH=""
for path in "${POSSIBLE_PATHS[@]}"; do
    if [[ -d "$path/Discovery/Web-Content" ]]; then
        SECLISTS_PATH="$path"
        echo -e "${GREEN}[✓] SecLists trouvé: $SECLISTS_PATH${NC}"
        break
    fi
done

if [[ -z "$SECLISTS_PATH" ]]; then
    echo -e "${RED}[✗] SecLists non trouvé dans les emplacements standards${NC}"
    echo -e "${YELLOW}[*] Voulez-vous spécifier un chemin personnalisé? (y/N)${NC}"
    read -p "> " custom_choice

    if [[ "$custom_choice" =~ ^[Yy]$ ]]; then
        read -p "Chemin vers SecLists: " SECLISTS_PATH
        if [[ ! -d "$SECLISTS_PATH/Discovery/Web-Content" ]]; then
            echo -e "${RED}[✗] Chemin invalide${NC}"
            exit 1
        fi
    else
        echo -e "${YELLOW}[*] Installation recommandée:${NC}"
        echo "    sudo apt install seclists"
        echo "    OU"
        echo "    git clone https://github.com/danielmiessler/SecLists.git /usr/share/wordlists/seclists"
        exit 1
    fi
fi

# Update fuff-menu.sh with correct path
echo -e "\n${YELLOW}[*] Mise à jour de fuff-menu.sh avec le bon chemin...${NC}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MENU_SCRIPT="$SCRIPT_DIR/fuff-menu.sh"

if [[ -f "$MENU_SCRIPT" ]]; then
    # Backup original
    cp "$MENU_SCRIPT" "$MENU_SCRIPT.backup"

    # Update path
    sed -i "s|WORDLIST_BASE=.*|WORDLIST_BASE=\"$SECLISTS_PATH\"|" "$MENU_SCRIPT"

    echo -e "${GREEN}[✓] fuff-menu.sh mis à jour${NC}"
    echo -e "${BLUE}[i] Backup sauvegardé: $MENU_SCRIPT.backup${NC}"
else
    echo -e "${RED}[✗] fuff-menu.sh non trouvé${NC}"
    exit 1
fi

# Verify important wordlists
echo -e "\n${YELLOW}[*] Vérification des wordlists importantes...${NC}"

declare -A IMPORTANT_LISTS
IMPORTANT_LISTS=(
    ["common.txt"]="Discovery/Web-Content/common.txt"
    ["big.txt"]="Discovery/Web-Content/big.txt"
    ["directory-list-2.3-medium.txt"]="Discovery/Web-Content/directory-list-2.3-medium.txt"
    ["subdomains-top1million-5000.txt"]="Discovery/DNS/subdomains-top1million-5000.txt"
    ["api-endpoints.txt"]="Discovery/Web-Content/api/api-endpoints.txt"
)

MISSING_COUNT=0
for name in "${!IMPORTANT_LISTS[@]}"; do
    path="${IMPORTANT_LISTS[$name]}"
    if [[ -f "$SECLISTS_PATH/$path" ]]; then
        echo -e "${GREEN}  ✓${NC} $name"
    else
        echo -e "${RED}  ✗${NC} $name ${YELLOW}(manquant)${NC}"
        ((MISSING_COUNT++))
    fi
done

if [[ $MISSING_COUNT -gt 0 ]]; then
    echo -e "\n${YELLOW}[!] Attention: $MISSING_COUNT wordlists importantes manquantes${NC}"
    echo -e "${YELLOW}[*] Considérez la réinstallation complète de SecLists${NC}"
fi

# Create output directory
echo -e "\n${YELLOW}[*] Création du répertoire de sortie...${NC}"
OUTPUT_DIR="$HOME/Recon/Target"
mkdir -p "$OUTPUT_DIR"
echo -e "${GREEN}[✓] Répertoire créé: $OUTPUT_DIR${NC}"

# Summary
echo -e "\n${BOLD}${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${GREEN}║                  Configuration Terminée                   ║${NC}"
echo -e "${BOLD}${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"

echo -e "\n${CYAN}Résumé de la configuration:${NC}"
echo -e "  ffuf: ${GREEN}Installé${NC}"
echo -e "  SecLists: ${GREEN}$SECLISTS_PATH${NC}"
echo -e "  Output: ${GREEN}$OUTPUT_DIR${NC}"

if [[ $MISSING_COUNT -eq 0 ]]; then
    echo -e "\n${GREEN}${BOLD}[✓] Tout est prêt! Lancez le menu avec:${NC}"
    echo -e "    ${CYAN}./fuff-menu.sh${NC}"
else
    echo -e "\n${YELLOW}[!] Configuration complète mais certaines wordlists manquent${NC}"
    echo -e "    Vous pouvez quand même utiliser le menu avec:"
    echo -e "    ${CYAN}./fuff-menu.sh${NC}"
fi

echo ""
