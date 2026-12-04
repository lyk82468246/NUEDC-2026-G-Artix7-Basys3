# 当前版本与验证状态

核对日期：2026-11-27。当前RTL功能版本为`e723d26`，新增时域波形横向补偿。用户已确认新bit实屏方向正确，并完成Flash编程/Verify、重新上电和信号发生器功能复测。完整证据见[本轮构建与启动验证](../reports/boot_release_20261127/README.md)，仿真见[方向修订记录](wave_direction_20261127.md)。

## 程序与调试文件

| 项目 | 当前记录 |
| --- | --- |
| RTL功能版本 | `e723d26`，包含此前`e733a9e`窗ROM读取修复与本轮wave方向补偿 |
| bit / LTX | `G_FPGA.runs/impl_1/G_FPGA_Top.bit`、`debug_nets.ltx`，2026-11-27 11:17:48 |
| 实现时序 | WNS +0.123 ns、WHS +0.016 ns、TNS/THS 0 |
| 当前启动镜像 | `test_results/boot_20261127_wavefix_e723d26.mcs`，用户已烧写并重新上电验证 |
| 发布版本 | `v2026.11.27`，产物及SHA256见本轮manifest |
| 历史镜像 | 11月6日`p2_boot_20261106_romfix_e733a9e.mcs`及更早`p2_boot_01.mcs`均非当前版本 |

源码、构建报告及硬件证据必须按版本对应。11月6日构建与标定历史仍保留在[原镜像审计](../reports/boot_mcs_20261106/README.md)。运行目录中的bit/MCS不随Git克隆自动出现，可从Release获取本轮发布产物。

## 标定状态

| 项目 | 当前活动/Flash保存值 | RTL回退默认值 |
| --- | ---: | ---: |
| Vpp / 波形Amax系数 | 3576768 | 3623460 |
| RMS系数 | 3601627 | 3701829 |
| FFT正弦峰值系数 | 4079 | 4194 |

均为unsigned Q16.16 µV/raw。2026-11-06在线应用epoch2，B槽source2、sequence1、saved_epoch2，保存回读`SAVED_AND_VERIFIED`、dirty0、error0；保存与活动bank一致。[原始数据与验证](../reports/afg_calibration_20261106/README.md)包含100kHz四点拟合、125/225mVpp独立幅值验证、175mVpp实际VIO输出和10/200kHz检查。

参考是AFG1022 **HIGHZ显示设定值**，不是连接器端独立绝对电压标定。FFT幅值为正弦峰值，不是Vpp或RMS。当前记录优先于RTL默认值；无需重生成bit/MCS。2026-11-27镜像升级前后及重新上电均读到相同B槽sequence1/saved_epoch2，活动bank与保存bank一致，dirty0/error0，已补齐本板该B槽的升级保留与冷启动恢复证据。

## 已验证与待验证

| 范围 | 结论与证据 |
| --- | --- |
| ROM时序 | 真实IP三帧/24576点加窗输入检查、强制AXI背压及旧版负对照通过；[报告](../reports/fft_window_alignment_fix_20261106/README.md) |
| 单音散点失效 | BNC/SMA重新连接后11/12/42/100kHz均变为单候选有效帧；[前后对照](../reports/single_tone_reseat_20261106/README.md) |
| 约189kHz弱峰经验 | 10月23日及11月6日均有接触恢复前后对照；重现时优先检查连接，不先改算法门限或写固定陷波 |
| 标定持久化 | A槽历史save/reload/恢复已测；B槽已于11月27日完成升级保留、冷启动及活动bank一致核对；[新证据](../reports/boot_release_20261127/README.md) |
| 显示 | 已有1T/3T/fft实屏照片，11月27日wave方向补偿经用户实测符合预期；更换屏幕工程或信号条件仍按现场验收 |
| 代表性实验 | 报告已有A三音、B高频与弱基波、C的1/2 MHz及高频细扫，C同时记录超差与无效帧；不等于整个范围全通过 |
| 待补齐 | 独立绝对电压精度、长期/全频段重复性、完整边界覆盖、ADC外部时序/CDC假设及精密端到端计时 |

## 现场优先处理顺序

1. 再现固定约189～192kHz弱峰或单音横杠时，先关闭OUT，检查BNC/SMA锁紧、共地及电源，再用相同源设置作新帧前后对照。频率接近是经验线索，不单独证明振荡机理。
2. 确认源为HIGHZ、CW、0V偏置，频率与幅值回读一致；不要把旧ILA capture当实时数据。
3. 通过schema3看原始候选与qualified结果，区分采集超时、无信号和谐波一致性拒绝。故障码锁存到复位，成功新帧不自动清除。
4. 连接稳定后再做[现场验收](contest_acceptance_runbook.md)与标定复核。

当前没有A模式Vpp低于100mV或高于250mV就拒绝的代码；主要有效性门控是谱/谐波判定和RMS raw≥64。A模式搜索bin20～400（10～200kHz），不能把题目幅值适用范围误读为RTL硬拒绝范围。

## 供电与尺寸范围更正（用户最新确认）

整机外部只有一路直流+5 V，内部先用现成Boost升至12 V，再接所称MP5418模块产生±5 V；用户确认单点共地、电脑USB不参与供电。Basys3、AD9226模块和串口屏直接接外部+5 V，转换后的±5 V仅供SGM8302；不再把±5 V模拟轨解释为违反单路供电。屏幕≥6英寸仅由用户允许放宽项目范围，未核实官方豁免。详见[完整审计及报告素材](report_materials_2026-11-06.md)。该供电信息来自用户确认，不代表经过独立电源纹波/负载能力测量。

## 同轮资源与外部时序审计

当前11月27日placed资源为LUT20017/20800、FF28709/41600、BRAM48.5/50、DSP90/90，routed DRC有53条Warning、无Error，WNS +0.123 ns、WHS +0.016 ns。见[本轮原始报告](../reports/boot_release_20261127/README.md)。以下11月6日数据保留为历史外部时序审计，不能与本轮拼接为一份实现结果。

11月6日08:28 placed报告：LUT19887/20800、FF28675/41600、BRAM48.5/50、DSP90/90；同轮routed DRC为52项Warning、methodology为90项Warning，check_timing仍有11个输入/29个输出缺少延迟约束。没有把placed资源称为另跑的post-route资源，也不以正WNS证明外部ADC接口已独立验收。原始报告已归档到[离线审计证据](../reports/report_audit_20261106/README.md)，完整说明见[报告素材](report_materials_2026-11-06.md)。

## 课程验收入口（2026-12-04整理）

[课程操作与答辩指南](course_acceptance_guide_20261204.md)给出5～8分钟演示编排、AFG GUI配方、常见追问及回答边界。本次为文档核对，无新增硬件实验。Release报告PDF仍沿用11月13日稿件，资源及时序表为11月6日基线；答辩引用当前构建时应同时提供11月27日证据。
