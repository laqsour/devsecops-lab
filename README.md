# DevSecOps Lab - Sécurité Automatisée CI/CD

## Description
Ce projet démontre l'intégration de la sécurité dans un pipeline CI/CD avec GitHub Actions.

## Technologies utilisées
- **GitHub Actions**: CI/CD
- **CodeQL**: Analyse SAST
- **Bandit**: Sécurité Python
- **Safety**: Scan des dépendances
- **Trivy**: Scan des images Docker
- **Flask**: API Python
- **Docker**: Conteneurisation

## Vulnérabilités introduites
1. **SQL Injection** dans `/login`
2. **Command Injection** dans `/ping`
3. **Code Injection** dans `/compute` (eval)
4. **Path Traversal** dans `/readfile`
5. **Hardcoded Secret** dans le code
6. **MD5 Hashing** (faible)
7. **Information Disclosure** dans `/debug`

## Pipeline de sécurité
Le pipeline exécute automatiquement:
1. Analyse du code avec CodeQL
2. Scan de sécurité Python avec Bandit
3. Vérification des dépendances avec Safety
4. Construction de l'image Docker
5. Scan de l'image avec Trivy

## Utilisation
```bash
# Cloner le repository
git clone https://github.com/laqsour/devsecops-lab.git
cd devsecops-lab

# Construire l'image Docker
docker build -t devsecops-api .

# Lancer le conteneur
docker run -p 5000:5000 devsecops-api
```

## Objectif pédagogique
Démontrer comment DevSecOps détecte automatiquement les vulnérabilités avant la production.

## Résultats attendus
- ✅ CodeQL détecte: SQL injection, command injection, eval(), path traversal
- ⚠️ Bandit détecte: subprocess.shell=True, eval(), MD5, hardcoded passwords
- ⚠️ Safety détecte: versions vulnérables de Flask
- ⚠️ Trivy détecte: CVE dans l'image Python base

## Corrections à apporter
1. Utiliser des requêtes SQL paramétrées
2. Valider et sanitiser les entrées utilisateur
3. Remplacer eval() par des alternatives sûres
4. Utiliser bcrypt au lieu de MD5
5. Stocker les secrets dans des variables d'environnement
6. Utiliser une image Docker Alpine
7. Mettre à jour les dépendances
