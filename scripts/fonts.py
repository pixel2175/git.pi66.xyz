import re, shutil, os

FS = "node_modules/@fontsource"
OUT = "src/static/fonts"
os.makedirs(OUT, exist_ok=True)

css = []

def take(pkg, css_file, keep):
    src = open(f"{FS}/{pkg}/{css_file}", encoding="utf-8").read()
    for block in re.findall(r"/\*.*?\*/\s*@font-face\s*\{.*?\}", src, re.S):
        name = re.search(r"/\*\s*(.*?)\s*\*/", block).group(1)
        if not keep(name):
            continue
        f = re.search(r"url\(\./files/([^)]+\.woff2)\)", block).group(1)
        shutil.copy(f"{FS}/{pkg}/files/{f}", f"{OUT}/{f}")
        block = re.sub(r"src:.*?;", f"src: url(fonts/{f}) format('woff2');", block, flags=re.S)
        css.append(block)

take("dela-gothic-one", "index.css", lambda n: n.endswith("-latin-400-normal"))
for w in ("500", "700"):
    take("zen-maru-gothic", f"{w}.css", lambda n: n.endswith(f"-latin-{w}-normal"))

open("src/static/fonts.css", "w").write("\n".join(css) + "\n")
print("fonts:", len(css) - 1, "faces")
