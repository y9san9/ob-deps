/*
   ob-style deps commands. These are not functions, but subcommands
   intentionally. This is made to avoid automations that will make ob a package
   manager.
*/
package build

import "core:os"
import "core:flags"
import "core:strings"
import "core:fmt"

Add_Options :: struct {
    url: string `args:"pos=0,required" usage:"Repo URL"`,
    name: string `args:"pos=1" usage:"Dependency name under /deps"`,
    tag: string `usage:"Tag to used to clone"`
}

add :: proc() {
    if len(os.args) < 3 {
        stream := os.to_stream(os.stdin)
        flags.write_usage(stream, Add_Options, program = "./ob add", style = .Unix)
        return
    }
    options: Add_Options
    flags.parse_or_exit(&options, os.args[1:], .Unix)
    command: [dynamic]Command_Part
    append(&command, "git", "clone", options.url)
    destination := destination_from_url(options.url, options.name)
    if options.name != "" {
        append(&command, destination)
    }
    if options.tag != "" {
        append(&command, options.tag)
    }
    append(&command, "--depth=1")
    exec(..command[:])
    os.set_working_directory(destination)
    os.remove_all(".git")
    fmt.println("Removed .git folder")
}

destination_from_url :: proc(
    url: string,
    name: string,
) -> string {
    if len(name) > 0 do return resolve("deps", name)
    split := strings.split(url, sep = "/")
    return resolve("deps", split[len(split) - 1])
}

rm :: proc() {
    if len(os.args) < 3 {
        fmt.println("Usage: ./ob rm name")
        fmt.println("Removes file or directory under deps/name")
        return
    }
    path := resolve("deps", os.args[2])
    if os.exists(path) {
        os.remove_all(resolve("deps", os.args[2]))
    } else {
        fmt.printfln("'{}' doesn't exist", path)
    }
}

