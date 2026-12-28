# Odin Build

This is an example of Odin Build with a plain Odin dependency. In this case,
TOML parser. It was added by using:

```sh
./ob add https://github.com/Up05/toml_parser toml
```

Then it was modified a little bit (because current master didn't compile) and
used by importing with:

```odin
import "deps:toml"
```
