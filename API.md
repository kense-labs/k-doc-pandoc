# 文档中间树接口草案

建议导入名为 `doc_pandoc`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_node(doc, kind, level, text) -> bool
convert_tree(doc, target, out) -> i64
is_supported_target(target) -> bool
count_by_kind(doc, kind) -> i64
validate_doc(doc) -> i64
parse_markdown(md, out) -> i64
pandoc_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档内容与解析选项，首个夹具使用「为文档中间树构造最小有效文档内容与解析选项，调用 convert_tree。对照组覆盖多层节点、空文档和转义字符」 |
| 成功 | 返回节点树或转换结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法闭合或重复键必须可定位 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
