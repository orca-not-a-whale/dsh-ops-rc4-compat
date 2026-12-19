# 安全说明（SECURITY）

## 不收集，也不接收任何凭据

- 本仓库的脚本**不需要** API key、token、账号密码，也不会保存或上传它们。
- **请不要**在 issue / PR / 评论里贴任何密钥、token、账号密码或带签名的 URL。
  万一贴了：立刻删掉，并去对应平台**吊销/轮换**（GitHub PAT、DeepSeek API key、QQ 开放平台 secret…）。

## 下载与校验

- `install.ps1` / `install.sh` 只从 **T-Auto/dsh-ops 的 GitHub Release（v0.5.9）** 下载固定文件名
  `dsh-ops-0.5.9.tgz`，下完**必须通过 SHA256 校验**才会继续；不符就中止并提示删掉重下：

  ```
  19c8c13585387edc26cfa45d905d8e173210024ed8b9a8a7f4e1752ccd83e7cb  dsh-ops-0.5.9.tgz
  ```

- 脚本是纯文本的 `.ps1` / `.sh`（各约 100 行），**先看过再跑**。
  不放心可以手动：从 Release 下 tarball → 自己校验 → `dsh plugin --profile desktop add <tgz>`。
- 除了下载 tarball、调用本机 DSH CLI 之外，脚本不访问其它地址；
  tarball 只放在 `~/.dsh/dsh-ops-vendor/`，不动系统目录。
- 支持 `-DryRun`（Windows）/ `DRY_RUN=1`（*nix）：只下载+校验，不安装。
- 介意 GitHub 访问的话可以用 `-Mirror https://gh-proxy.com/` 之类的镜像——**镜像只影响下载地址，SHA256 校验照做**。

## 范围与免责

- 这是社区临时**绕路**，**非官方**，与 T-Auto/dsh-ops 及其作者**无隶属关系**；MIT 许可。
- 等 npm 上 `dsh-ops` 出 0.5.9 之后本仓库就没用了，请走官方渠道。
- 如果上游/任何人认为内容不妥，请开 issue 或联系作者（GitHub: @orca-not-a-whale），我们会处理/下架。

## 报告问题

- 普通问题直接开 issue。
- 涉及安全漏洞：**不要**公开贴细节，先私信作者（@orca-not-a-whale）。
