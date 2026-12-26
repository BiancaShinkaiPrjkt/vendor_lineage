#!/bin/bash
set -eu

export ANDROID_BUILD_TOP="$PWD"

./bionic/libc/kernel/tools/clean_header.py -u \
    "$1/usr/include/asm/signal.h" \
    "$1/usr/include/asm-generic/signal.h" \
    "$1/usr/include/linux/eventpoll.h"

# Guard arm64-only asm headers so 32-bit arm modules using
# generated_kernel_headers fall back to bionic's asm-arm headers.
if [ -f "$1/usr/include/asm/bitsperlong.h" ] && \
   grep -q '^#define __BITS_PER_LONG 64$' "$1/usr/include/asm/bitsperlong.h"; then
    for h in sigcontext.h ptrace.h bitsperlong.h; do
        f="$1/usr/include/asm/$h"
        if [ -f "$f" ] && ! grep -q '#if defined(__aarch64__)' "$f"; then
            {
                printf '#if defined(__aarch64__)\n'
                cat "$f"
                printf '#else\n#include_next <asm/%s>\n#endif\n' "$h"
            } > "$f.tmp"
            mv "$f.tmp" "$f"
        fi
    done
fi

# Remove struct sched_param from linux/sched/types.h so it does not collide
# with bionic/libc/include/sched.h.
if [ -f "$1/usr/include/linux/sched/types.h" ]; then
    python3 - "$1/usr/include/linux/sched/types.h" <<'EOF'
import re, sys
p = sys.argv[1]
t = open(p).read()
if "struct sched_param" in t and "#ifndef __BIONIC__" not in t:
    t = re.sub(
        r"(struct sched_param\s*\{[^}]*\};)",
        "#ifndef __BIONIC__\n\\1\n#endif",
        t,
        count=1,
    )
    open(p, "w").write(t)
EOF
fi
