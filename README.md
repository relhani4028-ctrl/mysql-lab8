<div align="center">

# 💾 Sauvegarder avant de regretter

**Lab 8** · sauvegarde, restauration et optimisation

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white) ![mysqldump](https://img.shields.io/badge/mysqldump-7%20sauvegardes-yellowgreen) ![cron](https://img.shields.io/badge/cron-tous%20les%20jours%202h-lightgrey)

</div>

---

## 👋 L'idée

Une base sans sauvegarde, c'est une base qu'on va perdre un jour. La première moitié du lab
sauvegarde et restaure la boutique `shop_db` de toutes les façons possibles, puis automatise
le tout. La seconde moitié s'attaque aux requêtes lentes avec `EXPLAIN` et des index.

## 🗂️ Ce qu'il y a dans le dépôt

```
.
├── setup_test_db.sql           base shop_db : customers et orders, 3 lignes chacune
├── sauvegarde_restauration.sh  toutes les commandes de sauvegarde et de restauration
├── sauvegardes/                les 7 dumps produits
├── backup_mysql.sh             sauvegarde automatique compressée, gardée 7 jours
├── crontab.txt                 la ligne cron pour 2h du matin
├── volume_commandes.sql        200 clients et 5 000 commandes pour l'optimisation
└── optimisation.sql            EXPLAIN avant/après chaque index, slow query log
```

## ▶️ Lancer le lab

```bash
mysql -u root -p < setup_test_db.sql
bash sauvegarde_restauration.sh
mysql -u root -p shop_db < volume_commandes.sql
mysql -u root -p shop_db < optimisation.sql
```

> La sauvegarde `--databases shop_db analytics_db` suppose que `analytics_db` existe déjà.

### Automatiser

`backup_mysql.sh` ne contient aucun mot de passe : il lit `~/.my.cnf` (protégé par `chmod 600`).

```ini
[client]
user=backup_user
password=...
```

Puis `crontab -e` et la ligne de `crontab.txt` :

```cron
0 2 * * * /chemin/vers/backup_mysql.sh >> /var/log/mysql_backup.log 2>&1
```

## 📦 Les sauvegardes

| Fichier | Ce qu'il contient |
|---|---|
| `backup_shop_db.sql` | toute la base |
| `backup_shop_db_optimized.sql` | `--single-transaction --routines --triggers --add-drop-table` |
| `backup_customers_only.sql` | la table `customers` seule |
| `backup_multiple_dbs.sql` | `shop_db` et `analytics_db` |
| `backup_shop_db.sql.gz` | la même chose, compressée |
| `backup_no_logs.sql` | sans la table `temp_logs` |
| `backup_shop_db_AAAAMMJJ_HHMM.sql` | version datée |

## ⚡ Ce que disent les EXPLAIN (5 000 commandes)

| Requête | Avant | Après |
|---|---|---|
| `where customer_id = 1` | `ref` · 27 lignes | `ref` · 27 lignes |
| `where customer_id = 1 and status = 'shipped'` | | `ref` sur `idx_orders_customer_status` · **9 lignes** |
| total livré par client | 5 003 lignes, `Using temporary` | index couvrant · **1 663 lignes**, `Using index` |
| `where total > 100 order by order_date desc` | `ALL` + `filesort` | toujours `ALL` + `filesort` |

Deux surprises :

- la requête par client est déjà rapide **avant** mon index, parce que la clé étrangère sur
  `customer_id` en crée un automatiquement ;
- l'index `(total, order_date)` ne sert à rien pour le tri : `total` est filtré par une plage,
  donc MySQL ne peut pas lire `order_date` dans l'ordre.

## 💡 Ce que j'en retiens

> Un dump sans `--databases` ne contient pas de `CREATE DATABASE` : il faut recréer la base vide avant
> `mysql shop_db < backup_shop_db.sql`. Et un index n'aide que si la requête peut vraiment s'en servir.

---

<sub>Testé sur MySQL 8.0</sub>
