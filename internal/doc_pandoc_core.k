namespace doc_pandoc_core;

import std;

inline fn target_code(fmt: const u8[:]) -> i64 {
    if fmt == "markdown" { return 1; }
    if fmt == "html" { return 2; }
    if fmt == "plain" { return 3; }
    return 0;
}
