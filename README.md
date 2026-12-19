# dsh-ops · DSH 0.3.0-rc.4 兼容补丁（装 0.5.9）

> 🇨🇳 国人开发 · 中文项目 · Made in China · 梵 & 聪
>
> 🚧 持续更新中 —— 不是最终版。

**一句话**：DSH `0.3.0-rc.4` 上 `dsh-ops@latest` 还是 `0.5.8`（被 `engines.dsh` 白名单拒绝）；
上游已在 **GitHub Release 发了 0.5.9** 支持 rc.4，但 npm 还没同步。
这个仓库给你**一键**从 Release 装 0.5.9。

> **EN**: On DSH 0.3.0-rc.4, `dsh-ops@latest` (0.5.8) is rejected by its `engines.dsh` allowlist.
> Upstream shipped **v0.5.9** on the GitHub Release (which accepts rc.4), but npm's `latest` is still 0.5.8.
> This repo installs the 0.5.9 release tarball via the official DSH CLI, with SHA256 verification.
> Run `install.ps1` (Windows) or `install.sh` (macOS/Linux).

## 为什么会装不上

DSH 0.3.0-rc.4 的插件管理器按 `engines.dsh` 检查兼容性：

```
dsh-ops@0.5.8  requirements: 0.3.0-alpha.1 || 0.3.0-rc.1 || 0.3.0-rc.2   ← 不含 rc.4
→ incompatible-version, enabled: false
```

而 **v0.5.9**（GitHub Release，2026-12-17）已经把范围改成：

```
engines.dsh = >=0.2.3-0 <0.3.0-0 || >=0.3.0-0 <0.3.1-0    ← 含 0.3.0-rc.4
```

可 npm 的 `latest` 还是 `0.5.8`（`npm view dsh-ops version` → `0.5.8`）→ 插件市场 / `npx dsh-ops@latest`
按默认入口装到的还是旧版。
（上游 issue：[T-Auto/dsh-ops#1272](https://github.com/T-Auto/dsh-ops/issues/1272)）

## 一键

**Windows（PowerShell）**

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 国内下载慢，走镜像：
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Mirror https://gh-proxy.com/

# 只下载 + 校验，不安装：
powershell -ExecutionPolicy Bypass -File .\install.ps1 -DryRun
```

**macOS / Linux**

```bash
bash install.sh
```

脚本做的事：

1. 找 DSH 自带 CLI（`%LOCALAPPDATA%\Programs\DeepSeek Harness\resources\runtime\cli\bin\dsh.cmd`，或 `-DshCli`）
2. 下载 `dsh-ops-0.5.9.tgz`（GitHub Release v0.5.9）到 `~/.dsh/dsh-ops-vendor/`
3. 校验 SHA256（**写死在脚本里**）：`19c8c13585387edc26cfa45d905d8e173210024ed8b9a8a7f4e1752ccd83e7cb`；不符 → 删掉坏文件并中止
4. `dsh plugin --profile desktop add <tgz>`（先卸旧版，如果装过 0.5.8）
5. 打印 `why dsh-ops`，提醒**重启 DeepSeek Harness**

**参数 / 环境变量**

| PowerShell | bash | 作用 |
|---|---|---|
| `-Mirror <前缀>` | `MIRROR=<前缀>` | 下载走镜像（如 `https://gh-proxy.com/`），SHA 校验照做 |
| `-File <tgz>` | `FILE=<tgz>` | 用已经下好的 tarball，不走网络 |
| `-DshCli <路径>` | `DSH_CLI=<路径>` | 手动指定 dsh CLI |
| `-Profile <名>` | `PROFILE=<名>` | 目标 profile（默认 `desktop`） |
| `-DryRun` | `DRY_RUN=1` | 只下载 + 校验，不安装 |

## 手动（不用脚本）

1. 下载 <https://github.com/T-Auto/dsh-ops/releases/download/v0.5.9/dsh-ops-0.5.9.tgz>
2. 校验：`certutil -hashfile dsh-ops-0.5.9.tgz SHA256` → 应为 `19c8c135…ccd83e7cb`
3. 装过 0.5.8 先卸：`"<桌面安装目录>\resources\runtime\cli\bin\dsh.cmd" plugin --profile desktop remove dsh-ops`
4. 装本地包：`"…\dsh.cmd" plugin --profile desktop add "C:\path\dsh-ops-0.5.9.tgz"`
5. **重启** DeepSeek Harness。

## 我们核对过的事实（2026-12-19）

- v0.5.9 的 `package.json`（tag `v0.5.9`）：
  `engines.dsh` 与 `peerDependencies["@deepseek-ai/dsh"]` 都是
  `>=0.2.3-0 <0.3.0-0 || >=0.3.0-0 <0.3.1-0` ✓
- Release 的 `SHA256SUMS`：`19c8c13585387edc26cfa45d905d8e173210024ed8b9a8a7f4e1752ccd83e7cb  dsh-ops-0.5.9.tgz`
- issue #1272 的报告人实测：官方 CLI 装这个 release tarball 后，`node_modules/dsh-ops/package.json` = 0.5.9，
  bundle 已启用，`ops_bash` 可调用 ✓
- 小注：`engines.node` 还写着 `^24.22.3 || >=26.13.1`，但报告人 Node `24.22.1` 也装成功了（`engines.node` 没卡）

## 什么时候不再需要它

等 npm 上 `dsh-ops` 出 `0.5.9`（`npm view dsh-ops version` 不再是 0.5.8）之后，
按官方 README 正常装就行。**本仓库只是临时绕路。**

## 链接

- 上游：<https://github.com/T-Auto/dsh-ops>
- Release v0.5.9：<https://github.com/T-Auto/dsh-ops/releases/tag/v0.5.9>
- issue #1272：<https://github.com/T-Auto/dsh-ops/issues/1272>

## 安全

- 本仓库**不需要、不收集、不接收**任何 API key / token / 密码 —— 也请不要在 issue 里贴。
- 脚本只从官方 Release 下载固定文件，并**强制校验 SHA256** 才继续；不符就中止。
  先看过脚本再跑；不想跑脚本也可以手动三步。
- 非官方社区绕路，与 T-Auto/dsh-ops 无隶属关系；MIT。
  详见 [SECURITY.md](./SECURITY.md)。

## 许可

MIT（见 [LICENSE](./LICENSE)）。
