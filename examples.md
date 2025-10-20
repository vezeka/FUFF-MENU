# FUFF-MENU - Exemples d'Utilisation

## Scénarios Courants

### 1. Découverte Rapide de Répertoires

**Objectif**: Trouver rapidement les répertoires communs sur un site web

**Configuration**:
- Catégorie: Web Content Discovery
- Wordlist: `common.txt` (4000+ entrées)
- Mode: Directory/File Fuzzing
- Options:
  - Match codes: `200,301,403`
  - Threads: `100`
  - Timeout: `5s`

**Commande ffuf équivalente**:
```bash
ffuf -w /usr/share/wordlists/seclists/Discovery/Web-Content/common.txt \
     -u https://target.com/FUZZ \
     -mc 200,301,403 \
     -t 100 \
     -timeout 5 \
     -c
```

**Temps estimé**: 30-60 secondes

---

### 2. Énumération Complète de Sous-domaines

**Objectif**: Découvrir tous les sous-domaines d'une organisation

**Configuration**:
- Catégorie: DNS & Subdomain Enumeration
- Wordlist: `subdomains-top1million-110000.txt`
- Mode: Subdomain Fuzzing (automatique)
- Options:
  - Match codes: `200,204,301,302,307,403`
  - Threads: `50`
  - Timeout: `10s`
  - Rate limit: `50` req/s (pour éviter le rate limiting DNS)

**Commande ffuf équivalente**:
```bash
ffuf -w /usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt \
     -u https://FUZZ.target.com \
     -mc 200,204,301,302,307,403 \
     -t 50 \
     -timeout 10 \
     -rate 50 \
     -c
```

**Temps estimé**: 30-60 minutes

**Astuce**: Combinez avec un résolveur DNS rapide pour de meilleurs résultats

---

### 3. Fuzzing d'API REST

**Objectif**: Découvrir les endpoints d'une API

**Configuration**:
- Catégorie: API Endpoints Fuzzing
- Wordlist: `api-endpoints.txt`
- Mode: Directory/File Fuzzing
- URL: `https://api.target.com/v1/FUZZ`
- Options:
  - Match codes: `200,201,204,400,401,403,404,405`
  - Threads: `40`
  - Filtres: `-fc 404` (ignorer les 404)

**Exemples de découvertes attendues**:
```
/users
/auth
/login
/register
/profile
/settings
/admin
```

---

### 4. Recherche de Fichiers de Backup

**Objectif**: Trouver des fichiers de backup exposés

**Configuration**:
- Catégorie: Web Content Discovery
- Wordlist: `Common-DB-Backups.txt`
- Mode: Directory/File Fuzzing
- Options:
  - Match codes: `200`
  - Threads: `30`
  - Filtres: `-fc 404 -fs 0`

**Extensions recherchées**:
- `.sql`, `.sql.gz`, `.sql.bz2`
- `.bak`, `.backup`, `.old`
- `.zip`, `.tar.gz`, `.rar`

**Commande supplémentaire** (manuel):
```bash
ffuf -w wordlist.txt -u https://target.com/FUZZ \
     -e .sql,.bak,.backup,.old,.zip,.tar.gz \
     -mc 200 -fc 404 -fs 0
```

---

### 5. Audit WordPress Complet

**Objectif**: Auditer un site WordPress (plugins, thèmes, fichiers sensibles)

#### Étape 1: Plugins WordPress
- Catégorie: CMS-Specific
- Wordlist: `wp-plugins.fuzz.txt`
- URL: `https://wordpress.com/wp-content/plugins/FUZZ`

#### Étape 2: Thèmes WordPress
- Catégorie: CMS-Specific
- Wordlist: `wp-themes.fuzz.txt`
- URL: `https://wordpress.com/wp-content/themes/FUZZ`

#### Étape 3: Core WordPress
- Catégorie: CMS-Specific
- Wordlist: `wordpress.txt`
- URL: `https://wordpress.com/FUZZ`

**Match codes**: `200,301,403` (403 indique que le fichier existe mais est protégé)

---

### 6. Fuzzing avec Récursion

**Objectif**: Explorer en profondeur l'arborescence web

**Configuration**:
- Catégorie: Web Content Discovery
- Wordlist: `raft-medium-directories.txt`
- Mode: Directory/File Fuzzing
- Options:
  - Recursion: `Activée`
  - Profondeur: `3`
  - Match codes: `200,301,302,403`
  - Threads: `40`
  - Filtres: `-fc 404`

**Avertissement**: Peut générer énormément de requêtes. À utiliser avec prudence.

---

### 7. Fuzzing Stealth (Discret)

**Objectif**: Fuzzer sans déclencher les WAF/IDS

**Configuration**:
- N'importe quelle wordlist (recommandé: petite liste)
- Options:
  - Threads: `10-15`
  - Rate limit: `10-20` req/s
  - Timeout: `30s`
  - User-Agent: Custom (à configurer manuellement dans ffuf)

**Commande manuelle avec User-Agent**:
```bash
ffuf -w wordlist.txt \
     -u https://target.com/FUZZ \
     -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)" \
     -rate 15 \
     -t 10 \
     -timeout 30
```

---

### 8. Fuzzing de Paramètres GET

**Objectif**: Trouver des paramètres cachés dans une URL

**Configuration**:
- Catégorie: Web Content Discovery
- Wordlist: `burp-parameter-names.txt`
- Mode: Parameter Fuzzing
- URL: `https://target.com/search.php?FUZZ=test`
- Options:
  - Match codes: `200`
  - Filtres: `-fw 1234` (filtrer par nombre de mots pour éliminer les réponses identiques)

**Exemples de paramètres découverts**:
```
?id=
?user=
?debug=
?admin=
?page=
```

---

### 9. Fuzzing Multi-cibles

**Objectif**: Fuzzer plusieurs domaines en une seule session

#### Créer le fichier de cibles:

```bash
cat > targets.txt << EOF
https://target1.com
https://target2.com
https://target3.com
https://api.target1.com
EOF
```

#### Dans le menu:
- Sélectionner votre catégorie et wordlist
- Choisir "Fichier de URLs/domaines"
- Entrer le chemin: `./targets.txt`

**Les résultats seront sauvegardés séparément** pour chaque domaine dans `~/Recon/Target/`

---

### 10. Recherche de Fichiers de Versioning

**Objectif**: Trouver des fichiers `.git`, `.svn`, etc.

**Configuration**:
- Catégorie: Web Content Discovery
- Wordlist: `versioning_metafiles.txt`
- Mode: Directory/File Fuzzing
- Options:
  - Match codes: `200,301,403`
  - Threads: `30`

**Fichiers recherchés**:
```
/.git/
/.git/config
/.git/HEAD
/.svn/
/.svn/entries
/.hg/
```

**Post-exploitation** (si `.git/` est trouvé):
```bash
# Utiliser git-dumper ou GitHack
git-dumper https://target.com/.git/ output/
```

---

## Workflows Avancés

### Workflow 1: Reconnaissance Complète

1. **Sous-domaines** → `subdomains-top1million-20000.txt`
2. **Web Discovery** → `common.txt` sur chaque sous-domaine
3. **API** → `api-endpoints.txt` sur les API découvertes
4. **CMS Detection** → Wordlists CMS spécifiques si détecté

### Workflow 2: Bug Bounty

1. **Quick Scan** → `quickhits.txt` (résultats rapides)
2. **Medium Scan** → `directory-list-2.3-medium.txt`
3. **Backups** → `Common-DB-Backups.txt`
4. **Versioning** → `versioning_metafiles.txt`
5. **API** → `api-endpoints.txt`

### Workflow 3: Pentest Web Complet

1. **Reconnaissance** → Sous-domaines + Web discovery
2. **CMS Analysis** → Wordlists CMS spécifiques
3. **API Testing** → API endpoints + GraphQL
4. **Infrastructure** → Ports et services
5. **Deep Scan** → Récursion avec `directory-list-2.3-medium.txt`

---

## Astuces de Filtrage

### Filtrer par taille (éliminer les pages d'erreur)

```
Filtres: -fs 1234
```

### Filtrer par nombre de mots

```
Filtres: -fw 42
```

### Filtrer par nombre de lignes

```
Filtres: -fl 10
```

### Combiner plusieurs filtres

```
Filtres: -fc 404,500 -fs 0 -fw 1
```

### Matcher uniquement certains codes

```
Match codes: 200,204
Filtres: -fs 0
```

---

## Commandes Post-Fuzzing

### Analyser les résultats

```bash
# Compter les résultats trouvés
wc -l ~/Recon/Target/*_results.txt

# Trier par type
grep "200" ~/Recon/Target/target_results.txt
grep "403" ~/Recon/Target/target_results.txt

# Extraire seulement les URLs
cat ~/Recon/Target/target_results.txt | awk '{print $2}'
```

### Combiner plusieurs résultats

```bash
cat ~/Recon/Target/*_directory_results.txt | sort -u > all_directories.txt
```

### Vérifier manuellement les 403

```bash
# Les 403 peuvent parfois être bypassés
grep "403" ~/Recon/Target/target_results.txt | awk '{print $2}' > forbidden.txt

# Tester avec différentes méthodes HTTP
while read url; do
    curl -X POST "$url"
    curl -H "X-Original-URL: /" "$url"
done < forbidden.txt
```

---

## Dépannage

### Trop de faux positifs

**Solution**: Ajouter des filtres basés sur la taille/mots
```
-fs <taille> -fw <mots>
```

### Pas de résultats

1. Vérifier que la cible est accessible
2. Essayer d'autres match codes: `200,201,204,301,302,307,401,403,405`
3. Désactiver les filtres temporairement

### Rate limiting / Blocage

1. Réduire les threads: `10-20`
2. Ajouter rate limit: `10-30` req/s
3. Augmenter le timeout: `30s`
4. Utiliser un proxy/VPN

---

## Ressources Complémentaires

- [ffuf Documentation](https://github.com/ffuf/ffuf)
- [SecLists Repository](https://github.com/danielmiessler/SecLists)
- [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [HackerOne Hacktivity](https://hackerone.com/hacktivity)
