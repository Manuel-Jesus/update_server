#!/bin/bash

# ==========================
# CONFIGURACIÓN
# ==========================

SERVERS=(
    "192.168.1.125"
    "192.168.1.150"
    "192.168.1.175"
    "192.168.1.192"
    "192.168.1.50"
    "192.168.1.100"
)

EMAILS=("email1@email.com"
	"email2@email.com"
	"email3@email.com"
)

LOGFILE="update_servers.log"
HOST=$(hostname)
FECHA=$(date '+%Y-%m-%d %H:%M:%S')

TOTAL=${#SERVERS[@]}
OK=0
ERRORS=0


# ==========================
# INICIO LOG
# ==========================

echo "===================================" > "$LOGFILE"
echo "INICIO ACTUALIZACIÓN: $FECHA" >> "$LOGFILE"
echo "Servidor origen: $HOST" >> "$LOGFILE"
echo "===================================" >> "$LOGFILE"
echo "" >> "$LOGFILE"

# ==========================
# ACTUALIZACIÓN
# ==========================

for SERVER in "${SERVERS[@]}"
do
    echo "===================================" | tee -a "$LOGFILE"
    echo "Actualizando $SERVER..." | tee -a "$LOGFILE"
    echo "===================================" | tee -a "$LOGFILE"

    ssh -o ConnectTimeout=15 -o BatchMode=yes root@$SERVER "
        apt-get update &&
	DEBIAN_FRONTEND=noninteractive apt-get upgrade -y &&
        apt-get autoremove -y
    " 2>&1 | tee -a "$LOGFILE"

    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        #echo "[OK] $SERVER actualizado correctamente" | tee -a "$LOGFILE"
	echo "[OK] $SERVER actualizado correctamente" | tee -a "$LOGFILE"
	((OK++))
    else
        #echo "[ERROR] Falló actualización en $SERVER" | tee -a "$LOGFILE"
	echo "[ERROR] Falló actualización en $SERVER" | tee -a "$LOGFILE"
	((ERRORS++))
    fi

    echo "" | tee -a "$LOGFILE"
done

# ==========================
# FINALIZACIÓN
# ==========================

echo "===================================" | tee -a "$LOGFILE"
echo "FIN DEL PROCESO: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOGFILE"
echo "Resumen: $OK correctos / $ERRORS errores" | tee -a "$LOGFILE"
echo "===================================" | tee -a "$LOGFILE"


# ==========================
# ENVÍO CORREO
# ==========================

if [ "$ERRORS" -eq 0 ]; then
    STATUS="OK"
else
    STATUS="WARNING"
fi

mail -s "[$HOST] $STATUS ($OK/$TOTAL) - Actualización servidores" \
"${EMAILS[@]}" < "$LOGFILE"


exit 0
