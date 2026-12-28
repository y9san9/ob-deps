/*
   A set of utilities that simplify interactions with "core:os" module in a
   scripting environment
*/
package build

import "core:os"
import "core:strings"
import "core:log"

/*
   A little syntax abuse which is fine for scripts. If you surround your string
   with additional {}, it will not be escaped, so instead of writing
   exec("odin", "run", "build") you can write exec({"odin run build"}).

   It can be in any place obviously, just make your string into an array and
   write a string literal you don't want to be escaped.
*/
Command_Part :: union {
    string,
    []string,
}

Exec_Fail :: distinct os.Process_State

Exec_Error :: union {
    Exec_Fail,
    os.Error,
}

try_exec :: proc(
    command: ..Command_Part,
    expect: bool = true,
) -> (result: os.Process_State, error: Exec_Error) {
    joined: [dynamic]string
    for part in command {
        switch casted in part {
        case string:
            append(&joined, casted)
        case []string:
            for raw in casted {
                split := strings.split(raw, " ")
                append(&joined, ..split)
            }
        }
    }
    context.logger = log.create_console_logger(
        opt = log.Default_Console_Logger_Opts - {
            .Level,
            .Short_File_Path,
            .Line,
            .Procedure,
        },
    )
    log.info("$", strings.join(joined[:], sep = " "))
    process := os.process_start({
        command = joined[:],
        stdin = os.stdin,
        stderr = os.stderr,
        stdout = os.stdout,
    }) or_return
    state := os.process_wait(process) or_return
    if expect && state.exit_code != 0 {
        return {}, Exec_Fail(state)
    }
    return state, nil
}

exec :: proc(
    command: ..Command_Part,
    expect: bool = true,
    loc := #caller_location,
) -> os.Process_State {
    result, err := try_exec(..command, expect = expect)
    if err != nil do unchecked(err, loc = loc)
    return result
}

resolve :: proc(components: ..string) -> string {
    joined := os.join_path(components, context.allocator) or_else unchecked()
    if os.is_absolute_path(joined) {
        return joined
    }
    working_directory := os.get_working_directory(context.allocator) or_else
        unchecked()
    return os.join_path(
        {working_directory, joined},
        context.allocator,
    ) or_else unchecked()
}
