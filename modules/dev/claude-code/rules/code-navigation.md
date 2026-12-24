# Code navigation

For a symbol in a language with a configured server (where it is defined, who uses it, what type it has), use the `LSP` tool before `grep`. If it is not loaded, load it with `ToolSearch` and the query `select:LSP`. Keep `grep` for text: strings, configuration, comments.

When there is no server for the file, or it returns an error, use `grep`. If the server reports unresolved imports, its references are incomplete: confirm with `grep` and say so.
