#!/bin/bash

# List all available wordlists from SecLists
# Useful for discovering new wordlists to add to the menu

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

SECLISTS_BASE="/usr/share/wordlists/seclists"

# Check if custom path provided
if [[ -n "$1" ]]; then
    SECLISTS_BASE="$1"
fi

if [[ ! -d "$SECLISTS_BASE" ]]; then
    echo -e "${RED}[✗] SecLists non trouvé: $SECLISTS_BASE${NC}"
    echo "Usage: $0 [chemin-vers-seclists]"
    exit 1
fi

echo -e "${BOLD}${CYAN}"
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║         SecLists Wordlists Explorer                   ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo -e "${NC}\n"

echo -e "${YELLOW}Base: $SECLISTS_BASE${NC}\n"

# Function to list wordlists in a category
list_category() {
    local category=$1
    local path=$2
    local color=$3

    if [[ ! -d "$SECLISTS_BASE/$path" ]]; then
        return
    fi

    echo -e "${color}${BOLD}═══ $category ═══${NC}"

    # Count files
    local count=$(find "$SECLISTS_BASE/$path" -type f \( -name "*.txt" -o -name "*.fuzz.txt" \) 2>/dev/null | wc -l)
    echo -e "${BLUE}Wordlists trouvées: $count${NC}\n"

    # List files with size
    find "$SECLISTS_BASE/$path" -type f \( -name "*.txt" -o -name "*.fuzz.txt" \) 2>/dev/null | while read file; do
        size=$(du -h "$file" | cut -f1)
        lines=$(wc -l < "$file" 2>/dev/null || echo "?")
        basename=$(basename "$file")
        relpath=${file#$SECLISTS_BASE/}

        # Format output
        printf "${GREEN}%-50s${NC} ${YELLOW}%8s${NC} ${CYAN}%10s lines${NC}\n" "$basename" "$size" "$lines"
    done | sort

    echo ""
}

# Menu
if [[ "$2" == "--all" ]] || [[ "$2" == "-a" ]]; then
    # List all categories
    list_category "Web Content Discovery" "Discovery/Web-Content" "$GREEN"
    list_category "DNS & Subdomains" "Discovery/DNS" "$BLUE"
    list_category "Infrastructure" "Discovery/Infrastructure" "$CYAN"
    list_category "CMS" "Discovery/Web-Content/CMS" "$MAGENTA"
    list_category "API" "Discovery/Web-Content/api" "$YELLOW"
    list_category "Fuzzing" "Fuzzing" "$RED"
else
    echo -e "${BOLD}Sélectionnez une catégorie:${NC}\n"
    echo -e "  ${GREEN}1.${NC} Web Content Discovery"
    echo -e "  ${GREEN}2.${NC} DNS & Subdomains"
    echo -e "  ${GREEN}3.${NC} Infrastructure"
    echo -e "  ${GREEN}4.${NC} CMS Specific"
    echo -e "  ${GREEN}5.${NC} API Endpoints"
    echo -e "  ${GREEN}6.${NC} Fuzzing Patterns"
    echo -e "  ${GREEN}7.${NC} Toutes les catégories"
    echo -e "  ${GREEN}8.${NC} Rechercher par nom"
    echo ""
    read -p "Choix: " choice

    case $choice in
        1) list_category "Web Content Discovery" "Discovery/Web-Content" "$GREEN" ;;
        2) list_category "DNS & Subdomains" "Discovery/DNS" "$BLUE" ;;
        3) list_category "Infrastructure" "Discovery/Infrastructure" "$CYAN" ;;
        4) list_category "CMS" "Discovery/Web-Content/CMS" "$MAGENTA" ;;
        5) list_category "API" "Discovery/Web-Content/api" "$YELLOW" ;;
        6) list_category "Fuzzing" "Fuzzing" "$RED" ;;
        7)
            list_category "Web Content Discovery" "Discovery/Web-Content" "$GREEN"
            list_category "DNS & Subdomains" "Discovery/DNS" "$BLUE"
            list_category "Infrastructure" "Discovery/Infrastructure" "$CYAN"
            list_category "CMS" "Discovery/Web-Content/CMS" "$MAGENTA"
            list_category "API" "Discovery/Web-Content/api" "$YELLOW"
            list_category "Fuzzing" "Fuzzing" "$RED"
            ;;
        8)
            read -p "Terme de recherche: " search_term
            echo -e "\n${YELLOW}Recherche de '$search_term'...${NC}\n"
            find "$SECLISTS_BASE" -type f -iname "*$search_term*.txt" 2>/dev/null | while read file; do
                size=$(du -h "$file" | cut -f1)
                lines=$(wc -l < "$file" 2>/dev/null || echo "?")
                relpath=${file#$SECLISTS_BASE/}

                printf "${GREEN}%-70s${NC} ${YELLOW}%8s${NC} ${CYAN}%10s lines${NC}\n" "$relpath" "$size" "$lines"
            done | sort
            echo ""
            ;;
        *)
            echo -e "${RED}Choix invalide${NC}"
            ;;
    esac
fi

# Statistics
echo -e "${BOLD}${CYAN}═══ Statistiques Globales ═══${NC}"
total_wordlists=$(find "$SECLISTS_BASE" -type f \( -name "*.txt" -o -name "*.fuzz.txt" \) 2>/dev/null | wc -l)
total_size=$(du -sh "$SECLISTS_BASE" 2>/dev/null | cut -f1)
echo -e "Total wordlists: ${GREEN}$total_wordlists${NC}"
echo -e "Taille totale: ${GREEN}$total_size${NC}"
echo ""
