# Checklist

- [x] 合并后的源码是合法 Python3（无 `xrange`/`iteritems`/`print ` 语句残留，`python3 -m py_compile` 通过）
- [x] 7 个 genomerik-fixes 修复在合并后源码中保留（var_pos>=、str() 转换、filter_level==none、blastp sanity check、report 计数、process_loci global 等）
- [x] `tc_version` 为 1.0.4，`tc_date` 为 2026-08-14
- [x] v1.0.4 tag 已更新指向 Python3 代码，GitHub release 已更新
- [x] conda 配方 meta.yaml 中 version=1.0.4、source 指向用户 fork、sha256 正确、依赖为 python >=3
- [x] conda 包构建成功（产物存在且版本 1.0.4）
- [x] conda 包已上传到用户 anaconda 频道，`conda install gs-tama=1.0.4` 可解析
- [x] Docker 镜像构建成功，镜像内 `tama_collapse.py -v 1` 输出 tc_version_date_2026_08_14
- [x] Docker 镜像已推送 quay.io，且已清理安装缓存（镜像体积合理、无 conda/pip 缓存残留）
