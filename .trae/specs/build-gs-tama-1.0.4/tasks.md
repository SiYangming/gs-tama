# Tasks

- [x] Task 1: 合并代码生成 Python3 版 1.0.4
  - [x] SubTask 1.1: 确认合并基准（master = v1.0.4 含 7 修复，py3-upgrade 为 Python3 迁移），记录冲突解决原则
  - [x] SubTask 1.2: 在 master 上合并 py3-upgrade 分支
  - [x] SubTask 1.3: 解决 13 处冲突（tama_collapse.py）：类别A(9处)保留 master 计数语句+吸收 py3 格式；类别B(冲突10空loci、冲突12 var_pos>=)保留 master 实质修复；类别C(冲突6、13)整体保留 master 代码
  - [x] SubTask 1.4: 验证源码为合法 Python3（grep 无 `xrange`/`iteritems`/`print ` 语句；`python3 -m py_compile` 关键文件通过）
  - [x] SubTask 1.5: 确认 `tc_version` 为 1.0.4，并将 `tc_date` 改为当前日期 2026-08-14

- [x] Task 2: 推送代码并更新 v1.0.4 tag 与 release
  - [x] SubTask 2.1: 提交合并结果到 master
  - [x] SubTask 2.2: 更新 `v1.0.4` tag 指向 Python3 代码（force-update，因原 tag 为 Python2）
  - [x] SubTask 2.3: 推送 master 与 tag 到 GitHub
  - [x] SubTask 2.4: 更新 GitHub release（v1.0.4）指向新代码

- [x] Task 3: 创建 conda 配方
  - [x] SubTask 3.1: 获取 bioconda 1.0.3 配方（meta.yaml + build.sh）
  - [x] SubTask 3.2: 修改 meta.yaml（version=1.0.4、source.url=用户 fork v1.0.4、python 2.7→python >=3）
  - [x] SubTask 3.3: 下载 v1.0.4 源码 tar.gz 并计算 sha256 填入 meta.yaml
  - [x] SubTask 3.4: 调整 build.sh（shebang 注入改为可移植 shell 写法，兼容 macOS/BSD 与 Linux）

- [x] Task 4: 构建 conda 包
  - [x] SubTask 4.1: 在 conda_build 环境用 conda-build 构建 noarch 包（CONDA_SOLVER=libmamba 解决虚拟包 bug）
  - [x] SubTask 4.2: 验证构建产物存在且版本为 1.0.4（gs-tama-1.0.4-0.conda，依赖 python >=3）

- [x] Task 5: 上传 conda 包到 anaconda 频道
  - [x] SubTask 5.1: 上传到 anaconda.org YangmingSi 频道（已存在，sha256 与本地一致）
  - [x] SubTask 5.2: 验证远端包可解析（依赖 python >=3，子目录 noarch）

- [x] Task 6: 创建最小化 Dockerfile
  - [x] SubTask 6.1: 选择精简基础镜像（quay.io/condaforge/miniforge3，因 Docker Hub 网络不可达）
  - [x] SubTask 6.2: 编写 Dockerfile，安装 gs-tama=1.0.4 并 `mamba clean -afy` 清理缓存
  - [x] SubTask 6.3: 合并 RUN 层、清理 pkgs/apt/pyc 缓存以最小化镜像

- [x] Task 7: 构建 Docker 镜像
  - [x] SubTask 7.1: docker build 生成 gs-tama:1.0.4 镜像（1.62GB）
  - [x] SubTask 7.2: 验证镜像内 `tama_collapse.py -v 1` 输出 tc_version_date_2026_08_14，依赖工具齐全

- [x] Task 8: 推送 Docker 镜像到 quay.io
  - [x] SubTask 8.1: 打 tag 为 quay.io/bioinfortools/gs-tama:1.0.4
  - [x] SubTask 8.2: docker push 到 quay.io（digest 返回成功）

# Task Dependencies
- [Task 2] 依赖 [Task 1]
- [Task 3] 依赖 [Task 2]（需要 v1.0.4 源码 URL 与 sha256）
- [Task 4] 依赖 [Task 3]
- [Task 5] 依赖 [Task 4]
- [Task 6] 依赖 [Task 5]（Docker 镜像安装需从频道拉取 conda 包）
- [Task 7] 依赖 [Task 6]
- [Task 8] 依赖 [Task 7]
