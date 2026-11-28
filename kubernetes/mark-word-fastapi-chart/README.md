# mark-word-fastapi-chart

## 发布（改镜像 tag）

CI 不再自动回写 values.yaml，发布时手动改 `image.tag`：

```bash
scripts/bump-image-tag.sh --dry-run      # 预览 diff，不落盘
scripts/bump-image-tag.sh --commit       # tag 改成 HEAD 全 sha 并提交
scripts/bump-image-tag.sh --tag latest   # 指定 tag（sha 或 latest）
```

已是目标值时输出 `already at <tag>`，不产生提交。
