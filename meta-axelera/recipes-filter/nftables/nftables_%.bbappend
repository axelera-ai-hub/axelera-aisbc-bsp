# readline is GPLv3, use BSD-licensed libedit for the interactive CLI instead.
PACKAGECONFIG:remove = "readline"
PACKAGECONFIG:append = " editline"
