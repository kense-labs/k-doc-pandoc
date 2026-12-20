import std;
import doc_pandoc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for fmt_i in 4 {
        for kind in 1..5 {
            for lvl in 2 {
                let target = if fmt_i == 0 { "markdown" } else if fmt_i == 1 { "html" } else if fmt_i == 2 { "plain" } else { "pdf" };
                var doc = doc_pandoc::AstDoc { .. };
                assert(doc_pandoc::add_node(doc, kind, lvl, "Item"));
                let expected = fmt_i < 3 && kind <= 3 && (kind != 1 || lvl >= 1);
                var out = doc_pandoc::ConvertOut { .. };
                let rc = doc_pandoc::convert_tree(doc, target, out);
                let actual = rc == 0;
                let post = if expected { out.emitted_nodes == 1 && out.rendered.len > 0 } else { out.emitted_nodes == 0 && rc != 0 };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
