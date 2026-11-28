import thulac

# 初始化 THULAC 分词工具
thu = thulac.thulac()


def process_text(text: str) -> str:
    """处理文本并为每种词性添加 CSS 类，同时保留段落换行"""
    words = thu.cut(text)
    colored_text = ""

    for word, tag in words:
        if tag:  # 确保 tag 不为空
            colored_text += f"<span class='word {tag[0]}'>{word}</span>"
        else:
            colored_text += word  # 没有词性时直接添加词语

    # 替换换行符为 <br>
    return colored_text.replace("\n", "<br>")
