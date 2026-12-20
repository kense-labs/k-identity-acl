# k-identity-acl

K0496 · 对象访问规则 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对象访问控制列表（ACL）：位掩码权限（READ/WRITE/ADMIN）、显式 DENY 优先于 ALLOW 与默认拒绝。

## 架构与安装

根门面 [`identity_acl.k`](identity_acl.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_acl;`：

```sh
k add kense-labs/k-identity-acl --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_acl.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：主体匹配、位掩码请求组合、ALLOW 与显式 DENY 冲突及未知主体默认拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
