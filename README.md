# DevOps 实践课 · 学生版实验讲义

![Python CI](https://github.com/hskwhrbs/demo-ci/actions/workflows/ci.yml/badge.svg)
![Hello CI](https://github.com/hskwhrbs/demo-ci/actions/workflows/hello.yml/badge.svg)

> 目标：一节课跑通 **提交代码 → 自动测试 → 质量门禁**。
> 课前你只需要：一个 GitHub 账号、装好 Git、装好 Python 3.10+。

---

## 0. 一分钟看懂：CI/CD 到底在干什么

以前写完代码要自己做三件事：登录服务器、拉代码、手动跑测试。
CI（持续集成）就是把这三件事写成一份 YAML 文件，**只要你 push 代码，GitHub 的云端电脑就自动帮你跑一遍**，结果直接显示在仓库页面上。

GitHub Actions 的 5 个核心词（只要记住对应关系，不用背）：

| 关键词 | 一句话解释 |
|---|---|
| Event（事件） | 什么时候触发，比如 `push`、`pull_request`、手动点按钮 |
| Workflow（工作流） | 放在 `.github/workflows/*.yml` 里的自动化流程 |
| Job（任务） | 一组步骤，默认多个 Job 并行跑 |
| Step（步骤） | Job 里的一条命令，或者一个现成的 Action |
| Runner（运行器） | GitHub 免费提供的云端 Ubuntu 虚拟机，不用自己搭服务器 |

YAML 里最常出现的 6 个字段：

| 字段 | 含义 |
|---|---|
| `on` | 什么时候自动执行 |
| `runs-on` | 在哪台机器上执行 |
| `uses` | 复用社区写好的 Action（例如 `actions/checkout@v4`） |
| `run` | 执行一条 shell 命令 |
| `needs` | 阶段依赖，前一个 Job 成功才跑下一个 |
| `secrets` | 安全存放密码/密钥，不能写在 YAML 明文里 |

---

## 1. 课前准备（5 分钟）

1. 注册 GitHub 账号：<https://github.com/signup>
2. 安装 Git：<https://git-scm.com/download/win>（一路下一步即可）
3. 安装 Python 3.10 以上版本：<https://www.python.org/downloads/>（安装时勾选 **Add Python to PATH**）
4. 验证安装，打开 PowerShell 输入：

```powershell
git --version
python --version
```

两条都有版本号输出即可。

> 国内网络不稳定时，可对照使用 Gitee Go / GitLab CI，但概念完全一致，主线仍建议按 GitHub Actions 学。

---

## 2. 项目结构（教师已提供模板，直接用）

```
demo-ci/
├── .github/
│   └── workflows/
│       ├── hello.yml          ← 第一步：Hello World
│       └── ci.yml             ← 第二步：真正的 CI
├── src/
│   └── app.py                 ← 被测试的业务代码
├── tests/
│   └── test_app.py            ← 测试代码
├── requirements.txt           ← 依赖清单
├── pytest.ini                 ← pytest 配置（关键，见第 4 节踩坑记录）
└── README.md                  ← 本讲义
```

---

## 3. 第一步：Hello World（10 分钟）

先不碰项目代码，只验证流水线能不能跑起来。

**文件：`.github/workflows/hello.yml`**

```yaml
name: Hello CI

on:
  push:
    branches: [main]
  workflow_dispatch:   # 允许在网页上手动点按钮触发

jobs:
  hello:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
      - name: Show info
        run: |
          echo "Hello, ${{ github.actor }}"
          ls -la
          uname -a
```

执行（在项目根目录打开 PowerShell）：

```powershell
git init
git add .
git commit -m "add first workflow"
git branch -M main
git remote add origin https://github.com/<你的用户名>/demo-ci.git
git push -u origin main
```

> 第一次 push 会弹出 GitHub 登录窗口，用浏览器登录授权即可。

然后打开仓库页面 → 点击 **Actions** 标签页 → 点开最新的那条运行记录 → 点开 `hello` 这个 Job → 看日志。

**重点观察 4 件事：**

- 左上角显示的触发事件是什么（push / workflow_dispatch）
- 哪一步是绿色的、哪一步是红色的
- `uname -a` 输出的是 Linux，证明这是一台全新的云端机器
- 把 YAML 缩进故意改错再 push，看看报什么错

**Workflow 不运行的 4 个常见原因：**

1. 文件不在 `.github/workflows/` 目录下
2. 文件后缀不是 `.yml` 或 `.yaml`
3. 默认分支不是 `main`（有些老仓库默认是 `master`）
4. 仓库 Settings 里没有开启 Actions

---

## 4. 第二步：真正的 CI（20 分钟）

**文件：`src/app.py`**

```python
def add(a, b):
    return a + b


def divide(a, b):
    if b == 0:
        raise ValueError("除数不能为 0")
    return a / b
```

**文件：`tests/test_app.py`**

```python
import pytest

from src.app import add, divide


def test_add():
    assert add(2, 3) == 5


def test_add_negative():
    assert add(-1, -2) == -3


def test_divide():
    assert divide(10, 2) == 5


def test_divide_by_zero():
    with pytest.raises(ValueError):
        divide(1, 0)
```

**文件：`requirements.txt`**

```
pytest
```

**文件：`.github/workflows/ci.yml`**

```yaml
name: Python CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: 拉取代码
        uses: actions/checkout@v4
      - name: 设置 Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - name: 安装依赖
        run: |
          python -m pip install --upgrade pip
          pip install -r requirements.txt
      - name: 运行测试
        run: pytest -v
```

**文件：`pytest.ini`（必须加，否则 CI 会失败）**

```ini
[pytest]
pythonpath = .
testpaths = tests
```

**先在本地跑一遍，确认测试本身没问题：**

```powershell
python -m pip install -r requirements.txt
python -m pytest -v
```

看到 `4 passed` 就说明本地 OK。

> **⚠️ 真实踩坑记录（务必讲）**
> `python -m pytest` 会把当前目录加进 `sys.path`，而 CI 里写的裸命令 `pytest -v` **不会**。
> 于是本地全绿、云端一上去就报 `ModuleNotFoundError: No module named 'src'`。
> 解决办法就是上面那个 `pytest.ini`，用 `pythonpath = .` 显式声明搜索路径。
> 这是学生第一次做 CI 时最常见的「本地能跑、云端报错」现象，正好用来讲环境一致性。

**然后提交：**

```powershell
git add .
git commit -m "add python ci"
git push
```

回到 Actions 页面，这次会看到两条流水线：`Hello CI` 和 `Python CI`。

**课堂必须演示的两个现象：**

1. **绿色通过**：正常提交，测试全绿。
2. **红色失败**：故意把 `test_add` 改成 `assert add(2, 3) == 6`，再 commit + push，流水线立刻变红。
3. **恢复绿色**：改回 `== 5`，再次 push，流水线恢复绿色。

这就是持续集成：**每次变更都自动验证，而不是等到最后集中测试。**

---

## 5. 第三步：质量门禁（PR 必须通过才能合并）

现在 `ci.yml` 已经监听 `pull_request` 事件了，只要仓库做一次设置即可：

1. 仓库页面 → **Settings** → **Branches** → **Add branch ruleset**（或 Add rule）
2. Branch name pattern 填 `main`
3. 勾选 **Require a pull request before merging**
4. 勾选 **Require status checks to pass before merging**，然后选择 `test` 这个检查项
5. 点击 **Create** / **Save changes**

之后任何人想改 `main`，都必须：开一个分支 → 提 PR → 等测试通过 → 才能合并。测试红了，合并按钮就是灰色的。

---

## 6. 进阶（选讲）

### 6.1 多 Job 与依赖

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: pip install pytest && pytest
  build:
    needs: test          # test 成功才会执行 build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: echo "打包阶段，只有 test 成功才执行"
```

### 6.2 矩阵测试（一次测多个 Python 版本）

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python: ["3.10", "3.11", "3.12"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python }}
      - run: pip install -r requirements.txt && pytest -v
```

### 6.3 状态徽章

在 README 顶部加一行，就能显示流水线状态：

```markdown
![CI](https://github.com/<你的用户名>/demo-ci/actions/workflows/ci.yml/badge.svg)
```

---

## 7. 避坑提醒

- 公开仓库的 Actions 分钟数基本免费；私有仓库有月度分钟限制。
- 不要一上来就讲 K8s、云厂商部署，先把「提交 → 测试 → 通过」跑通。
- 国内网络可能导致 `actions/checkout` 或依赖下载很慢，可提前准备好离线包或镜像源。
- YAML 对缩进极其敏感，**只能用空格，不能用 Tab**，同一层级必须对齐。
- 本地可用 `act` 工具初步调试，但课堂不建议作为主线。

---

## 8. 课堂任务（分三级）

| 等级 | 任务 | 验收标准 |
|---|---|---|
| 基础 | 跑通 Hello World | Actions 页面出现绿色勾 |
| 核心 | 给 Python 项目自动跑测试 | `pytest -v` 在云端显示 4 passed |
| 拓展 | 加 PR 触发、`needs`、失败演示、状态徽章 | 失败时流水线变红，PR 无法合并 |

**作业要求：**

1. 截图成功与失败的 Actions 页面各一张
2. 用自己的话解释：为什么测试失败会阻止合并？
3. 画出 `push → runner → test → result` 的流程图

---

## 9. 自测题（做完实验再答）

1. `on` 字段的作用是什么？
2. `needs` 写在哪个 Job 上？它依赖的是谁？
3. 为什么密钥不能直接写在 YAML 里？应该放在哪里？
4. YAML 里能用 Tab 缩进吗？
5. `runs-on: ubuntu-latest` 意味着代码在哪里执行？

<details>
<summary>参考答案</summary>

1. 定义触发事件，比如 push、pull_request 或手动触发。
2. 写在**后面的** Job 上，依赖的是**前面的** Job。
3. YAML 是明文提交到仓库的，任何人都能看到；应放在 Settings → Secrets and variables → Actions。
4. 不能，只能用空格。
5. 在 GitHub 提供的云端 Ubuntu 虚拟机（Runner）上执行，不是你自己的电脑。
</details>
