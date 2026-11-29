# 使用指南

以下命令默认服务已在本地启动（`uvicorn main:app --port 8000`）。

## 1. 转换单个文件

上传一个 `.txt` 文件进行词性标注，返回标注后的 HTML 结果页：

```bash
curl -X POST -F "file=@input.txt" http://127.0.0.1:8000/process
```

## 2. 批量转换

循环上传目录下多个 `.txt` 文件，每个输出为同名 `.html`：

```bash
for f in *.txt; do
  curl -s -X POST -F "file=@$f" http://127.0.0.1:8000/process -o "${f%.txt}.html"
done
```

## 3. 查看版本

```bash
curl http://127.0.0.1:8000/version
```

返回示例：`{"version": "0.0.0"}`。
