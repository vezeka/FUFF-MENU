# FUFF-MENU - Advanced Fuzzing Menu System

Menu interactif avancé pour **ffuf** avec organisation intelligente des wordlists par catégories.

## Fonctionnalités

### 🎯 Catégories de Fuzzing

1. **Web Content Discovery**
   - Répertoires et fichiers cachés
   - Extensions web
   - Serveurs spécifiques (Apache, Nginx, IIS)
   - Backups de bases de données
   - Fichiers de versioning (.git, .svn)

2. **DNS & Subdomain Enumeration**
   - Top subdomains (5k, 20k, 110k)
   - Listes spécialisées (Bitquark, Jhaddix, N0kovo)
   - Wordlists combinées

3. **API Endpoints Fuzzing**
   - Endpoints REST
   - GraphQL
   - Actions et objets API
   - Hashicorp Vault

4. **CMS-Specific Fuzzing**
   - WordPress (core, plugins, themes)
   - Drupal, Joomla, Magento
   - SharePoint, Django
   - Shopware

5. **Infrastructure Scanning**
   - Ports communs
   - IPs de routeurs
   - Top 1000 ports nmap

6. **Custom Wordlist**
   - Utilisez vos propres wordlists

### 🚀 Modes de Fuzzing

- **Directory/File Fuzzing**: `https://target.com/FUZZ`
- **Subdomain Fuzzing**: `https://FUZZ.target.com`
- **Extension Fuzzing**: `https://target.com/page.FUZZ`
- **Parameter Fuzzing**: `https://target.com/page?FUZZ=value`
- **Value Fuzzing**: `https://target.com/page?param=FUZZ`
- **Custom Position**: Définissez manuellement votre pattern

### ⚙️ Options Avancées

- **Match Codes**: Codes HTTP à capturer (200, 301, 403, etc.)
- **Threads**: Nombre de threads parallèles
- **Timeout**: Timeout par requête
- **Rate Limiting**: Limite de requêtes/seconde
- **Recursion**: Fuzzing récursif avec profondeur configurable
- **Follow Redirects**: Suivre les redirections HTTP
- **Filtres**:
  - Filter by size (`-fs`)
  - Filter by word count (`-fw`)
  - Filter by line count (`-fl`)
  - Filter by status code (`-fc`)

### 📊 Gestion des Résultats

- Sauvegarde automatique dans `~/Recon/Target/`
- Format: `{domain}_{mode}_results.txt`
- Affichage en temps réel des résultats
- Organisation par domaine cible

## Installation

### Prérequis

```bash
# Installer ffuf
sudo apt update
sudo apt install ffuf

# Ou depuis les sources
go install github.com/ffuf/ffuf@latest

# Installer SecLists (wordlists)
sudo apt install seclists
# Ou
git clone https://github.com/danielmiessler/SecLists.git /usr/share/wordlists/seclists
```

### Installation du script

```bash
# Cloner le repo
git clone <repo-url> FUFF-MENU
cd FUFF-MENU

# Rendre le script exécutable
chmod +x fuff-menu.sh

# Lancer le menu
./fuff-menu.sh
```

## Utilisation

### Lancement Simple

```bash
./fuff-menu.sh
```

### Exemples d'Utilisation

#### 1. Découverte de répertoires web

```
1. Sélectionner "Web Content Discovery"
2. Choisir une wordlist (ex: common.txt)
3. Sélectionner "Directory/File Fuzzing"
4. Entrer l'URL: https://target.com
5. Configurer les options avancées (optionnel)
```

#### 2. Énumération de sous-domaines

```
1. Sélectionner "DNS & Subdomain Enumeration"
2. Choisir "Top 5000 Subdomains"
3. Mode automatique: Subdomain Fuzzing
4. Entrer le domaine: target.com
```

#### 3. Fuzzing d'API

```
1. Sélectionner "API Endpoints Fuzzing"
2. Choisir "Common API Endpoints"
3. Sélectionner le mode approprié
4. Entrer l'URL de l'API
```

#### 4. CMS WordPress

```
1. Sélectionner "CMS-Specific Fuzzing"
2. Choisir "WordPress Plugins"
3. Mode: Directory/File Fuzzing
4. URL: https://wordpress-site.com
```

### Fuzzing de Fichiers Multiples

Créez un fichier avec une liste d'URLs:

```bash
# targets.txt
https://target1.com
https://target2.com
https://target3.com
```

Puis dans le menu:
1. Sélectionner votre catégorie
2. Choisir "Fichier de URLs/domaines"
3. Entrer le chemin: `/path/to/targets.txt`

## Configuration

### Modifier le Chemin des Wordlists

Éditez la variable dans le script:

```bash
WORDLIST_BASE="/usr/share/wordlists/seclists"
```

### Personnaliser les Wordlists

Ajoutez vos propres wordlists dans les menus en modifiant les tableaux associatifs:

```bash
WEB_WORDLISTS=(
    ["14"]="ma-wordlist.txt|Ma Description"
)
```

## Comparaison avec l'Ancien Script

| Fonctionnalité | Ancien (Fuzzing) | Nouveau (fuff-menu.sh) |
|----------------|------------------|------------------------|
| Menu interactif | ❌ Simple liste | ✅ Menu hiérarchique par catégories |
| Wordlists | 11 hardcodées | 50+ organisées |
| Modes de fuzzing | 1 (directories) | 6 modes différents |
| Options avancées | ❌ Basiques | ✅ Complètes (recursion, filters, etc.) |
| Interface | Texte brut | Colorée et formatée |
| Résultats | CSV basique | Formatés et organisés |
| Support multi-cibles | ✅ | ✅ Amélioré |

## Astuces

### 1. Fuzzing Rapide (Quick Scan)

Utilisez `quickhits.txt` avec des threads élevés:
- Threads: 100
- Match codes: 200,403
- Timeout: 5s

### 2. Fuzzing Profond (Deep Scan)

Utilisez `directory-list-2.3-medium.txt`:
- Threads: 40
- Recursion: Activée
- Profondeur: 3

### 3. Fuzzing Stealth

Pour éviter la détection:
- Rate limit: 10-20 req/s
- Threads: 10-20
- Timeout: 30s

### 4. Trouver des Backups

Utilisez:
- `Common-DB-Backups.txt`
- Filtres: `-fc 404 -fs 0`
- Match codes: 200,403

## Dépannage

### Erreur: "ffuf n'est pas installé"

```bash
sudo apt install ffuf
# ou
go install github.com/ffuf/ffuf@latest
```

### Erreur: "Wordlist introuvable"

Vérifiez le chemin des wordlists:

```bash
ls -la /usr/share/wordlists/seclists/Discovery/Web-Content/
```

Si SecLists n'est pas installé:

```bash
sudo git clone https://github.com/danielmiessler/SecLists.git /usr/share/wordlists/seclists
```

### Aucun résultat trouvé

1. Vérifiez que la cible est accessible
2. Ajustez les match codes (essayez: 200,204,301,302,307,401,403,405)
3. Réduisez les filtres
4. Vérifiez les logs de ffuf

## Contribution

N'hésitez pas à:
- Ajouter de nouvelles wordlists
- Proposer de nouveaux modes de fuzzing
- Améliorer l'interface
- Signaler des bugs

## Licence

Ce projet est sous licence MIT.

## Avertissement

⚠️ **IMPORTANT**: Cet outil est destiné à des fins de tests de sécurité autorisés uniquement. L'utilisation sur des cibles sans autorisation explicite est illégale. L'auteur n'est pas responsable d'une mauvaise utilisation de cet outil.

## Ressources

- [ffuf Documentation](https://github.com/ffuf/ffuf)
- [SecLists](https://github.com/danielmiessler/SecLists)
- [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)

## Auteur

Développé pour faciliter le fuzzing web et l'énumération de sécurité.
