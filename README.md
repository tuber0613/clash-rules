# clash-rules

基于 **Mihomo (Clash Meta)** 内核的通用分流规则与覆写模板仓库，采用 **「DNS 防污染分流 + `blackmatrix7/ios_rule_script` 增强白名单」** 架构。

> 本仓库仅包含脱敏后的分流规则与覆写脚本，不含任何代理节点、订阅链接或密钥信息。

---

## 核心特性

1. **DNS 防污染分流**
   - 国内已知域名（`geosite:cn,private,apple-cn`、`bm7_ChinaMax_Domain` 11 万+ 国内域名、`.cn`、Apple / Microsoft / Bilibili）走 **阿里 / 腾讯 DoH**，确保国内 CDN 速度最快。
   - 未知域名通过代理走 **`1.1.1.1` / `8.8.8.8` DoH**，获取无污染真实 IP，彻底免疫 GFW 将海外网站污染为国内假 IP 导致的 `GEOIP,CN` 误判。
2. **精细化增强白名单（防误耗流量 + 冷门海外站自动触发代理）**
   - **高优直连**：局域网、国内常见服务、PT、下载工具、`SteamCN`、`Bilibili`、自定义国内视频 CDN（`rules/direct_custom.yaml`）。
   - **大厂防误伤**：`Apple`、`Microsoft` 位于 `Proxy` 规则集之前且默认 `DIRECT`，防止 iCloud / 系统更新 / OneDrive 消耗代理流量；`Copilot` / `Bing` 独立前置走 AI 组。
   - **AI / 流媒体 / 开发 & NAS 刮削**：覆盖 OpenAI、Claude、Gemini、Grok、Perplexity、Cursor、GitHub、Docker / GHCR / HuggingFace、TMDB / TVDB / IMDB / OpenSubtitles / MoviePilot 及主流流媒体。
   - **兜底与模式一键切换**：`ChinaMax_Domain` + `GEOSITE,cn` + `GEOIP,CN` 拦截国内流量，其余非大陆真实 IP 走 `Final`（默认代理）。在面板中将 `Final` 切为 `DIRECT` 即可秒切纯黑名单模式。
3. **跨订阅自适应**
   - `override.js` 会自动识别不同机场的策略组名称（如 `Proxies` / `节点选择` / `OpenAI` / `AI` / `Final` / `漏网之鱼` 等），无需手动改名即可通用。

---

## 仓库结构

| 文件 | 用途 |
| :--- | :--- |
| `override.js` | **推荐**：Clash Verge Rev / Mihomo Party / FlClash 通用全局扩展脚本（自适应任意机场策略组） |
| `override.yaml` | YAML 合并覆写模板（适合纯 YAML 覆写客户端） |
| `openclash/openclash_custom_overwrite.sh` | OpenWrt OpenClash 软路由覆写脚本 |
| `rules/direct_custom.yaml` | 个人高优直连规则集（如海外 IP 国内影视 CDN） |
| `rules/ai_extra.yaml` | 补充现代 AI 服务规则集 |
| `rules/gemini_extra.yaml` | 补充 Google AI Studio / Gemini 规则集 |
| `rules/nas_dev_extra.yaml` | 容器镜像源、NAS 媒体刮削与公共海外 DNS 规则集 |

---

## 各客户端快速接入

> 优先推荐使用 **jsDelivr 加速链接**（国内直连稳定），备用为 GitHub Raw 链接。

### 1. Mihomo Party / Clash Verge Rev / FlClash（最推荐）

使用全局覆写脚本（JavaScript），自动适配任意机场订阅：

- **jsDelivr 链接**：
  ```text
  https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/override.js
  ```
- **GitHub Raw 链接**：
  ```text
  https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js
  ```

**操作步骤**：
- **Mihomo Party**：侧边栏「覆写」→「导入远程覆写」→ 粘贴上方链接 → 在订阅或全局启用。
- **Clash Verge Rev**：侧边栏「订阅」→ 新建「Script」类型或启用「全局扩展脚本」→ 粘贴/导入上方脚本内容并应用。

### 2. 纯 YAML 覆写模板

- **jsDelivr 链接**：
  ```text
  https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/override.yaml
  ```
- **GitHub Raw 链接**：
  ```text
  https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.yaml
  ```

### 3. 单独拉取个人规则集（任意 Clash / Stash 客户端）

在配置的 `rule-providers` 中引用即可（每 24h 自动同步）：

```yaml
rule-providers:
  my_DirectCustom:
    type: http
    behavior: classical
    url: https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules/direct_custom.yaml
    path: ./ruleset/my_DirectCustom.yaml
    interval: 86400
  my_AIExtra:
    type: http
    behavior: classical
    url: https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules/ai_extra.yaml
    path: ./ruleset/my_AIExtra.yaml
    interval: 86400
  my_GeminiExtra:
    type: http
    behavior: classical
    url: https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules/gemini_extra.yaml
    path: ./ruleset/my_GeminiExtra.yaml
    interval: 86400
  my_NasDevExtra:
    type: http
    behavior: classical
    url: https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules/nas_dev_extra.yaml
    path: ./ruleset/my_NasDevExtra.yaml
    interval: 86400
```

### 4. OpenWrt OpenClash 软路由

在 OpenWrt 终端执行以下命令拉取覆写脚本并重启 OpenClash：

```sh
curl -fsSL https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/openclash/openclash_custom_overwrite.sh \
  -o /etc/openclash/custom/openclash_custom_overwrite.sh
chmod +x /etc/openclash/custom/openclash_custom_overwrite.sh
/etc/init.d/openclash restart
```

---

## 日常维护

- **多端同步增补规则**：直接修改本仓库 `rules/` 下对应的 YAML 文件并提交，所有接入本仓库的 Clash 客户端将在 24 小时内自动同步（也可在面板的 `Rules` 页点击刷新立即生效）。
- **致谢**：上游主规则集来自 [blackmatrix7/ios_rule_script](https://github.com/blackmatrix7/ios_rule_script)。
