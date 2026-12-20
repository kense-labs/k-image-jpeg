# k-image-jpeg

K1403 · 照片压缩 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K JPEG 码流解析器，校验 SOI/SOF0/SOF2/EOI 标记、8/12 位精度、1/3/4 通道及画布尺寸上限，拒绝截断或超限帧。

## 架构与安装

根门面 [`image_jpeg.k`](image_jpeg.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_jpeg;`：

```sh
k add kense-labs/k-image-jpeg --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_jpeg.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：精度、宽高、通道数、渐进模式与截断标志共 64 组 JPEG 码流验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
