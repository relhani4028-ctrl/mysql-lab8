#!/bin/bash

BASE="shop_db"
DOSSIER="/var/backups/mysql"
HORODATAGE=$(date +%Y%m%d_%H%M%S)
FICHIER="${DOSSIER}/${BASE}_${HORODATAGE}.sql.gz"

mkdir -p ${DOSSIER}

mysqldump --single-transaction ${BASE} | gzip > ${FICHIER}

if [ $? -eq 0 ]; then
    echo "Sauvegarde réussie : ${FICHIER}"
    find ${DOSSIER} -name "${BASE}_*.sql.gz" -mtime +7 -delete
else
    echo "Échec de la sauvegarde" >&2
    exit 1
fi
