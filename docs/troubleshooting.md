# 排障手册

## 找不到 venv

`.venv` 是项目本地虚拟环境，需在项目根目录创建：

```bash
python3.12 -m venv .venv
source .venv/bin/activate
```

创建后用 `.venv/bin/python -V` 验证；报 `command not found` 说明 Python 3.12 未安装或不在 PATH 中。

## 依赖装不上

1. 先升级 pip：`python -m pip install --upgrade pip`。
2. 网络慢或超时，换国内镜像：`pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple`。
3. `thulac` 装不上时，确认 Python 版本为 3.12+。

## 输出乱码

1. 上传的 `.txt` 必须是 UTF-8 编码，否则会出现乱码或被拒（提示「文件不是有效的 UTF-8 编码」）。
2. 导出 PDF 使用 Helvetica 字体，不支持中文，中文会显示为乱码或空白。
3. 粘贴文本乱码时，确认源文件为 UTF-8，避免从 GBK 编码文档直接复制。
