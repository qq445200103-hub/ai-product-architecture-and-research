# DEV STATE｜小茶灵 3D 数字空间 Demo

## 当前目标

完成 STEP 01 环境审计，确定唯一部署路线；不安装软件，不进入 STEP 02。

## 已完成

- 检查 Windows、内存、GPU、显存、NVIDIA Driver 与 `nvidia-smi`。
- 检查 CUDA Toolkit、PyTorch、Python、Conda/Miniconda、Git、FFmpeg、COLMAP、Docker Desktop、WSL2、Node.js 与 npm。
- 创建最小项目目录：`docs/`、`data/`、`outputs/`、`scripts/`。
- 写入 `docs/ENV_AUDIT.md`。
- 确定采用 Native 原生隔离环境，不并行部署 Docker。

## 当前环境

- Windows 11 家庭中文版，64 位，Build 26200；内存 15.8 GB。
- NVIDIA GeForce RTX 4060，显存 8188 MiB；Driver 596.21；`nvidia-smi` 正常。
- 驱动报告 CUDA 13.2，但未安装可调用的 CUDA Toolkit/`nvcc`。
- Python 3.14.3 为默认版本；另有 Python 3.11、3.10；均无 PyTorch。
- Git、Node.js、npm 可用。
- FFmpeg、COLMAP、Docker Desktop 不可用。
- WSL2 与 Ubuntu-24.04 已存在，当前停止。
- Miniconda 仅有注册表残留，原 `D:\miniconda` 可执行文件不存在。

## 决定采用哪条路线

**Native 原生隔离环境。**

复用现有 Python 3.10、GPU 和驱动创建项目专用 `venv`；不使用默认 Python 3.14，不修复/叠加 Conda 路线，不部署 Docker。

## 缺少什么

- 项目专用 Python 3.10 虚拟环境。
- CUDA 版 PyTorch。
- Nerfstudio/Splatfacto/gsplat 依赖。
- FFmpeg。
- COLMAP。

## 下一步

等待用户下达 STEP 02。届时只补装上述缺失组件并做最小 CUDA 验证；不安装第二套部署环境，不克隆原始 INRIA 3DGS 仓库，不开发底层算法，不自建 Viewer。

## 当前状态

**STEP 01 已完成并停止。**
