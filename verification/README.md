# 有限域契约验证

- 实现提交 `48094be9f209197d38274ff43c8f779b24da30b9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Bitcask 追加日志与内存 Keydir 索引，新写入与墓碑删除追加至日志尾部并更新最新偏移，拒绝超容量或非法键。
- [独立判据及枚举](model.k) 生成 54 个观察值，期望为真的有 24 个，为假的有 30 个。
- 输入边界为容量 1..3、键 0..2、墓碑标志 0..1 与历史写入步数 0..2 共 36 组追加状态。
- 契约文件 SHA-256 为 `a39c087f3d42c0c70e75bb8bdb867443a175b91e43f0def9ed92c2f9a51214d6`。

## 结果

```text
states: 107 generated, 54 distinct, 0 left on queue, depth 2
actions (times enabled): Done=53 Evaluate=53
VERDICT: PASS
states: 109 generated, 55 distinct, 0 left on queue, depth 2
actions (times enabled): Done=54 Evaluate=54
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if store.log_len >= store.cap {` 改为 `    if store.log_len > store.cap {` 后，第 8 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
