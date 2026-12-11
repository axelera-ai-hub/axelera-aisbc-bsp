# wg-quick and the bash completion need bash (GPLv3).
# Use wg, or NetworkManager's native WireGuard support,
# instead of wg-quick.
PACKAGECONFIG:remove = "bash-completion wg-quick"
