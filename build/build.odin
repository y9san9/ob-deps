package build

import "core:fmt"
import "core:os"
import "core:slice"
import "core:flags"

main :: proc() {
    if len(os.args) < 2 {
        usage()
        return
    }

    switch os.args[1] {
    case "check":
        exec({"odin check . -collection:deps=deps"}, expect = false)
    case "build":
        exec({"odin build . -collection:deps=deps"}, expect = false)
    case "run":
        exec({"odin run . -collection:deps=deps"}, expect = false)
    case "add":
        add()
    case "rm":
        rm()
    case:
        fmt.printfln("Unknown subcommand '{}'", os.args[1])
        usage()
    }
}

usage :: proc() {
    fmt.println("Usage:")
    fmt.println("\t./ob [subcommand]")
    fmt.println("Subcommands:")
    fmt.println("\t* check: odin check")
    fmt.println("\t* build: odin build")
    fmt.println("\t* run: odin run")
}

unchecked :: proc(
    args: ..any,
    sep: string = " ",
    loc := #caller_location,
) -> ! {
    if len(args) == 0 {
        panic("Odin Build is unsafe by default which often helps in a scripting environment.")
    }
    message := "Odin Build is unsafe by default which often helps in a scripting environment. Debug info:"
    joined := slice.concatenate([][]any{{message}, args})
    fmt.println()
    panic(fmt.aprint(..joined, sep = sep), loc)
}
