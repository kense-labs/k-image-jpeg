# 有限域契约验证

- 实现提交 `ba3da60c7f3af5c32f36f01a54195b4f49be9e0d`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为纯 K JPEG 码流解析器，校验 SOI/SOF0/SOF2/EOI 标记、8/12 位精度、1/3/4 通道及画布尺寸上限，拒绝截断或超限帧。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 2 个，为假的有 30 个。
- 输入边界为精度、宽高、通道数、渐进模式与截断标志共 64 组 JPEG 码流验证。
- 契约文件 SHA-256 为 `a4bd09dbf0bbf56fd112375c15bc9a427015c2a33fdb4cb1ce21f81b1a01a70b`。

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

在临时副本把 `    if width <= 0 || height <= 0 || width > 16384 || height > 16384 {` 改为 `    if width < 0 || height <= 0 || width > 16384 || height > 16384 {` 后，第 5 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
