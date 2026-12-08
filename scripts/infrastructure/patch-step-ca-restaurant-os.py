#!/usr/bin/env python3
import subprocess

REMOTE_SCRIPT = r"""
from pathlib import Path

cases = '''
  restaurant-os-pg-migrator)
    [[ "$CSR_CN" == restaurant_migrator && "$CSR_SAN" == "URI:uri:spiffe://restaurant-os/postgresql/client/restaurant_migrator" ]] || die "restaurant migrator PG CSR must use the exact client identity"
    TOKEN_SUBJECT=restaurant_migrator
    TOKEN_SAN=uri:spiffe://restaurant-os/postgresql/client/restaurant_migrator
    PURPOSE=sslclient
    ;;
  restaurant-os-pg-admin-platform)
    [[ "$CSR_CN" == restaurant_admin_platform && "$CSR_SAN" == "URI:uri:spiffe://restaurant-os/postgresql/client/restaurant_admin_platform" ]] || die "restaurant admin platform PG CSR must use the exact client identity"
    TOKEN_SUBJECT=restaurant_admin_platform
    TOKEN_SAN=uri:spiffe://restaurant-os/postgresql/client/restaurant_admin_platform
    PURPOSE=sslclient
    ;;
  restaurant-os-pg-admin-bff)
    [[ "$CSR_CN" == restaurant_admin_bff && "$CSR_SAN" == "URI:uri:spiffe://restaurant-os/postgresql/client/restaurant_admin_bff" ]] || die "restaurant admin bff PG CSR must use the exact client identity"
    TOKEN_SUBJECT=restaurant_admin_bff
    TOKEN_SAN=uri:spiffe://restaurant-os/postgresql/client/restaurant_admin_bff
    PURPOSE=sslclient
    ;;
  restaurant-os-pg-public-backend)
    [[ "$CSR_CN" == restaurant_public_backend && "$CSR_SAN" == "URI:uri:spiffe://restaurant-os/postgresql/client/restaurant_public_backend" ]] || die "restaurant public backend PG CSR must use the exact client identity"
    TOKEN_SUBJECT=restaurant_public_backend
    TOKEN_SAN=uri:spiffe://restaurant-os/postgresql/client/restaurant_public_backend
    PURPOSE=sslclient
    ;;
  restaurant-os-pg-public-bff)
    [[ "$CSR_CN" == restaurant_public_bff && "$CSR_SAN" == "URI:uri:spiffe://restaurant-os/postgresql/client/restaurant_public_bff" ]] || die "restaurant public bff PG CSR must use the exact client identity"
    TOKEN_SUBJECT=restaurant_public_bff
    TOKEN_SAN=uri:spiffe://restaurant-os/postgresql/client/restaurant_public_bff
    PURPOSE=sslclient
    ;;
'''

marker = '  *) die "unsupported certificate identity: $IDENTITY" ;;'

for name in ('/root/step-ca/sign-csr.sh', '/root/sign-csr.sh'):
    path = Path(name)
    if not path.exists():
        continue
    text = path.read_text()
    if 'restaurant-os-pg-migrator)' not in text:
        backup = path.with_name(path.name + '.pre-restaurant-os-pg.backup')
        backup.write_text(text)
        path.write_text(text.replace(marker, cases + marker))
"""

subprocess.run(
    ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", "root@secretos",
     "python3 -"],
    input=REMOTE_SCRIPT,
    text=True,
    check=True,
)
subprocess.run(
    ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", "root@secretos",
     "bash -n /root/step-ca/sign-csr.sh /root/sign-csr.sh"],
    check=True,
)
