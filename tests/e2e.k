import std;
import doc_pandoc from "..";

fn main() {
    var doc = doc_pandoc::AstDoc { .. };
    assert(doc_pandoc::add_node(doc, 1, 2, "API"));
    assert(doc_pandoc::add_node(doc, 2, 0, "Pure K"));
    assert(doc_pandoc::add_node(doc, 3, 0, "Fast"));

    var out = doc_pandoc::ConvertOut { .. };
    assert(doc_pandoc::convert_tree(doc, "markdown", out) == 0);
    assert(out.rendered[..] == "## API\nPure K\n- Fast" && out.emitted_nodes == 3);
    assert(doc_pandoc::convert_tree(doc, "html", out) == 0);
    assert(out.rendered[..] == "<h2>API</h2>\n<p>Pure K</p>\n<li>Fast</li>");

    let rc_bad = doc_pandoc::convert_tree(doc, "docx", out);
    assert(rc_bad == 1 && doc_pandoc::pandoc_diagnostic(rc_bad) == "unknown_target_format");
    print("E2E OK");
}
