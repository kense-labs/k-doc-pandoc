# 有限域契约验证

- 实现提交 `641482c419a4154c04b22f39d7bfc65878f26287`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Pandoc 风格文档中间树 (Header/Para/Bullet) 构建与目标格式转换（markdown/html/plain），拒绝未知目标格式与非法节点类型。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 15 个，为假的有 17 个。
- 输入边界为覆盖 3 种合法目标格式 + 1 种非法格式、节点类型与标题层级校验共 32 组样本。
- 契约文件 SHA-256 为 `8dfb4d37369481f4512347633fb3bd24a850180b413a27bf96d02136b130c012`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if node.kind == 1 && (node.level < 1 || node.level > 6) {` 改为 `if node.kind == 1 && (node.level < 0 || node.level > 6) {` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
