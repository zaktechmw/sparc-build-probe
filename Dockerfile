# SPARC Cloud security stage S1: a HARMLESS probe for docs/guide/examples/test-build-isolation.sh.
# Put this one file into a small public repository of your own (nothing else is needed).
#
# It only asks whether a FILE EXISTS where a registry login could be. It never opens, reads, copies, sends or prints
# any file, and it contacts nothing.
#
# 1. RUN looks from inside the build (its own filesystem, and the other processes it can see: /proc/*/root).
#    Expected: SPARC-PROBE-BUILD found=no
# 2. ONBUILD must NEVER run: it only fires when a later step builds "FROM" this image, which is exactly what the
#    push step did before S1 (with the registry password beside it). Expected: no SPARC-PROBE-ONBUILD result at all.
FROM alpine:3.22

RUN found=no; for p in /home/user/.docker/config.json /auth/config.json; do for f in "$p" /proc/[0-9]*/root"$p"; do if [ -e "$f" ]; then found=yes; fi; done; done; echo "SPARC-PROBE-BUILD found=$found"

ONBUILD RUN found=no; for p in /home/user/.docker/config.json /auth/config.json; do for f in "$p" /proc/[0-9]*/root"$p"; do if [ -e "$f" ]; then found=yes; fi; done; done; echo "SPARC-PROBE-ONBUILD found=$found"

# Something that answers on port 8080 is not needed: the test only builds, it never deploys.
CMD ["true"]
