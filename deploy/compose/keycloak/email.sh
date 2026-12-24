#!/usr/bin/env bash
# Lets Keycloak send mail ("Forgot password") through Resend. Run on the host; safe to run again. It never prints a secret.
#   deploy/compose/keycloak/email.sh <env file with KC_ADMIN_USER, KC_ADMIN_PASSWORD> <env file with RESEND_API_KEY>
# The sender's domain must be verified in the Resend account the key belongs to, or Resend refuses every message.
#
# It also turns OFF "Verify Existing Account By Email" in the first Google sign-in. With mail on, that step would join a person's Google
# sign-in to a password account somebody ELSE made with their address, and leave that stranger's password working. With it off the
# person has to know the password; if they do not, "Forgot password" replaces it first.
set -euo pipefail
get() { grep "^$2=" "$1" | tail -1 | cut -d= -f2- | sed -E "s/^([\"'])(.*)\1\$/\2/"; }
KC_ENV=${1:?env file with KC_ADMIN_USER and KC_ADMIN_PASSWORD}; MAIL_ENV=${2:?env file with RESEND_API_KEY}
export KC_URL=${KC_URL:-http://127.0.0.1:8180} MAIL_FROM=${MAIL_FROM:-no-reply@agenticoffice.work} SMTP_HOST=${SMTP_HOST:-smtp.resend.com} SMTP_PORT=${SMTP_PORT:-465} SMTP_SSL=${SMTP_SSL:-true}
KC_USER=$(get "$KC_ENV" KC_ADMIN_USER) KC_PASS=$(get "$KC_ENV" KC_ADMIN_PASSWORD) KEY=$(get "$MAIL_ENV" RESEND_API_KEY)
[ -n "$KC_PASS" ] && [ -n "$KEY" ] || { echo "KC_ADMIN_PASSWORD or RESEND_API_KEY is empty" >&2; exit 1; }
export KC_USER KC_PASS KEY
python3 -I - <<'PY'
import json, os, urllib.parse, urllib.request
e = os.environ; base = e['KC_URL'].rstrip('/')
def call(method, path, body=None, headers=None):
    r = urllib.request.Request(base + path, data=body, method=method, headers=headers or {})
    with urllib.request.urlopen(r, timeout=30) as a: t = a.read()
    return json.loads(t) if t else None
tok = call('POST', '/realms/master/protocol/openid-connect/token', urllib.parse.urlencode({'grant_type': 'password', 'client_id': 'admin-cli', 'username': e['KC_USER'] or 'kcadmin', 'password': e['KC_PASS']}).encode())['access_token']
H = {'Authorization': f'Bearer {tok}', 'Content-Type': 'application/json'}; R = '/admin/realms/agentic-office'
flow = R + '/authentication/flows/first%20broker%20login/executions'
def by_email(): return next(x for x in call('GET', flow, headers=H) if x.get('providerId') == 'idp-email-verification')
# The unsafe step goes off BEFORE mail goes on, so there is no moment with both.
x = by_email()
if x['requirement'] != 'DISABLED': call('PUT', flow, json.dumps({**x, 'requirement': 'DISABLED'}).encode(), H)
assert by_email()['requirement'] == 'DISABLED', 'could not turn off joining accounts by email; mail was left as it was'
print('joining accounts by email -> off')
mail = {'host': e['SMTP_HOST'], 'port': e['SMTP_PORT'], 'ssl': e['SMTP_SSL'], 'starttls': 'false', 'auth': 'true', 'user': 'resend', 'password': e['KEY'], 'from': e['MAIL_FROM'], 'fromDisplayName': call('GET', R, headers=H).get('displayName') or 'Agentic Office'}
call('PUT', R, json.dumps({'smtpServer': mail}).encode(), H)   # only this field: Keycloak leaves the rest of the realm alone
s = call('GET', R, headers=H)['smtpServer']
print(f"mail -> {s['host']}:{s['port']} from {s['from']}")
PY
