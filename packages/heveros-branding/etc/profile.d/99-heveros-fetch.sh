# heverOS: fox system info on interactive login shells.
# HEVEROS_FETCH_SHOWN is intentionally not exported: it only prevents the
# same login shell from printing the info twice when it also reads bashrc.
if [ -t 1 ] && [ -x /usr/bin/heveros-fetch ] && [ "${HEVEROS_NO_FETCH:-0}" != "1" ] && [ -z "${HEVEROS_FETCH_SHOWN:-}" ]; then
    HEVEROS_FETCH_SHOWN=1
    /usr/bin/heveros-fetch
fi
