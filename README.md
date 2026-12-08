# 采集波形的压缩块交付与链路补发

采集端、链路信用及主机提供的选取和回执记录同时保留，样本含低变化与满幅变化两种片段。 采集记录为本地合成数据。回放时钟周期为 `clk` 10 ns。

每块首样本时 `observe` 表示主机已选取该块。样本拍上的 `marker` 表示台架标记。`wire_ready` 代表链路接受下一字节。`receipt` 为主机回执，`rejected` 请求按同一内容重取。原样封装负载为每样本低字节先发。差分封装首样本为原样，随后每个差值在 -127 至 127 时发一个 8 位双补码，其余发 0x80 及该样本低、高字节。块头字段顺序为轮次、块号低高字节、封装类型、该块负载长度低高字节。内容校验使用 CRC-16/CCITT-FALSE，覆盖按原样封装排列的全部 64 个样本。缺口帧使用封装类型 2、零字节负载及零校验。

## 记录格式

- `protected-incompressible`。长差分片段恰逢旧块重取请求，最后一个样本才出现标记。
- `late-receipt-after-restart`。重新启动后旧轮块回执迟到，链路也暂停若干拍。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `sample_valid` | 1 |
| `sample` | 16 |
| `marker` | 1 |
| `block_id` | 16 |
| `observe` | 1 |
| `wire_ready` | 1 |
| `receipt` | 1 |
| `rejected` | 1 |
| `receipt_block` | 16 |
| `receipt_round` | 4 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=protected-incompressible
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
