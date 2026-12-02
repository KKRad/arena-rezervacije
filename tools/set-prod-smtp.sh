#!/bin/zsh
# Upis SMTP podataka za produkciju (čita se u tools/package-prod.php). Ništa se ne ispisuje u terminalu
# osim onog što sami ukucate (lozinka se ne prikazuje); datoteka nije u gitu.
f="$(dirname "$0")/../storage/prod-smtp.json"
echo "Podaci za slanje emaila (registracija, oporavak lozinke, obračuni klubovima)."
read -r "HOST?SMTP host (npr. smtp.hostinger.com): "
read -r "PORT?SMTP port (465 ili 587) [465]: "
PORT="${PORT:-465}"
read -r "USER?Korisničko ime (puna email adresa, npr. info@arenabrcko.com): "
read -rs "PASS?Lozinka: "
echo
read -r "FROM?Adresa pošiljaoca (obično ista kao korisničko ime) [$USER]: "
FROM="${FROM:-$USER}"
[[ -z "$HOST" || -z "$USER" || -z "$PASS" ]] && { echo "Nedostaju podaci — ništa nije upisano."; exit 1; }
cat > "$f" <<JSON
{"adapter":"smtp","host":"$HOST","port":$PORT,"user":"$USER","pass":"$PASS","from":"$FROM"}
JSON
chmod 600 "$f"
unset PASS
echo "OK — podaci upisani u storage/prod-smtp.json. Javite u chatu: SMTP je gotov."
