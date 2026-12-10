# readline is GPLv3, use BSD-licensed libedit for nmcli instead.
PACKAGECONFIG:remove = "readline"
PACKAGECONFIG:append = " libedit"

# ifupdown creates a bash dependency. bash is GPLv3.
# Plugin is unused, so remove it.
PACKAGECONFIG:remove = "ifupdown"
