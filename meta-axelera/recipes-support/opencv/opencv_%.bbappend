PACKAGECONFIG:append:axelera-machine = " gstreamer opencl python3 dnn"

# opencv-apps ships no shell scripts; nothing in it needs bash.
RDEPENDS:${PN}-apps:remove = "bash"
