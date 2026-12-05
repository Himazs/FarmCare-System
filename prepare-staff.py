#!/usr/bin/env python3
"""Prepare NEW FarmCare staff accounts locally. Does not reset existing users."""
import getpass
import hashlib
import secrets
from pathlib import Path

def quote(value):
    return "'" + value.replace("'", "''") + "'"

def make_sql(accounts):
    rows = []
    for username, role, password in accounts:
        if not username or len(username) > 100 or role not in ('owner','cashier'):
            raise ValueError('Invalid account name or role')
        if not password or len(password) > 256:
            raise ValueError('Password length must be between 1 and 256 characters')
        salt = secrets.token_bytes(32)
        password_hash = hashlib.pbkdf2_hmac('sha256',password.encode('utf-8'),salt,100000,32).hex()
        values = [f'staff-{username}', username, role, password_hash, salt.hex()]
        rows.append('INSERT OR IGNORE INTO users(id,username,role,password_hash,password_salt,password_iterations) VALUES('+','.join(map(quote,values))+',100000);')
    return '\n'.join(rows) + '\nSELECT username,role,active FROM users;\n'

def main():
    print('Prepare accounts for a NEW FarmCare installation. Existing usernames will not be overwritten.')
    accounts = []
    for role, default in [('owner','Himazs'),('cashier','Mohammed')]:
        username = input(f'{role.title()} username [{default}]: ').strip() or default
        if any(username.casefold() == a[0].casefold() for a in accounts):
            raise ValueError('Owner and cashier usernames must be different')
        password = getpass.getpass(f'Password for {username}: ')
        if password != getpass.getpass('Confirm password: '):
            raise ValueError('Passwords do not match')
        accounts.append((username,role,password))
    destination = Path('staff-activation.secret.sql')
    # Refuse accidental overwrite of a previously prepared activation file.
    with destination.open('x',encoding='utf-8') as handle:
        handle.write(make_sql(accounts))
    try:
        destination.chmod(0o600)
    except OSError:
        pass
    print(f'Created {destination.resolve()}. Contains password hashes, not plaintext passwords.')
    print('Review and submit this SQL yourself to the intended D1 database. Keep the file private.')

if __name__ == '__main__':
    try:
        main()
    except (ValueError,FileExistsError) as error:
        raise SystemExit(str(error))
