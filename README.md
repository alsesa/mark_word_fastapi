# WordMark: 词性标注工具

WordMark 是一个基于 FastAPI 和 THULAC 的词性标注工具。用户可以通过上传文件或粘贴文本来对中文内容进行词性标注，并以不同颜色标记名词、动词、形容词、副词等。

---

## 功能特性

- **词性标注**：支持中文文本的词性标注，采用不同颜色区分名词、动词、形容词和副词。
- **文件上传**：支持 `.txt` 文件上传进行标注。
- **文本粘贴**：直接粘贴文本处理，无需额外准备文件。
- **结果展示**：标注结果以直观、可视化的方式展示。
- **格式导出**：支持导出为 HTML、PDF、RTF 文件。

---

## 项目目录结构

```
project/
├── main.py                # FastAPI 项目入口
├── Dockerfile            # Docker 配置文件
├── requirements.txt      # Python 包依赖文件
├── templates/            # HTML 模板文件夹
│   ├── index.html        # 上传文件和粘贴文本页面
│   ├── result.html       # 标注结果展示页面
└── README.md             # 项目说明文档
```

---

## 环境要求

- Python 3.12+
- Docker（可选）

---

## 快速开始

### 1. 克隆项目
```bash
git clone <repository-url>
cd project
```

### 2. 安装依赖
确保您已安装 Python，运行以下命令安装依赖：
```bash
pip install -r requirements.txt
```

### 3. 启动服务
运行以下命令启动 FastAPI 应用：
```bash
uvicorn app:app --host 0.0.0.0 --port 8000
```

服务启动后，访问 [http://127.0.0.1:8000](http://127.0.0.1:8000) 查看应用。

---

## 使用 Docker 部署

### 1. 构建镜像
在项目根目录运行以下命令构建 Docker 镜像：
```bash
docker build -t wordmark-app .
```

### 2. 运行容器
运行以下命令启动容器：
```bash
docker run -d -p 8000:8000 --name wordmark-app wordmark-app
```

服务启动后，访问服务器的 IP 地址或 `http://127.0.0.1:8000`。

---

## 版本信息（`/version`）

服务提供 `GET /version` 端点，用于查询当前部署的版本号，常用于确认发布/滚动更新后实际运行的是哪个版本。

### 请求与返回

```bash
curl http://127.0.0.1:8000/version
```

返回示例：

```json
{"version": "1.2.3"}
```

### 版本号来源：`APP_VERSION`

版本号由环境变量 `APP_VERSION` 决定：

- 设置了 `APP_VERSION`：返回其值（原样透传，不做格式校验）。
- 未设置 `APP_VERSION`：缺省返回 `0.0.0`。

本地启动时可以通过环境变量指定版本：

```bash
APP_VERSION=1.2.3 uvicorn main:app --host 0.0.0.0 --port 8000
```

使用 Docker 运行时通过 `-e` 传入：

```bash
docker run -d -p 8000:8000 -e APP_VERSION=1.2.3 --name wordmark-app wordmark-app
```

---

## 健康检查与错误码

### `GET /healthz`

用于存活/就绪探针（liveness/readiness）。该端点不加载词性标注模型、不依赖外部服务，仅表示进程能够正常处理 HTTP 请求；探针请求不会出现在 OpenAPI 文档中。

```bash
curl http://127.0.0.1:8000/healthz
```

返回示例（HTTP 200）：

```json
{"status": "ok"}
```

### `POST /process` 的 400 返回

`POST /process` 在以下情况返回 **400**，此时响应体是渲染后的 `error.html` 页面（不是 JSON），页面中会给出对应提示：

| 情况 | 说明 | 页面提示 |
| --- | --- | --- |
| 上传的是空文件 | 文件内容为零字节 | `文件为空` |
| 上传的文件不是 UTF-8 | 文件按严格 UTF-8 解码失败（不会静默丢弃坏字节） | `文件不是有效的 UTF-8 编码` |
| 既没有文件也没有文本 | 请求中缺少 `file` 和 `text` | `未提供文件或文本` |

复现空文件 400 的示例：

```bash
curl -i -X POST -F "file=@empty.txt" http://127.0.0.1:8000/process
```

正常请求（HTTP 200）示例：

```bash
curl -X POST -F "text=这是一个测试文本" http://127.0.0.1:8000/process
```

---

## 项目功能

### 首页
用户可以选择以下方式提交内容：
1. **上传文件**：支持 `.txt` 文件。
2. **粘贴文本**：直接粘贴中文文本内容。

### 标注结果
提交成功后，页面会显示词性标注结果，并以不同颜色高亮标记词性：
- **红色**：名词
- **蓝色**：动词
- **绿色**：形容词
- **橙色**：副词

### 导出结果-开发中
标注结果支持导出为以下格式：
- HTML
- PDF
- RTF

---

## 开发与测试

### 本地开发
1. 安装 Python 环境。
2. 修改 `app.py` 调整后端逻辑。
3. 运行 `uvicorn` 查看效果。

### 测试
- 使用 Postman 或 cURL 测试 `/process` 接口：
  ```bash
  curl -X POST -F "text=这是一个测试文本" http://127.0.0.1:8000/process
  ```

---

## 贡献

欢迎贡献代码！请确保遵循以下步骤：
1. Fork 本仓库。
2. 创建分支：`git checkout -b feature/your-feature-name`
3. 提交更改：`git commit -m "添加新功能"`
4. 推送分支：`git push origin feature/your-feature-name`
5. 提交 Pull Request。

---

## 问题与反馈

如果在使用过程中遇到问题，请通过 [Issues](https://github.com/your-repo/issues) 提交反馈。

---

## 常见问题

- **为什么 pytest 找不到 venv？**：项目使用本地 `.venv` 虚拟环境，需先在项目根目录创建并安装依赖（`python3.12 -m venv .venv`，再 `pip install -r requirements.txt`，开发依赖含 `pytest`/`httpx`），然后通过 `.venv/bin/pytest -q` 运行；若报 `No module named pytest`，说明 dev 依赖没有装进该虚拟环境。
- **`/version` 返回 404 怎么办？**：该端点定义在 `main.py`（`GET /version`），确认运行的是最新代码且启动命令指向 `main:app`（而非旧版入口）；容器部署需重新构建/拉取镜像后重启。
- **上传超过大小限制怎么处理？**：应用本身未设置上传大小上限；若出现 `413 Request Entity Too Large`，通常是前置代理/网关（如 nginx 的 `client_max_body_size`）限制，调大对应配置即可。

---

## 许可证

本项目使用 [MIT 许可证](LICENSE)。详见 LICENSE 文件。

欢迎提交 issue 与 PR。
