# k-kv-bitcask

K0629 · 追加存储 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Bitcask 追加日志与内存 Keydir 索引，新写入与墓碑删除追加至日志尾部并更新最新偏移，拒绝超容量或非法键。

## 架构与安装

根门面 [`kv_bitcask.k`](kv_bitcask.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_bitcask;`：

```sh
k add kense-labs/k-kv-bitcask --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_bitcask.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：容量 1..3、键 0..2、墓碑标志 0..1 与历史写入步数 0..2 共 36 组追加状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
