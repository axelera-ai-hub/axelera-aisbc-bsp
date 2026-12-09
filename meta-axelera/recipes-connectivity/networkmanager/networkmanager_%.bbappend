# readline is GPLv3, use BSD-licensed libedit for nmcli instead.
PACKAGECONFIG:remove = "readline"
PACKAGECONFIG:append = " libedit"
