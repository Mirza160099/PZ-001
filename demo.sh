#!/usr/bin/env bash
set -euo pipefail
umask 077
lab=$(mktemp -d /tmp/pz001.XXXXXXXX)
trap 'rm -f -- "$lab/team/notes" "$lab/team/new-file"; rmdir -- "$lab/team/new-dir" "$lab/team" "$lab" 2>/dev/null || true' EXIT
mkdir "$lab/team"
touch "$lab/team/notes"
chmod 0777 "$lab/team"
chmod 0666 "$lab/team/notes"

check_mode() {
    local actual
    actual=$(stat -c %a -- "$lab/team$1")
    printf '%-20s %s\n' "team$1" "$actual"
    [[ "$actual" == "$2" ]] || { echo "Expected $2" >&2; exit 1; }
}

echo 'Before | synthetic lab'
check_mode '' 777
check_mode /notes 666
chmod 0750 "$lab/team"
chmod 0640 "$lab/team/notes"
umask 027
touch "$lab/team/new-file"
mkdir "$lab/team/new-dir"
echo 'After | existing and newly created objects'
printf 'umask                %s\n' "$(umask)"
check_mode '' 750
check_mode /notes 640
check_mode /new-file 640
check_mode /new-dir 750
echo 'PASS | all six mode checks matched'
