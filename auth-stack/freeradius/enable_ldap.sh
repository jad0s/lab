#!/bin/bash
# FreeRADIUS's image doesn't automatically enable mods-available/ldap.
# This script runs inside the container to create the symlink.
# You can call it via: docker compose exec freeradius bash /etc/freeradius/3.0/enable_ldap.sh
# OR just add it as an entrypoint override — see comments in docker-compose.yml

set -e
ln -sf /etc/freeradius/3.0/mods-available/ldap /etc/freeradius/3.0/mods-enabled/ldap
echo "LDAP module enabled."
