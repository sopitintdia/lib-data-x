#!/bin/sh
(
  export CDSISA_DIR_BASE=/tmp/cdsisa
  export CDSISA_DIR_PACKAGE=${CDSISA_DIR_BASE}/package
  export CDSISA_DIR_CUPS=${CDSISA_DIR_PACKAGE}/cups
  export CDSISA_PC_NAME=$( hostname )
  printenv | sort > /etc/environment
  mkdir -p ${CDSISA_DIR_PACKAGE}
  exec &> ${CDSISA_DIR_BASE}/rc.log
  echo "[$(date +%FT%T)] * Retrieving package from ${HOST}"
  if wget --quiet --output-document=${CDSISA_DIR_BASE}/cdsisa.zip ${CDSISA_PKG_HOST}/cdsisa.zip
  then
    unzip -qq -d ${CDSISA_DIR_BASE} ${CDSISA_DIR_BASE}/cdsisa.zip
    rm ${CDSISA_DIR_BASE}/cdsisa.zip
    chmod 755 ${CDSISA_DIR_CUPS}
    echo "[$(date +%FT%T)] * Running boot scripts"
    find ${CDSISA_DIR_PACKAGE}/ -type f -name 'index.html' -exec rm {} \;
    find ${CDSISA_DIR_PACKAGE}/rc.d/ -type f -name '*.sh' \
    | sort \
    | while read SCRIPT
    do
      echo -e "\n[$(date +%FT%T)] STR *${SCRIPT##*/}*"
      /bin/sh ${SCRIPT} &> ${CDSISA_DIR_BASE}/${SCRIPT##*/}.log
      echo -e "[$(date +%FT%T)] END *${SCRIPT##*/}*"
    done
  fi
  echo -e "\n[$(date +%FT%T)] * Done"
) &

exit 0
