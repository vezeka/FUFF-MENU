# FUFF-MENU - Démarrage Rapide

## Installation en 3 étapes

### 1. Prérequis

```bash
# Installer ffuf
sudo apt install ffuf

# Installer SecLists
sudo apt install seclists
```

### 2. Configuration

```bash
# Lancer le setup automatique
./setup.sh
```

Le script va:
- ✅ Vérifier que ffuf est installé
- ✅ Détecter l'emplacement de SecLists
- ✅ Configurer automatiquement les chemins
- ✅ Créer les répertoires nécessaires

### 3. Lancement

```bash
# Démarrage rapide
./start.sh

# Ou directement
./fuff-menu.sh
```

---

## Premier Scan en 30 Secondes

### Exemple: Découvrir les répertoires d'un site

1. Lancez le menu: `./fuff-menu.sh`

2. Sélectionnez:
   ```
   [1] Web Content Discovery
   [1] Common paths
   [1] Directory/File Fuzzing
   [1] URL unique
   ```

3. Entrez votre cible:
   ```
   https://example.com
   ```

4. Options par défaut (appuyez sur `N` ou Entrée)

5. **C'est parti!** Les résultats s'affichent en temps réel

---

## Structure du Menu

```
FUFF-MENU
├── 1. Web Content Discovery ← Répertoires, fichiers
├── 2. DNS & Subdomain       ← Sous-domaines
├── 3. API Endpoints         ← APIs REST/GraphQL
├── 4. CMS-Specific          ← WordPress, Drupal, etc.
├── 5. Infrastructure        ← Ports, IPs
└── 6. Custom Wordlist       ← Vos wordlists
```

---

## Cas d'Usage Courants

### 🔍 Découverte Web Basique

**Menu**: `1 → 1 → 1 → 1`
**URL**: `https://target.com`
**Durée**: ~1 minute
**Wordlist**: common.txt (4000 entrées)

### 🌐 Énumération Sous-domaines

**Menu**: `2 → 1 → (auto) → 1`
**URL**: `target.com`
**Durée**: ~5 minutes
**Wordlist**: Top 5000 subdomains

### 🔌 Fuzzing API

**Menu**: `3 → 1 → 1 → 1`
**URL**: `https://api.target.com/v1`
**Durée**: ~2 minutes
**Wordlist**: Common API endpoints

### 📝 Audit WordPress

**Menu**: `4 → 1 → 1 → 1`
**URL**: `https://wordpress-site.com`
**Durée**: ~3 minutes
**Wordlist**: WordPress complete

---

## Résultats

Les résultats sont automatiquement sauvegardés dans:

```
~/Recon/Target/
├── target.com_directory_results.txt
├── target.com_subdomain_results.txt
└── api.target.com_directory_results.txt
```

### Visualiser les résultats

```bash
# Voir tous les résultats
cat ~/Recon/Target/*_results.txt

# Compter les découvertes
wc -l ~/Recon/Target/*_results.txt

# Chercher les 200 OK
grep "200" ~/Recon/Target/target.com_results.txt
```

---

## Scripts Utilitaires

### `setup.sh` - Configuration initiale
```bash
./setup.sh
```
Vérifie les dépendances et configure les chemins

### `list-wordlists.sh` - Explorer les wordlists
```bash
./list-wordlists.sh
```
Liste toutes les wordlists disponibles par catégorie

### `start.sh` - Démarrage rapide
```bash
./start.sh
```
Lance le menu avec vérification automatique

---

## Aide et Dépannage

### Erreur: "ffuf n'est pas installé"

```bash
sudo apt update
sudo apt install ffuf
```

### Erreur: "SecLists non trouvé"

```bash
# Option 1: Package
sudo apt install seclists

# Option 2: Manuel
git clone https://github.com/danielmiessler/SecLists.git
sudo mv SecLists /usr/share/wordlists/seclists
```

### Aucun résultat trouvé

1. Vérifiez que la cible est accessible:
   ```bash
   curl -I https://target.com
   ```

2. Essayez une wordlist plus petite (`common.txt`)

3. Vérifiez les match codes (essayez: `200,301,302,403`)

### Le scan est trop lent

Options avancées:
- Augmentez les threads: `100`
- Réduisez le timeout: `5s`
- Utilisez une wordlist plus petite

### Trop de faux positifs

Options avancées → Filtres:
```
-fc 404 -fs 0
```

---

## Commandes Rapides

```bash
# Setup complet
./setup.sh && ./start.sh

# Lister les wordlists disponibles
./list-wordlists.sh --all

# Scan rapide avec common.txt
# (Via le menu: 1→1→1→1→URL)

# Scan complet avec big.txt
# (Via le menu: 1→2→1→1→URL→Modifier options)
```

---

## Documentation Complète

- 📖 **README.md**: Documentation détaillée
- 💡 **examples.md**: Exemples et workflows avancés
- 🚀 **QUICKSTART.md**: Ce fichier

---

## Support

Si vous rencontrez des problèmes:

1. Vérifiez les prérequis: `./setup.sh`
2. Consultez **examples.md** pour des cas d'usage détaillés
3. Vérifiez que les wordlists existent: `./list-wordlists.sh`

---

## Prêt à Commencer?

```bash
./start.sh
```

**Bon fuzzing! 🔥**
