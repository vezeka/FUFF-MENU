#!/bin/bash

# FUFF-MENU - Advanced Fuzzing Menu System
# Interactive menu for ffuf with organized wordlists

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Base path for wordlists (modify if needed)
WORDLIST_BASE="/usr/share/wordlists/seclists"

# Check if ffuf is installed
if ! command -v ffuf &> /dev/null; then
    echo -e "${RED}[!] ffuf n'est pas installé. Installez-le avec: sudo apt install ffuf${NC}"
    exit 1
fi

# Create output directory
OUTPUT_DIR="$HOME/Recon/Target"
mkdir -p "$OUTPUT_DIR"

# Check if wordlist exists
check_wordlist() {
    if [[ ! -f "$SELECTED_WORDLIST" ]]; then
        echo -e "${RED}[!] Erreur: Wordlist introuvable${NC}"
        echo -e "${YELLOW}[*] Chemin: $SELECTED_WORDLIST${NC}"
        echo -e "${YELLOW}[*] Vérifiez que SecLists est correctement installé${NC}"
        echo -e "${YELLOW}[*] Lancez: ./setup.sh pour configurer les chemins${NC}"
        read -p "Appuyez sur Entrée pour continuer..."
        return 1
    fi
    return 0
}

# Banner
show_banner() {
    clear
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  ${BOLD}FUFF-MENU${NC} - Advanced Web Fuzzing Tool              ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  Powered by ffuf                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Main menu categories
show_main_menu() {
    echo -e "${BOLD}${BLUE}[+] Sélectionnez une catégorie de fuzzing:${NC}\n"
    echo -e "  ${GREEN}1.${NC} Web Content Discovery (Répertoires, fichiers, extensions)"
    echo -e "  ${GREEN}2.${NC} DNS & Subdomain Enumeration"
    echo -e "  ${GREEN}3.${NC} API Endpoints Fuzzing"
    echo -e "  ${GREEN}4.${NC} CMS-Specific Fuzzing (WordPress, Drupal, Joomla, etc.)"
    echo -e "  ${GREEN}5.${NC} Infrastructure Scanning"
    echo -e "  ${GREEN}6.${NC} Custom Wordlist (Spécifiez votre propre chemin)"
    echo -e "  ${RED}0.${NC} Quitter"
    echo ""
    read -p "Choix: " MAIN_CHOICE
}

# Web Content Discovery menu
web_content_menu() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Web Content Discovery${NC}\n"

    declare -A WEB_WORDLISTS
    WEB_WORDLISTS=(
        ["1"]="common.txt|Common paths (4000+ entries)"
        ["2"]="big.txt|Big wordlist (20000+ entries)"
        ["3"]="directory-list-2.3-small.txt|Directory List Small (87000+ entries)"
        ["4"]="directory-list-2.3-medium.txt|Directory List Medium (220000+ entries)"
        ["5"]="raft-medium-directories.txt|RAFT Medium Directories"
        ["6"]="raft-large-directories.txt|RAFT Large Directories"
        ["7"]="quickhits.txt|Quick Hits (common files)"
        ["8"]="web-extensions.txt|Common Web Extensions"
        ["9"]="Web-Servers/Apache.txt|Apache specific"
        ["10"]="Web-Servers/nginx.txt|Nginx specific"
        ["11"]="Web-Servers/IIS.txt|IIS specific"
        ["12"]="Common-DB-Backups.txt|Database Backup Files"
        ["13"]="versioning_metafiles.txt|Version Control Files (.git, .svn)"
    )

    for key in $(echo "${!WEB_WORDLISTS[@]}" | tr ' ' '\n' | sort -n); do
        IFS='|' read -r file desc <<< "${WEB_WORDLISTS[$key]}"
        echo -e "  ${GREEN}$key.${NC} $desc"
    done
    echo -e "  ${RED}0.${NC} Retour"
    echo ""
    read -p "Choix: " choice

    if [[ "$choice" == "0" ]]; then
        return
    fi

    if [[ -n "${WEB_WORDLISTS[$choice]}" ]]; then
        IFS='|' read -r file desc <<< "${WEB_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Web-Content/$file"
        WORDLIST_NAME="$desc"
        if check_wordlist; then
            configure_fuzzing_mode
        fi
    else
        echo -e "${RED}[!] Choix invalide${NC}"
        sleep 2
        web_content_menu
    fi
}

# DNS/Subdomain menu
dns_menu() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] DNS & Subdomain Enumeration${NC}\n"

    declare -A DNS_WORDLISTS
    DNS_WORDLISTS=(
        ["1"]="subdomains-top1million-5000.txt|Top 5000 Subdomains"
        ["2"]="subdomains-top1million-20000.txt|Top 20000 Subdomains"
        ["3"]="subdomains-top1million-110000.txt|Top 110000 Subdomains"
        ["4"]="bitquark-subdomains-top100000.txt|Bitquark Top 100000"
        ["5"]="dns-Jhaddix.txt|Jhaddix DNS List"
        ["6"]="combined_subdomains.txt|Combined Subdomains"
        ["7"]="n0kovo_subdomains.txt|N0kovo Subdomains"
        ["8"]="deepmagic.com-prefixes-top50000.txt|Deepmagic 50000"
    )

    for key in $(echo "${!DNS_WORDLISTS[@]}" | tr ' ' '\n' | sort -n); do
        IFS='|' read -r file desc <<< "${DNS_WORDLISTS[$key]}"
        echo -e "  ${GREEN}$key.${NC} $desc"
    done
    echo -e "  ${RED}0.${NC} Retour"
    echo ""
    read -p "Choix: " choice

    if [[ "$choice" == "0" ]]; then
        return
    fi

    if [[ -n "${DNS_WORDLISTS[$choice]}" ]]; then
        IFS='|' read -r file desc <<< "${DNS_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/DNS/$file"
        WORDLIST_NAME="$desc"
        FUZZING_MODE="subdomain"
        if check_wordlist; then
            get_target_url
        fi
    else
        echo -e "${RED}[!] Choix invalide${NC}"
        sleep 2
        dns_menu
    fi
}

# API Endpoints menu
api_menu() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] API Endpoints Fuzzing${NC}\n"

    declare -A API_WORDLISTS
    API_WORDLISTS=(
        ["1"]="api-endpoints.txt|Common API Endpoints"
        ["2"]="api-endpoints-res.txt|RESTful API Endpoints"
        ["3"]="api-seen-in-wild.txt|API Paths Seen in Wild"
        ["4"]="common-api-endpoints-mazen160.txt|Mazen160 API List"
        ["5"]="actions.txt|API Actions"
        ["6"]="objects.txt|API Objects"
        ["7"]="graphql.txt|GraphQL Queries"
        ["8"]="hashicorp-vault.txt|Hashicorp Vault"
    )

    for key in $(echo "${!API_WORDLISTS[@]}" | tr ' ' '\n' | sort -n); do
        IFS='|' read -r file desc <<< "${API_WORDLISTS[$key]}"
        echo -e "  ${GREEN}$key.${NC} $desc"
    done
    echo -e "  ${RED}0.${NC} Retour"
    echo ""
    read -p "Choix: " choice

    if [[ "$choice" == "0" ]]; then
        return
    fi

    if [[ "$choice" == "1" ]] || [[ "$choice" == "2" ]] || [[ "$choice" == "3" ]] || [[ "$choice" == "4" ]]; then
        IFS='|' read -r file desc <<< "${API_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Web-Content/api/$file"
    elif [[ "$choice" == "8" ]]; then
        IFS='|' read -r file desc <<< "${API_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Web-Content/$file"
    else
        if [[ -n "${API_WORDLISTS[$choice]}" ]]; then
            IFS='|' read -r file desc <<< "${API_WORDLISTS[$choice]}"
            SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Web-Content/api/$file"
        fi
    fi

    if [[ -n "${API_WORDLISTS[$choice]}" ]]; then
        WORDLIST_NAME="$desc"
        if check_wordlist; then
            configure_fuzzing_mode
        fi
    else
        echo -e "${RED}[!] Choix invalide${NC}"
        sleep 2
        api_menu
    fi
}

# CMS-Specific menu
cms_menu() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] CMS-Specific Fuzzing${NC}\n"

    declare -A CMS_WORDLISTS
    CMS_WORDLISTS=(
        ["1"]="wordpress.fuzz.txt|WordPress Complete"
        ["2"]="wp-plugins.fuzz.txt|WordPress Plugins"
        ["3"]="wp-themes.fuzz.txt|WordPress Themes"
        ["4"]="Drupal.txt|Drupal Complete"
        ["5"]="joomla-plugins.fuzz.txt|Joomla Plugins"
        ["6"]="joomla-themes.fuzz.txt|Joomla Themes"
        ["7"]="Sharepoint.txt|SharePoint"
        ["8"]="trickest-cms-wordlist/magento.txt|Magento"
        ["9"]="shopware.txt|Shopware"
        ["10"]="Django.txt|Django"
    )

    for key in $(echo "${!CMS_WORDLISTS[@]}" | tr ' ' '\n' | sort -n); do
        IFS='|' read -r file desc <<< "${CMS_WORDLISTS[$key]}"
        echo -e "  ${GREEN}$key.${NC} $desc"
    done
    echo -e "  ${RED}0.${NC} Retour"
    echo ""
    read -p "Choix: " choice

    if [[ "$choice" == "0" ]]; then
        return
    fi

    if [[ -n "${CMS_WORDLISTS[$choice]}" ]]; then
        IFS='|' read -r file desc <<< "${CMS_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Web-Content/CMS/$file"
        WORDLIST_NAME="$desc"
        if check_wordlist; then
            configure_fuzzing_mode
        fi
    else
        echo -e "${RED}[!] Choix invalide${NC}"
        sleep 2
        cms_menu
    fi
}

# Infrastructure menu
infrastructure_menu() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Infrastructure Scanning${NC}\n"

    declare -A INFRA_WORDLISTS
    INFRA_WORDLISTS=(
        ["1"]="nmap-ports-top1000.txt|Top 1000 Ports"
        ["2"]="common-http-ports.txt|Common HTTP Ports"
        ["3"]="common-router-ips.txt|Common Router IPs"
    )

    for key in $(echo "${!INFRA_WORDLISTS[@]}" | tr ' ' '\n' | sort -n); do
        IFS='|' read -r file desc <<< "${INFRA_WORDLISTS[$key]}"
        echo -e "  ${GREEN}$key.${NC} $desc"
    done
    echo -e "  ${RED}0.${NC} Retour"
    echo ""
    read -p "Choix: " choice

    if [[ "$choice" == "0" ]]; then
        return
    fi

    if [[ -n "${INFRA_WORDLISTS[$choice]}" ]]; then
        IFS='|' read -r file desc <<< "${INFRA_WORDLISTS[$choice]}"
        SELECTED_WORDLIST="$WORDLIST_BASE/Discovery/Infrastructure/$file"
        WORDLIST_NAME="$desc"
        if check_wordlist; then
            configure_fuzzing_mode
        fi
    else
        echo -e "${RED}[!] Choix invalide${NC}"
        sleep 2
        infrastructure_menu
    fi
}

# Custom wordlist
custom_wordlist() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Custom Wordlist${NC}\n"
    read -p "Chemin complet de votre wordlist: " custom_path

    if [[ -f "$custom_path" ]]; then
        SELECTED_WORDLIST="$custom_path"
        WORDLIST_NAME="Custom: $(basename $custom_path)"
        configure_fuzzing_mode
    else
        echo -e "${RED}[!] Fichier introuvable: $custom_path${NC}"
        sleep 2
    fi
}

# Configure fuzzing mode
configure_fuzzing_mode() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Mode de Fuzzing${NC}\n"
    echo -e "Wordlist sélectionnée: ${GREEN}$WORDLIST_NAME${NC}\n"

    echo -e "  ${GREEN}1.${NC} Directory/File Fuzzing (https://target.com/FUZZ)"
    echo -e "  ${GREEN}2.${NC} Subdomain Fuzzing (https://FUZZ.target.com)"
    echo -e "  ${GREEN}3.${NC} Extension Fuzzing (https://target.com/page.FUZZ)"
    echo -e "  ${GREEN}4.${NC} Parameter Fuzzing (https://target.com/page?FUZZ=value)"
    echo -e "  ${GREEN}5.${NC} Value Fuzzing (https://target.com/page?param=FUZZ)"
    echo -e "  ${GREEN}6.${NC} Custom Position (Définir manuellement)"
    echo ""
    read -p "Choix: " mode_choice

    case $mode_choice in
        1) FUZZING_MODE="directory" ;;
        2) FUZZING_MODE="subdomain" ;;
        3) FUZZING_MODE="extension" ;;
        4) FUZZING_MODE="parameter" ;;
        5) FUZZING_MODE="value" ;;
        6) FUZZING_MODE="custom" ;;
        *) echo -e "${RED}[!] Choix invalide${NC}"; sleep 2; configure_fuzzing_mode; return ;;
    esac

    get_target_url
}

# Get target URL
get_target_url() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Configuration de la cible${NC}\n"
    echo -e "Wordlist: ${GREEN}$WORDLIST_NAME${NC}"
    echo -e "Mode: ${GREEN}$FUZZING_MODE${NC}\n"

    echo -e "  ${GREEN}1.${NC} URL unique"
    echo -e "  ${GREEN}2.${NC} Fichier de URLs/domaines"
    echo ""
    read -p "Choix: " target_choice

    case $target_choice in
        1)
            read -p "Entrez l'URL cible: " TARGET_URL
            configure_advanced_options
            ;;
        2)
            read -p "Chemin du fichier contenant les URLs: " TARGET_FILE
            if [[ ! -f "$TARGET_FILE" ]]; then
                echo -e "${RED}[!] Fichier introuvable${NC}"
                sleep 2
                get_target_url
                return
            fi
            configure_advanced_options
            ;;
        *)
            echo -e "${RED}[!] Choix invalide${NC}"
            sleep 2
            get_target_url
            ;;
    esac
}

# Advanced ffuf options
configure_advanced_options() {
    show_banner
    echo -e "${BOLD}${BLUE}[+] Options Avancées${NC}\n"

    # Default values
    MATCH_CODES="200,204,301,302,307,401,403"
    THREADS="40"
    TIMEOUT="10"
    RATE_LIMIT=""
    RECURSION="false"
    RECURSION_DEPTH="2"
    FOLLOW_REDIRECTS="false"
    FILTERS=""

    echo -e "Configuration actuelle:"
    echo -e "  Match Codes: ${GREEN}$MATCH_CODES${NC}"
    echo -e "  Threads: ${GREEN}$THREADS${NC}"
    echo -e "  Timeout: ${GREEN}$TIMEOUT${NC}s"
    echo ""

    read -p "Modifier les options avancées? (y/N): " modify

    if [[ "$modify" =~ ^[Yy]$ ]]; then
        read -p "Match codes (default: $MATCH_CODES): " input_codes
        [[ -n "$input_codes" ]] && MATCH_CODES="$input_codes"

        read -p "Nombre de threads (default: $THREADS): " input_threads
        [[ -n "$input_threads" ]] && THREADS="$input_threads"

        read -p "Timeout en secondes (default: $TIMEOUT): " input_timeout
        [[ -n "$input_timeout" ]] && TIMEOUT="$input_timeout"

        read -p "Rate limit (requests/sec, vide pour aucun): " input_rate
        [[ -n "$input_rate" ]] && RATE_LIMIT="-rate $input_rate"

        read -p "Activer la récursion? (y/N): " input_recursion
        if [[ "$input_recursion" =~ ^[Yy]$ ]]; then
            RECURSION="true"
            read -p "Profondeur de récursion (default: 2): " input_depth
            [[ -n "$input_depth" ]] && RECURSION_DEPTH="$input_depth"
        fi

        read -p "Suivre les redirections? (y/N): " input_redirects
        [[ "$input_redirects" =~ ^[Yy]$ ]] && FOLLOW_REDIRECTS="true"

        echo ""
        echo -e "${YELLOW}Filtres disponibles:${NC}"
        echo "  -fs: Filter by response size (ex: -fs 4242)"
        echo "  -fw: Filter by word count (ex: -fw 42)"
        echo "  -fl: Filter by line count (ex: -fl 42)"
        echo "  -fc: Filter by status code (ex: -fc 404)"
        read -p "Ajouter des filtres? (ex: -fs 0 -fc 404, vide pour aucun): " FILTERS
    fi

    start_fuzzing
}

# Extract base domain
extract_base_domain() {
    local url=$1
    local cleaned=${url#http://}
    cleaned=${cleaned#https://}
    cleaned=${cleaned%%/*}
    echo "$cleaned" | rev | cut -d'.' -f1-2 | rev
}

# Main fuzzing function
start_fuzzing() {
    show_banner
    echo -e "${BOLD}${GREEN}[+] Démarrage du Fuzzing...${NC}\n"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "  Wordlist: ${YELLOW}$WORDLIST_NAME${NC}"
    echo -e "  Mode: ${YELLOW}$FUZZING_MODE${NC}"
    echo -e "  Match Codes: ${YELLOW}$MATCH_CODES${NC}"
    echo -e "  Threads: ${YELLOW}$THREADS${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}\n"

    # Build ffuf command
    build_ffuf_command() {
        local url=$1
        local base_domain=$(extract_base_domain "$url")
        local output_file="$OUTPUT_DIR/${base_domain}_${FUZZING_MODE}_results.txt"
        local temp_file="${base_domain}_temp.csv"

        # Build URL pattern based on fuzzing mode
        case $FUZZING_MODE in
            directory)
                FUZZ_URL="${url%/}/FUZZ"
                ;;
            subdomain)
                # Extract domain without subdomain
                local domain=$(echo "$url" | sed -E 's|https?://||' | sed -E 's|/.*||')
                FUZZ_URL="https://FUZZ.${domain}"
                ;;
            extension)
                FUZZ_URL="${url%/}/page.FUZZ"
                ;;
            parameter)
                FUZZ_URL="${url%/}/?FUZZ=test"
                ;;
            value)
                FUZZ_URL="${url%/}/?param=FUZZ"
                ;;
            custom)
                echo -e "${YELLOW}Utilisez 'FUZZ' comme placeholder${NC}"
                read -p "URL pattern: " FUZZ_URL
                ;;
        esac

        # Build command
        local cmd="ffuf -w $SELECTED_WORDLIST -u \"$FUZZ_URL\" -mc $MATCH_CODES -t $THREADS -timeout $TIMEOUT"

        [[ "$RECURSION" == "true" ]] && cmd="$cmd -recursion -recursion-depth $RECURSION_DEPTH"
        [[ "$FOLLOW_REDIRECTS" == "true" ]] && cmd="$cmd -r"
        [[ -n "$RATE_LIMIT" ]] && cmd="$cmd $RATE_LIMIT"
        [[ -n "$FILTERS" ]] && cmd="$cmd $FILTERS"

        cmd="$cmd -o \"$temp_file\" -of csv -c"

        echo -e "${BLUE}[*] Fuzzing: $FUZZ_URL${NC}"
        eval $cmd

        # Process results
        if [[ -f "$temp_file" ]]; then
            echo -e "\n${GREEN}[+] Résultats trouvés:${NC}"
            grep -E ",(200|204|301|302|307|401|403)," "$temp_file" | cut -d',' -f1,2 | column -t -s',' | tee -a "$output_file"
            rm -f "$temp_file"
            echo -e "\n${GREEN}[+] Résultats sauvegardés: $output_file${NC}"
        fi
    }

    # Execute fuzzing
    if [[ -n "$TARGET_URL" ]]; then
        build_ffuf_command "$TARGET_URL"
    elif [[ -n "$TARGET_FILE" ]]; then
        while IFS= read -r url; do
            [[ -z "$url" ]] && continue
            build_ffuf_command "$url"
        done < "$TARGET_FILE"
    fi

    echo -e "\n${GREEN}[✓] Fuzzing terminé!${NC}"
    echo -e "${YELLOW}Résultats dans: $OUTPUT_DIR/${NC}\n"

    read -p "Appuyez sur Entrée pour continuer..."
}

# Main loop
main() {
    while true; do
        show_banner
        show_main_menu

        case $MAIN_CHOICE in
            1) web_content_menu ;;
            2) dns_menu ;;
            3) api_menu ;;
            4) cms_menu ;;
            5) infrastructure_menu ;;
            6) custom_wordlist ;;
            0) echo -e "${GREEN}Au revoir!${NC}"; exit 0 ;;
            *) echo -e "${RED}[!] Choix invalide${NC}"; sleep 1 ;;
        esac
    done
}

# Run main
main
