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

    // Plain target, oversized add_node, invalid AST nodes, output overflow & diagnostics
    assert(doc_pandoc::convert_tree(doc, "plain", out) == 0);
    assert(!doc_pandoc::add_node(doc, 2, 0, "01234567890123456789012345678901234567890123456789012345678901234"));
    var bad_k = doc_pandoc::AstDoc { .. };
    assert(doc_pandoc::add_node(bad_k, 9, 0, "x"));
    assert(doc_pandoc::convert_tree(bad_k, "html", out) == 2);
    var bad_lvl = doc_pandoc::AstDoc { .. };
    assert(doc_pandoc::add_node(bad_lvl, 1, 7, "x"));
    assert(doc_pandoc::convert_tree(bad_lvl, "html", out) == 2);
    var big_doc = doc_pandoc::AstDoc { .. };
    for i in 10 {
        assert(doc_pandoc::add_node(big_doc, 2, 0, "012345678901234567890123456789012345678901234567890123456789"));
    }
    assert(doc_pandoc::convert_tree(big_doc, "html", out) == 3);
    assert(doc_pandoc::pandoc_diagnostic(2) == "invalid_ast_node");
    assert(doc_pandoc::pandoc_diagnostic(3) == "output_overflow");
    print("E2E OK");
}
