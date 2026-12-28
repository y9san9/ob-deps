package build

import "core:os"

platform :: ODIN_OS_STRING + "-" + ODIN_ARCH_STRING
platform_linker :: "-extra-linker-flags:\"-Ldeps/" + platform + "\""
