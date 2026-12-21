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
    assert(doc_pandoc::is_supported_target("markdown") && doc_pandoc::is_supported_target("html") && !doc_pandoc::is_supported_target("docx"));
    assert(doc_pandoc::count_by_kind(doc, 1) == 1 && doc_pandoc::count_by_kind(doc, 2) == 1 && doc_pandoc::count_by_kind(doc, 3) == 1);
    assert(doc_pandoc::validate_doc(doc) == 0 && doc_pandoc::validate_doc(bad_k) == 2);
    var parsed = doc_pandoc::AstDoc { .. };
    assert(doc_pandoc::parse_markdown("## API\nPure K\n- Fast", parsed) == 0 && parsed.count == 3);
    assert(doc_pandoc::convert_tree(parsed, "html", out) == 0 && out.rendered[..] == "<h2>API</h2>\n<p>Pure K</p>\n<li>Fast</li>");
    print("E2E OK");
}
