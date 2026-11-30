# 安装指南

## 1. 准备 Python 环境

要求 Python 3.12 及以上版本，建议使用独立虚拟环境：

```bash
python3.12 -m venv .venv
source .venv/bin/activate
```

## 2. 安装依赖

```bash
pip install -r requirements.txt
```

运行测试还需开发依赖 `pytest`、`httpx`（`pip install pytest httpx`）。

## 3. 启动服务

在项目根目录运行：

```bash
uvicorn main:app --host 0.0.0.0 --port 8000
```

启动后访问 http://127.0.0.1:8000 查看应用。
