# 流式乘加单元（Streaming MAC Unit）设计 / 验证 / 综合报告

`out = a*b + c`，有符号 8-bit 操作数。完成基础全部要求 + 进阶（txn_id 乱序返回 + PIPE_STAGES 参数化）。
工具链：Synopsys VCS（仿真）、DC O-2018（综合），经 `hardware-debug-skill` 的 `vcs-sim` / `dc-synth` 驱动。

---

## 1. 接口与数据语义

有符号：`a,b,c ∈ [-128,127]`，`a*b ∈ [-16256,16384]`，`out = a*b+c ∈ [-16384,16511]`，
用 17-bit 有符号 `out[16:0]` 表示，`bit16` 为符号位，**数值域内不溢出**。
"溢出边界"用例取 ±极值（如 `(-128)*(-128)+127`、`(-128)*127-128`）。

| 顶层 | 输入通道 | 输出通道 |
|---|---|---|
| `mac_unit`（基础） | `a/b/c[7:0]` + `*_vld/*_rdy` | `out[16:0]` + `out_vld/out_rdy` |
| `mac_unit_ooo`（进阶） | 上述 + 每路 `*_id[3:0]` | 上述 + `out_id[3:0]` |

两者都带参数 `PIPE_STAGES = 1..3`。

## 2. 模块层次

```
mac_pkg.sv          DW=8, IDW=4, NID=16, PW=16, OW=17
skid_buffer.sv      1 深弹性寄存器（registered valid/data，背压不丢数）
mac_datapath.sv     参数化 PIPE_STAGES 的弹性流水 a*b+c（payload 透传 id）
mac_unit.sv         基础顶层：三路独立 skid 捕获 → join → datapath
mac_unit_ooo.sv     进阶顶层：16 项 id 事务表 → 仲裁 → 发射寄存器 → datapath → 乱序输出
mac_syn_wrappers.sv 固定 PIPE_STAGES 的综合顶层（DC 不支持参数覆盖）
```

## 3. 关键设计决策

### 3.1 握手协议（两条规则的落地）
- `out_vld` 由寄存器产生，**不组合依赖 `out_rdy`**；valid 拉高后保持到握手（背压期间稳定）。
- 三路输入**各自独立捕获**，某通道的 `*_rdy` 绝不等待其他通道——无跨通道组合环，无死锁。
- `*_rdy` 可依赖本通道 valid/payload（ready 依赖 ready/valid 合法，不构成 valid←ready 环）。
- 看门狗超时断言兜底证明无死锁。

### 3.2 背压
结果锁存在弹性流水末级 / 输出 skid，`out_vld&&!out_rdy` 期间保持、不重算、不被下一笔覆盖。

### 3.3 PIPE_STAGES 切分（为什么 3 级才真正提速）
- 1 级：组合 `a*b+c`，单输出寄存器。
- 2 级：`p=a*b` / `out=p+c`。**乘法器是长路径**，把乘/加切两级几乎不缩短关键路径。
- 3 级：按 `b` 的高/低半字节把 8×8 乘法拆成两个 8×4 子乘法（`b=16·bhi+blo`，`bhi=signed(b[7:4])`），
  再合并、最后加 `c`。**只有切开乘法器**才真正缩短关键路径（综合数据印证，见 §5）。
- 弹性流水：每级带 valid 位，仅当下游可收时整体推进，stall 时各级保持——不丢数且 valid 不握手不落。

### 3.4 进阶：id 匹配 + 乱序（mac_unit_ooo）
16 项按 id 索引的事务表，每项标志 `ga/gb/gc/issued/done`：
- `a_rdy = ~ga[a_id]`：同一 id 上一笔未排空则背压（处理 ID 复用），保证每个 id 同时至多一笔在飞。
- 三操作数到齐 → 轮询仲裁发射，id 随路进流水线；结果按 id 回填、置 `done`。
- 输出端在所有 `done` 项中轮询发出 `out`+`out_id`，握手后清空该项 → 释放 id。
- **乱序天然成立**（先凑齐先走，与到达/id 顺序无关），每项恰好产出一次 → 无丢失、无重复。
- **发射寄存器级**：仲裁器 + 16:1 操作数 mux 与算术之间插一级 skid，将组合锥切开
  （把 OOO 关键路径从 ~27ns 降到 ~16.9ns，见 §5）。

## 4. 验证

结构化自检 TB（非 UVM）：每路独立 driver（不等 ready 拉 valid、握手前不撤）、随机背压、
monitor、参考模型 `ref_mac`、约束随机事务（向 ±128/127/0 角点加权）、协议 SVA、看门狗。
基础用顺序 scoreboard，进阶用按 id 关联 scoreboard（查无丢/无重/值正确，容忍乱序）。

覆盖场景：同拍到达、短时错拍、背压 3~20 cycle、±边界、随机回归、复位打断在途并恢复；
进阶额外：16 笔满载在飞、id 复用背压、乱序完成。

### 结果（VCS，三档 PIPE_STAGES 全过，`errors=0`）

| 配置 | checked | errors | 说明 |
|---|---|---|---|
| basic P1/P2/P3 | 1763 / 1765 / 1763 | 0 / 0 / 0 | 含 343 角点穷举 + 1000 随机 + 复位恢复 |
| ooo   P1/P2/P3 | 1497 / 1496 / 1495 | 0 / 0 / 0 | `peak_inflight=16`，`ooo_returns=59/71/60`（真实乱序） |

- 三档结果逐位一致 → PIPE_STAGES 功能等价；3 级半字节拆分乘法器与组合版结果相同。
- `sent−recv=40` 恰为复位场景丢弃的在途事务；复位后 `out_vld=0`、无杂散输出、计算恢复正确。
- `peak_inflight=16` 证明 16 项事务表满载被真实触达；`ooo_returns>0` 证明乱序返回真实发生且校验通过。

## 5. 综合与 PPA（DC O-2018，目标库 lsi_10k.db，clk 周期 5.0ns 等约束最大努力）

> lsi_10k 是 DC 自带的老教学库（~0.5µm 量级，绝对延迟偏大）；本机无外部 PDK。
> 绝对 ns 不代表先进工艺，**横向相对比较有效**。6 个配置同一约束、同等优化力度，可比。
> 面积单位为库面积单位；FF 数 = Sequential Cell Count。

| 顶层 | 延迟(cyc) | 关键路径(ns) | ≈Fmax(MHz) | WNS@5ns | TNS | FF 数 | 组合单元 | 总面积 | 组合/时序面积占比 |
|---|---|---|---|---|---|---|---|---|---|
| mac_basic_p1 | 1 | 13.68 | 73 | -9.48  | -214.8 | 45  | 313 | 1378  | 72% / 28% |
| mac_basic_p2 | 2 | 13.47 | 74 | -9.27  | -275.3 | 70  | 386 | 1778  | 64% / 36% |
| mac_basic_p3 | 3 | **10.55** | **95** | -6.35 | -316.6 | 104 | 528 | 2392 | 59% / 41% |
| mac_ooo_p1   | 1+1 | 16.91 | 59 | -12.76 | -4773 | 816 | 2771 | 12765 | 53% / 47% |
| mac_ooo_p2   | 1+2 | 16.86 | 59 | -12.71 | -4713 | 846 | 2843 | 13411 | 53% / 47% |
| mac_ooo_p3   | 1+3 | 16.85 | 59 | -12.70 | -4724 | 883 | 3098 | 13662 | 52% / 48% |

关键路径起点/终点均为寄存器（reg-to-reg），报告见 `syn/run_*/reports/{timing,area,qor}.rpt`。

### 分析
1. **基础流水线**：`13.68 → 13.47 → 10.55 ns`。P1→P2 几乎不变——乘法器是长路径，单纯切"乘/加"
   不缩短乘法本身；P2→P3 显著下降——半字节拆分把 8×8 乘法切成两个 8×4。**这是 3 级方案的价值所在**，
   也验证了 §3.3 的设计取舍。代价：FF 与面积单调上升（45→70→104 FF，1378→2392 面积）。
2. **OOO 关键路径**（~16.9ns）由**轮询仲裁器 + 16:1 操作数 mux**主导，而非算术，
   故 datapath 级数对 OOO 的 Fmax 几乎无影响（16.91/16.86/16.85）。
   插入发射寄存器后已从初版的 ~27ns 降到 ~16.9ns；要再提速需把仲裁本身流水化（多周期发射）。
3. **OOO 面积 ≈ 基础的 9×**（~12.8k vs ~1.4k），主因是 16 项事务表的存储（FF 占比 ~47%，816+ FF）。
   这是"乱序 + 多笔在飞"能力的直接成本。

> 备注：本机 `dc_lib.tcl` 指向的 GSMC13 库为 Docker 内路径、本机不存在；`syn/io.sdc` 提供
> 含 I/O 延迟的完整约束，供实验室 GSMC13/DC 流程（`make dc`）复跑。

## 6. 复现

```bash
source /home/public/app/synopsys/eda.rc      # 一次性进入 EDA 环境
./sim/run.sh                                  # 全部功能回归（basic+ooo × P1/P2/P3）
./syn/run.sh                                  # PPA 综合扫描（默认 5.0ns）
# 波形排查示例（无需 GUI）：
python ~/code/hardware-debug-skill/scripts/hw_debug_cli.py \
    query-signal-value --waveform sim/work_ooo_p1/ooo_p1.fsdb \
    --signal tb_mac_unit_ooo.u_dut.out_vld --time 50000
```

## 7. 文件清单

- RTL：`rtl/{mac_pkg,skid_buffer,mac_datapath,mac_unit,mac_unit_ooo,mac_syn_wrappers}.sv`
- TB：`tb/{mac_tb_pkg,tb_mac_unit,tb_mac_unit_ooo}.sv`
- 文件列表：`sim/{flist_basic,flist_ooo,flist_syn}.f`
- 约束：`syn/io.sdc`
- 脚本：`sim/run.sh`、`syn/run.sh`
- 报告：本文件；原始报告在 `syn/run_*/reports/`、仿真日志在 `sim/work_*/sim.log`
