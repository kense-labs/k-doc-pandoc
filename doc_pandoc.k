namespace doc_pandoc;

import std;
import .internal.doc_pandoc_core;

// kind: 1=Header, 2=Para, 3=Bullet
struct AstNode {
    kind:  i64      = 0,
    level: i64      = 0,
    text:  u8[..63] = "",
}

struct AstDoc {
    nodes: AstNode[16] = [AstNode { .. }; 16],
    count: i64         = 0,
}

struct ConvertOut {
    rendered:      u8[..511] = "",
    emitted_nodes: i64       = 0,
}

inline fn pandoc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unknown_target_format"; }
    if rc == 2 { return "invalid_ast_node"; }
    return "output_overflow";
}

inline fn add_node(doc: AstDoc&, kind: i64, level: i64, text: const u8[:]) -> bool {
    if doc.count >= 16 || text.len > 63 {
        return false;
    }
    doc.nodes[(doc.count) & 15] = AstNode { kind: kind, level: level, text: text };
    doc.count += 1;
    return true;
}

fn convert_tree(doc: AstDoc&, target: const u8[:], out: ConvertOut&) -> i64 {
    let fmt = doc_pandoc_core::target_code(target);
    if fmt == 0 {
        return 1;
    }
    var buf = str("");
    for i in doc.count {
        let node = doc.nodes[(i) & 15];
        if node.kind < 1 || node.kind > 3 {
            return 2;
        }
        if node.kind == 1 && (node.level < 1 || node.level > 6) {
            return 2;
        }
        if i > 0 {
            buf.push(10);
        }
        if fmt == 1 {
            if node.kind == 1 {
                for j in node.level { buf.push(35); }
                buf.push(32);
            } else if node.kind == 3 {
                buf.append("- ");
            }
            buf.append(node.text[..]);
        } else if fmt == 2 {
            if node.kind == 1 {
                let lv = (48 + node.level) as! u8;
                buf.append("<h"); buf.push(lv); buf.push(62);
                buf.append(node.text[..]);
                buf.append("</h"); buf.push(lv); buf.push(62);
            } else if node.kind == 2 {
                buf.append("<p>"); buf.append(node.text[..]); buf.append("</p>");
            } else {
                buf.append("<li>"); buf.append(node.text[..]); buf.append("</li>");
            }
        } else {
            buf.append(node.text[..]);
        }
    }
    if buf.len > 511 {
        return 3;
    }
    out = ConvertOut { rendered: buf[..], emitted_nodes: doc.count };
    return 0;
}

inline fn is_supported_target(target: const u8[:]) -> bool {
    return doc_pandoc_core::target_code(target) != 0;
}

inline fn count_by_kind(doc: AstDoc&, kind: i64) -> i64 {
    var n: i64 = 0;
    for i in doc.count {
        if doc.nodes[i & 15].kind == kind { n += 1; }
    }
    return n;
}

inline fn validate_doc(doc: AstDoc&) -> i64 {
    for i in doc.count {
        let node = doc.nodes[i & 15];
        if node.kind < 1 || node.kind > 3 { return 2; }
        if node.kind == 1 && (node.level < 1 || node.level > 6) { return 2; }
    }
    return 0;
}

fn parse_markdown(md: const u8[:], out: AstDoc&) -> i64 {
    var next = AstDoc { .. };
    for raw in split(md, '\n') {
        var line = raw;
        if line.len > 0 && line[line.len - 1] == 13 {
            line = line[..line.len - 1];
        }
        if line.len == 0 { continue; }
        var h: i64 = 0;
        while h < line.len && line[h] == 35 { h += 1; }
        if h > 0 && h < line.len && line[h] == 32 {
            if h > 6 || !add_node(next, 1, h, line[h + 1..]) { return 2; }
        } else if line.len >= 2 && line[0] == 45 && line[1] == 32 {
            if !add_node(next, 3, 0, line[2..]) { return 2; }
        } else {
            if !add_node(next, 2, 0, line) { return 2; }
        }
    }
    for i in next.count {
        out.nodes[i & 15] = next.nodes[i & 15];
    }
    out.count = next.count;
    return 0;
}
