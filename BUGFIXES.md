# Corrections Apportées à FUFF-MENU

## Bugs Corrigés

### 1. **Problème Principal: Capture de Sortie avec `read`**

**Symptôme**: Le menu affichait "Choix:" plusieurs fois en boucle

**Cause**: Dans la fonction `main()`, on utilisait:
```bash
choice=$(show_main_menu)
```

Cela capture la sortie standard de la fonction, mais quand `read -p` est utilisé à l'intérieur, stdin n'est pas disponible correctement, causant une boucle ou un comportement erratique.

**Solution**:
- Modifié `show_main_menu()` pour utiliser une variable globale `MAIN_CHOICE`
- Supprimé `echo "$choice"` de la fonction
- Modifié `main()` pour appeler directement `show_main_menu` sans capturer la sortie

**Avant**:
```bash
show_main_menu() {
    # ...
    read -p "Choix: " choice
    echo "$choice"  # ← Problème
}

main() {
    choice=$(show_main_menu)  # ← Problème
    case $choice in
        # ...
    esac
}
```

**Après**:
```bash
show_main_menu() {
    # ...
    read -p "Choix: " MAIN_CHOICE  # ← Variable globale
}

main() {
    show_main_menu  # ← Appel direct
    case $MAIN_CHOICE in  # ← Utilise la variable globale
        # ...
    esac
}
```

---

### 2. **Chemins de Wordlists Incorrects**

**Problème**: Certaines wordlists étaient référencées avec des chemins incomplets

**Corrections**:

#### Web Content Discovery
- `apache.txt` → `Web-Servers/Apache.txt`
- `nginx.txt` → `Web-Servers/nginx.txt`
- `IIS.txt` → `Web-Servers/IIS.txt`

#### CMS Menu
- `wordpress.txt` → `wordpress.fuzz.txt`
- `magento.txt` → `trickest-cms-wordlist/magento.txt`

---

### 3. **Option "Advanced Options" dans Menu Principal**

**Problème**: L'option 7 "Advanced Options" ne devrait pas être un choix principal car elle fait partie du workflow (elle est appelée après la sélection d'une wordlist et d'un mode).

**Solution**:
- Supprimé l'option 7 du menu principal
- Supprimé le case correspondant dans `main()`

---

### 4. **Vérification de l'Existence des Wordlists**

**Ajout**: Nouvelle fonction `check_wordlist()` qui vérifie si la wordlist existe avant de continuer

**Bénéfices**:
- Message d'erreur clair si une wordlist n'existe pas
- Indique le chemin exact recherché
- Suggère de lancer `./setup.sh`
- Évite les erreurs ffuf incompréhensibles

**Implémentation**:
```bash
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
```

Appliqué dans tous les menus:
- `web_content_menu()`
- `dns_menu()`
- `api_menu()`
- `cms_menu()`
- `infrastructure_menu()`

---

## Résumé des Modifications

### Fichier: `fuff-menu.sh`

| Ligne(s) | Type | Description |
|----------|------|-------------|
| 29-40 | Ajout | Fonction `check_wordlist()` |
| 51 | Modif | `read -p "Choix: " choice` → `MAIN_CHOICE` |
| 52 | Suppression | Supprimé `echo "$choice"` |
| 48 | Suppression | Supprimé option 7 "Advanced Options" |
| 69-71 | Modif | Chemins Web-Servers corrigés |
| 104-106 | Ajout | Vérification wordlist dans `web_content_menu()` |
| 148-150 | Ajout | Vérification wordlist dans `dns_menu()` |
| 201-204 | Ajout | Vérification wordlist dans `api_menu()` |
| 201 | Modif | `wordpress.txt` → `wordpress.fuzz.txt` |
| 208 | Modif | `magento.txt` → `trickest-cms-wordlist/magento.txt` |
| 247-249 | Ajout | Vérification wordlist dans `cms_menu()` |
| 285-287 | Ajout | Vérification wordlist dans `infrastructure_menu()` |
| 505-506 | Modif | `choice=$(show_main_menu)` → appel direct |
| 507 | Modif | `case $choice` → `case $MAIN_CHOICE` |
| 513 | Suppression | Supprimé case pour option 7 |

---

## Tests Recommandés

### 1. Test du Menu Principal
```bash
./fuff-menu.sh
# Vérifier que le menu s'affiche correctement
# Tester la navigation (1-6, 0 pour quitter)
```

### 2. Test de Sélection de Wordlist
```bash
# Dans le menu:
# 1 (Web Content Discovery)
# 1 (common.txt)
# Vérifier qu'il passe au mode de fuzzing
```

### 3. Test de Wordlist Manquante
```bash
# Modifier temporairement WORDLIST_BASE pour pointer vers un chemin invalide
# Vérifier que le message d'erreur s'affiche correctement
```

### 4. Test Complet
```bash
# Workflow complet:
# 1 → 1 → 1 → 1 → http://testphp.vulnweb.com → N → (attend résultats ffuf)
```

---

## Statut

✅ **Bugs Corrigés**: 4/4
✅ **Syntaxe Vérifiée**: Pas d'erreurs bash
✅ **Tests Manuels**: À effectuer par l'utilisateur

---

## Prochaines Étapes

1. Tester le menu interactivement
2. Vérifier que les wordlists existent sur le système
3. Lancer `./setup.sh` si nécessaire
4. Tester un scan complet avec ffuf
5. Rapporter tout bug supplémentaire

---

## Notes

- Le script est maintenant plus robuste avec la vérification des wordlists
- Les chemins sont corrigés pour correspondre à la structure SecLists
- Le menu est plus propre sans l'option "Advanced Options" déroutante
- Les messages d'erreur sont plus informatifs
