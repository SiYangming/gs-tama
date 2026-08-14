# gs-tama 1.0.4 构建与发布 Spec

## Why
用户 fork 的 gs-tama 需要发布 1.0.4 版本（Python3 迁移 + 7 个 bug 修复），以 conda 包（anaconda 频道）和 Docker 镜像（quay.io）两种形式分发，替代已过时、依赖 Python 2.7 的官方 1.0.3 包。当前 conda-forge/bioconda 已移除 `python 2.7`，因此必须改用 Python3 代码。

## What Changes
- 合并 `py3-upgrade`（Python2→3 迁移）与 `genomerik-fixes`（7 个 bug 修复，已并入 master），生成 Python3 版 1.0.4 代码。
- 更新 `v1.0.4` tag 指向 Python3 代码（当前 tag 仍是 Python2）。
- 基于 bioconda 1.0.3 配方创建 1.0.4 配方：版本号、source、依赖 Python 版本变更。
- 构建 conda 包并推送到用户 anaconda 频道。
- 构建最小化 Docker 镜像并推送到用户 quay.io 仓库。
- **BREAKING**：运行依赖 `python 2.7` → `python >=3`。

## Impact
- Affected specs: gs-tama 分发包构建
- Affected code: `tama_collapse.py`、`tama_merge.py`、`tama_go/*.py`（Python3 迁移 + 7 个修复）
- Affected 产物: conda 包（`gs-tama=1.0.4`）、Docker 镜像（`quay.io/<org>/gs-tama:1.0.4`）

## ADDED Requirements

### Requirement: Python3 版 1.0.4 源码
系统 SHALL 生成合并了 Python3 迁移与 7 个 bug 修复的 1.0.4 源码，并作为 conda 包与 Docker 镜像的 source。

#### Scenario: 合并冲突解决
- **WHEN** 合并 `py3-upgrade` 与 master（含 7 修复）时同一处发生冲突
- **THEN** 以 master 的 bug 修复语义为准，同时以 Python3 语法表达该处代码（即保留修复逻辑，避免回退到 `xrange`/`print` 语句等 Python2 写法）

#### Scenario: 源码为合法 Python3
- **WHEN** 合并完成后
- **THEN** 源码中不存在 `xrange`、`iteritems`、`print` 语句等 Python2 语法残留

#### Scenario: 版本元数据
- **WHEN** 合并完成后
- **THEN** `tc_version` 为 `1.0.4`，`tc_date` 更新为当前日期 `2026-08-14`

### Requirement: conda 包构建
系统 SHALL 基于 bioconda 1.0.3 配方构建 `gs-tama=1.0.4` 的 noarch conda 包，运行依赖 `python >=3`，并上传到用户已登录的 anaconda 频道。

#### Scenario: 配方依赖
- **WHEN** 解析配方
- **THEN** 依赖包含 `python >=3`、`biopython`、`pysam`、`bedtools`、`blast`、`samtools`，不含 `python 2.7`

#### Scenario: 包自检通过
- **WHEN** 运行配方 test 命令
- **THEN** `tama_collapse.py -version` 输出 1.0.4 版本号

### Requirement: Docker 镜像构建
系统 SHALL 构建最小化的 gs-tama 1.0.4 Docker 镜像，清理安装缓存，并推送到用户已登录的 quay.io 仓库。

#### Scenario: 镜像最小化
- **WHEN** 构建镜像
- **THEN** 使用精简基础镜像，并在安装后执行 `conda clean -afy` 及清理其他包管理缓存

## MODIFIED Requirements

### Requirement: gs-tama 配方版本与来源
从 bioconda 1.0.3 配方修改：
- `version`: `1.0.3` → `1.0.4`
- `source.url`: `sguizard/gs-tama` 的 `1.0.3` → `SiYangming/gs-tama` 的 `v1.0.4`
- `source.sha256`: 改为 v1.0.4 源码 tar.gz 的实际 sha256
- `requirements.run`: `python 2.7` → `python >=3`
- 其余依赖（biopython/pysam/bedtools/blast/samtools）与 test 命令保持不变

## REMOVED Requirements

### Requirement: Python 2.7 支持
**Reason**: conda-forge/bioconda 已移除 `python 2.7` 及其依赖的构建，无法再构建 Python2 包。
**Migration**: 源码通过 `py3-upgrade` 分支完成 Python2→3 迁移；运行依赖改为 `python >=3`。
