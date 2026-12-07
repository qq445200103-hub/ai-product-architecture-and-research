# 小茶灵 3D 数字空间 Demo｜环境审计

> 审计日期：2026-08-27  
> 当前阶段：STEP 01（只检查，不安装）  
> 结论：采用 **Native 原生隔离环境**，不同时部署 Docker 路线。

## 1. 审计边界

本次只进行了只读环境检查，并创建本项目规定的最小目录与状态文档。未安装、升级或卸载任何软件；未修改其他项目；未克隆 `graphdeco-inria/gaussian-splatting`；未进入 STEP 02。

## 2. 当前环境

| 项目 | 检查结果 | 状态判断 |
|---|---|---|
| 操作系统 | Windows 11 家庭中文版，64 位，Build 26200 | 可用 |
| 系统内存 | 15.8 GB | 可用于第一版 Demo；处理大数据集时需控制规模 |
| GPU | NVIDIA GeForce RTX 4060 Laptop/桌面型号识别为 RTX 4060，显存 8188 MiB | 适合普通版 Splatfacto，不建议第一版使用 `splatfacto-big` |
| NVIDIA Driver | 596.21 | 已安装 |
| `nvidia-smi` | 正常工作；显示 Driver 支持的 CUDA 版本为 13.2 | GPU 驱动侧 CUDA 能力正常 |
| 独立 CUDA Toolkit / `nvcc` | 未发现；`CUDA_PATH`、`CUDA_HOME` 均为空 | 当前没有可调用的本地 CUDA 编译工具链 |
| Python | 默认 3.14.3；另有 3.11、3.10 | 复用 Python 3.10 建独立环境；不使用默认 3.14 |
| PyTorch / CUDA | Python 3.14、3.11、3.10 中均未发现 PyTorch | STEP 02 需要在项目隔离环境中安装 CUDA 版 PyTorch |
| Conda / Miniconda | 命令不可用；注册表保留 `Miniconda3 py313_26.3.2-2`，原路径指向 `D:\miniconda`，但实际 `conda.exe` 不存在 | 属于残留/损坏登记，不作为本项目依赖 |
| Git | 2.54.0.windows.1 | 可用 |
| FFmpeg | 未发现 | STEP 02 需要安装 |
| COLMAP | 未发现 | STEP 02 需要安装 |
| Docker Desktop | 未发现命令、安装目录、服务或运行进程 | 不采用 Docker 路线 |
| WSL2 | 已启用；Ubuntu-24.04，WSL 版本 2，当前停止 | 保留现状，本项目第一版不使用 |
| Node.js | v26.3.0 | 已安装；后续接现成 Web Viewer 时可复用 |
| npm | 11.16.0 | 可用 |

### CUDA 状态说明

`nvidia-smi` 中的“CUDA 13.2”表示当前 NVIDIA 驱动最高支持的 CUDA 兼容级别，不等于电脑已经安装 CUDA Toolkit。当前未发现 `nvcc` 或 CUDA Toolkit 目录，因此 STEP 02 不应把两者混为一谈，也不应先行安装第二套 CUDA。优先使用 PyTorch 随包提供的 CUDA 运行时；只有后续明确出现必须本地编译 CUDA 扩展的证据时，再单独评估 Toolkit。

## 3. 路线决定

选择 **A：Native 原生隔离环境**。

理由：

- RTX 4060、NVIDIA 驱动和 `nvidia-smi` 已正常工作。
- 已有 Python 3.10，可直接建立项目专用虚拟环境，不污染系统默认 Python 和其他项目。
- Docker Desktop 未安装；为第一版 Demo 新增 Docker 会扩大环境和排错范围。
- WSL2 虽已存在，但当前没有 Docker，因此不满足路线 B 的既有条件。
- 第一版只复用 Nerfstudio/Splatfacto、COLMAP、SuperSplat 和现有小茶灵组件，不开发 3DGS 底层算法，也不自建 Viewer。

## 4. 当前缺少

1. 项目专用 Python 3.10 虚拟环境。
2. CUDA 版 PyTorch（仅安装在项目隔离环境中）。
3. Nerfstudio 及其 Splatfacto/gsplat 依赖。
4. FFmpeg。
5. COLMAP。

当前不把 Docker Desktop、第二套 Python、第二条部署路线、原始 INRIA 3DGS 仓库、自研 Viewer 列入安装范围。

## 5. STEP 02 建议顺序（本次不执行）

1. 用现有 Python 3.10 创建项目专用虚拟环境。
2. 在该环境中安装与驱动兼容的 CUDA 版 PyTorch，并先验证 `torch.cuda.is_available()`。
3. 安装 Nerfstudio/Splatfacto，优先采用官方成熟安装方式。
4. 只补装 FFmpeg 与 COLMAP。
5. 以最小样例验证数据处理链路，确认需要本地 CUDA 编译时才评估 CUDA Toolkit。

## 6. 潜在冲突与提醒

- **不要使用默认 Python 3.14**：3D/CUDA 生态对最新 Python 的支持通常滞后，优先锁定现有 Python 3.10。
- **不要把驱动显示的 CUDA 13.2 当成 Toolkit 已安装**：当前没有 `nvcc`。
- **不要修复 Miniconda 与创建 venv 两条路线同时进行**：注册表中的 Miniconda 条目指向已不存在的目录，容易造成路径误判；本项目先用 Python 3.10 `venv`。
- **不要再部署 Docker 路线**：除非 Native 路线经明确验证无法运行，并在后续阶段重新决策。
- **显存控制**：RTX 4060 为 8 GB，第一版使用普通 Splatfacto、小批量数据和保守参数；训练前关闭占用显存的应用。
- **复用边界**：使用 Nerfstudio/Splatfacto、COLMAP、SuperSplat、现成 Web Viewer 和现有小茶灵组件；不改 3DGS 底层算法，不自建 Viewer。

## 7. 阶段结论

STEP 01 已完成。项目停在环境审计阶段，等待用户明确下达 STEP 02 后再补装缺失组件。
