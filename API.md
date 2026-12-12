# 带宽调度接口草案

建议导入名为 `transfer_bandwidth`。以下为讨论用伪签名，未承诺 K ABI。

```text
acquire_bandwidth(input, options) -> Result
bandwidth_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 内容与传输目标，首个夹具使用「为带宽调度构造最小有效内容与传输目标，调用 acquire_bandwidth。对照组覆盖零字节、分块传输与中断恢复」 |
| 成功 | 返回进度及完整性结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。校验失败不能标为完成 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
