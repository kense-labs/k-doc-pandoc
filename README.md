# k-doc-pandoc

K0259 · 文档中间树 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Pandoc 风格文档中间树 (Header/Para/Bullet) 构建与目标格式转换（markdown/html/plain），拒绝未知目标格式与非法节点类型。

## 架构与安装

根门面 [`doc_pandoc.k`](doc_pandoc.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import doc_pandoc;`：

```sh
k add kense-labs/k-doc-pandoc --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](doc_pandoc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖 3 种合法目标格式 + 1 种非法格式、节点类型与标题层级校验共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
