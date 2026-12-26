# Load repo-root .env without overriding existing environment variables.
# Usage: source "$(dirname "$0")/env.sh"
_env_file="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.env"
if [ -f "$_env_file" ]; then
  while IFS='=' read -r _k _v || [ -n "$_k" ]; do
    _k="${_k#"${_k%%[![:space:]]*}"}"
    _k="${_k%"${_k##*[![:space:]]}"}"
    case "$_k" in ""|\#*) continue ;; esac
    [[ "$_k" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    _v="${_v%$'\r'}"
    _v="${_v#"${_v%%[![:space:]]*}"}"
    _v="${_v%"${_v##*[![:space:]]}"}"
    if [ "${#_v}" -ge 2 ] && { { [ "${_v:0:1}" = '"' ] && [ "${_v: -1}" = '"' ]; } || { [ "${_v:0:1}" = "'" ] && [ "${_v: -1}" = "'" ]; }; }; then
      _v="${_v:1:${#_v}-2}"
    fi
    if [ -z "${!_k+x}" ]; then
      export "$_k=$_v"
    fi
  done < "$_env_file"
fi
unset _env_file _k _v
