# 有限域契约验证

- 实现提交 `83c9b4837cc76ac809d12c2c8e2e190ac7091f6a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对象访问控制列表（ACL）：位掩码权限（READ/WRITE/ADMIN）、显式 DENY 优先于 ALLOW 与默认拒绝。
- [独立判据及枚举](model.k) 生成 20 个观察值，期望为真的有 6 个，为假的有 14 个。
- 输入边界为主体匹配、位掩码请求组合、ALLOW 与显式 DENY 冲突及未知主体默认拒绝。
- 契约文件 SHA-256 为 `ff662a272b3c1cabbc29131d3a8824d1d0a80fe0baa513c694a72e9bdddeeae7`。

## 结果

```text
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
states: 41 generated, 21 distinct, 0 left on queue, depth 2
actions (times enabled): Done=20 Evaluate=20
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `(deny_mask & want_mask) != 0` 改为 `(deny_mask & want_mask) == 0` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
