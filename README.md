# Tuber 分流规则

在 GitHub 维护一份规则，Mac、手机和 OpenWrt 各自从相同地址拉取。保留自己的节点订阅，在客户端选择**规则模式**。公开仓库不存放订阅链接、节点、密钥或个人设备配置。

**[在 iPhone 上安装 Stash 覆写](https://link.stash.ws/install-override/raw.githubusercontent.com/tuber0613/clash-rules/main/stash/Tuber.stoverride)** · [查看构建结果](https://github.com/tuber0613/clash-rules/actions/workflows/build.yml) · [编辑个人规则](rules/)

## 选一个入口

| 客户端 | 使用的文件 | 操作位置 |
| --- | --- | --- |
| [Clash Verge Rev](#verge) | [override.js](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js) | 订阅的扩展脚本或全局扩展脚本 |
| [Stash 5.1+](#stash) | [Tuber.stoverride](https://raw.githubusercontent.com/tuber0613/clash-rules/main/stash/Tuber.stoverride) | 远程覆写 |
| [OpenClash](#openclash) | [openclash_custom_overwrite.sh](https://raw.githubusercontent.com/tuber0613/clash-rules/main/openclash/openclash_custom_overwrite.sh) | 路由器自定义覆写脚本 |
| [Clash Party / Mihomo Party](#party) | [override.js](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js) | 远程 JS 覆写 |
| [FlClash](#flclash) | [override.js](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js) | 配置的脚本覆写 |
| [Mihomo / YAML 合并](#yaml) | [override.yaml](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.yaml) | 使用固定组名的配置 |

以上文件都需要配合已有订阅使用。启用后会替换原来的分流规则。先备份旧覆写，每个订阅只启用一种接入方式。旧版用户可继续使用原地址，已复制到本地的旧版脚本需替换一次，才能使用新的刷新间隔。

## 日常只改哪一处

| 需要什么 | 在 GitHub 编辑 | 目标策略 |
| --- | --- | --- |
| 直连域名、国内视频 CDN | [direct_custom.yaml](https://github.com/tuber0613/clash-rules/edit/main/rules/direct_custom.yaml) | DIRECT |
| ChatGPT、Claude、Cursor 等 | [ai_extra.yaml](https://github.com/tuber0613/clash-rules/edit/main/rules/ai_extra.yaml) | OpenAI |
| Gemini、AI Studio、Google AI API | [gemini_extra.yaml](https://github.com/tuber0613/clash-rules/edit/main/rules/gemini_extra.yaml) | Google |
| 强制走默认代理 | [proxy_override.yaml](rules/proxy_override.yaml) | Proxies |
| Meta 服务、美国金融 | [us_meta.yaml](rules/us_meta.yaml) · [us_finance.yaml](rules/us_finance.yaml) | US |
| TMDB 与部分 X 媒体域名 | [media_stdhk.yaml](rules/media_stdhk.yaml) | StandardHK，Stash 默认用 HK |
| Docker、模型下载、NAS 刮削及指定公共 DNS IP | [nas_dev_extra.yaml](https://github.com/tuber0613/clash-rules/edit/main/rules/nas_dev_extra.yaml) | Proxies |

例如给 AI 组增加一个域名，打开上表的 AI 文件，在原有 `payload:` 列表末尾追加一行，保留其他条目并提交到 `main`。

```yaml
  - DOMAIN-SUFFIX,example.org
```

把示例域名换成实际域名。仅匹配单个主机用 `DOMAIN,api.example.org`。规则集内不写策略组名。需要换组时，请检查更靠前的规则是否也匹配该域名。

| 改动 | 何时到设备 |
| --- | --- |
| 修改已有的 `rules/*.yaml` | 新版每 3600 秒检查一次。文件由客户端直接读取，提交后无需重装覆写 |
| blackmatrix7 上游更新 | 每 86400 秒检查一次 |
| 修改规则顺序、增减规则集、策略组或 DNS | Actions 生成新覆写。按下方客户端说明刷新覆写并重新应用配置 |
| 机场增加或删除节点 | 按客户端原有订阅或代理集更新周期刷新 |

间隔为客户端的检查周期。设备休眠、iOS 后台调度、网络和 jsDelivr 缓存会影响实际到达时间。订阅更新、覆写更新和规则集更新彼此独立。每台设备选中的节点保存在本机。

## 客户端配置

<a id="verge"></a>
### Clash Verge Rev · macOS / Windows / Linux

1. 导入机场订阅并确认节点可用。只想修改一条订阅时，在「订阅」页右键目标订阅，打开「扩展脚本」或「编辑脚本」。要对全部订阅生效，打开「全局扩展脚本」。二选一。
2. 打开 [JS 原文](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js)，复制**完整代码**到脚本编辑器，保存并重新应用订阅。不要把网址当作代码粘贴。已有脚本请先备份并合并，避免丢失本地定制。
3. 选择「规则」模式。在当前运行配置里搜索 `my_AIExtra`，确认 URL 指向本仓库、`interval` 为 `3600`。在代理页确认 OpenAI、Google 和默认代理组的选择。
4. 设备专属的进程规则、公司网络直连规则保留在本地。需要优先命中的规则可使用订阅的「编辑规则 → 前置规则」，应用后检查最终顺序，尤其要排在 `MATCH` 前。

**更新与恢复**　规则集自动更新。复制进编辑器的 JS 是本地副本，主脚本变化后重新复制并应用。要恢复，停用脚本或还原备份并重新应用订阅。若 DNS 与预期不同，检查客户端 DNS 覆写和其他扩展。

[官方扩展说明](https://www.clashverge.dev/guide/extend.html) · [前置规则](https://www.clashverge.dev/guide/rules.html)

<a id="stash"></a>
### Stash · iPhone / iPad / Mac

**沿用原订阅里的节点组和已选节点。** 这个版本只改规则和规则集，不创建新的策略组。订阅中的 OpenAI 原来选了 US，US 下面选了某个节点，更新后仍会沿这条路径走。若 OpenAI、Google 已选 Proxies，只需切换原来的 Proxies 即可一起切换。

1. 使用 Stash 5.1 或更新版本，先启用自己的订阅。**已经通过此地址安装的用户**，在覆写列表更新「Tuber 分流」并重新应用即可，无需重装。若之前导入的是本地文件，先停用旧版，再安装下面的远程版。
2. 首次安装时，用 Safari 打开 [一键安装远程覆写](https://link.stash.ws/install-override/raw.githubusercontent.com/tuber0613/clash-rules/main/stash/Tuber.stoverride)，确认并启用。若没有跳转，在 Stash 的「覆写」管理页添加远程覆写，粘贴下面的地址。

   ```text
   https://raw.githubusercontent.com/tuber0613/clash-rules/main/stash/Tuber.stoverride
   ```

3. **同名组无需设置**，直接启用并选择规则模式。若出现找不到策略组的提示，在「覆写 → Tuber 分流 → 参数」只改名称不同的项，再保存并应用。填原订阅的完整组名，包含空格、大小写和 emoji。缺少某个专用组时，可将对应参数设为已有的代理组名。
4. 连接后检查策略页。旧版的 `Tuber · Proxies` 等重复组应已消失。打开连接详情，确认实际出口，例如访问 Cursor 时查看是否命中原有 OpenAI 组。若仍看到重复组，检查是否同时启用了旧版本地覆写。

| 规则用途 | 默认引用的原订阅组 | 如何调整 |
| --- | --- | --- |
| 通用代理、AI、Google、流媒体 | Proxies、OpenAI、Google、Netflix 等同名组 | 直接在原来的组里选择已有地区组或节点 |
| Meta 和美国金融 | US | 复用 US 已选的节点 |
| StandardHK 对应的媒体域名 | HK | 若有专用组，在参数中把 StandardHK 改为该组名 |
| 兜底 | Final | 沿用原来的选择，包括 DIRECT |

**更新与恢复**　个人规则集自动刷新。主覆写更新后重新应用，Stash 会保留仍然适用的自定义参数。停用覆写即可恢复原规则。远程地址不通时，可下载 [覆写文件](stash/Tuber.stoverride) 后用 Stash 打开，本地副本需要手动替换。

**适用范围**　需要带策略组的订阅。原订阅决定各组可以选择的成员，`include-all` 不会自动列出其他策略组。覆写使用 `rules: #!replace`，保留原 DNS，且不导入桌面进程规则。此前只在旧版 `Tuber ·` 组中设置的选择不会迁移到原组。

[官方覆写说明](https://stash.wiki/configuration/override) · [策略组](https://stash.wiki/proxy-protocols/proxy-groups) · [规则集](https://stash.wiki/rules/rule-set) · [安装链接](https://stash.wiki/faq/url-schema)

<a id="openclash"></a>
### OpenClash · OpenWrt / Docker OpenWrt

在运行 OpenClash 的 OpenWrt 系统内执行。容器部署时先进入容器。确认已有可用订阅、Ruby、YAML 和 curl，并在本地网络操作。重启会短暂中断代理。若原脚本包含自定义逻辑，请先合并。

先下载并检查脚本，确认内容后再安装。

```sh
curl -fLsS https://raw.githubusercontent.com/tuber0613/clash-rules/main/openclash/openclash_custom_overwrite.sh -o /tmp/tuber-openclash.sh &&
  sh -n /tmp/tuber-openclash.sh && cat /tmp/tuber-openclash.sh
```

```sh
(
  set -eu
  ruby -ryaml -e 'puts RUBY_VERSION'
  src=/tmp/tuber-openclash.sh
  dst=/etc/openclash/custom/openclash_custom_overwrite.sh
  test -s "$src"
  sh -n "$src"
  if [ -f "$dst" ]; then
    backup="$dst.bak.$(date +%Y%m%d-%H%M%S)"
    cp -p "$dst" "$backup"
    echo "原脚本已备份到 $backup"
  fi
  cp "$src" "$dst.new"
  chmod 755 "$dst.new"
  mv "$dst.new" "$dst"
  /etc/init.d/openclash restart
)
```

- 在 OpenClash 日志中检查 `Tuber: rules applied`，并在面板的规则集页面检查下载状态。该脚本由 OpenClash 启动流程传入临时配置文件路径。
- 保留 WebUI 的两份本地规则列表。`openclash_custom_rules.list` 放最前，`openclash_custom_rules_2.list` 放在最后的 `MATCH` 前。两份列表都应使用 `rules:`，不要再添加兜底规则。
- 规则集自动刷新。主脚本变化时按上面步骤重新安装。恢复时将安装时打印的备份复制回原路径并重启 OpenClash。首次安装前没有旧脚本时，移走本次安装的文件并重启。

[OpenClash 原版脚本与调用约定](https://github.com/vernesong/OpenClash/blob/master/luci-app-openclash/root/etc/openclash/custom/openclash_custom_overwrite.sh)

<a id="party"></a>
### Clash Party / Mihomo Party

1. 导入自己的订阅，在「覆写」中添加远程 JavaScript 覆写，填入下方 URL。
2. 把覆写关联到目标订阅，或设为全局覆写。保存并应用，选择规则模式。
3. 在运行配置中确认 `RULE-SET,my_AIExtra`。主脚本有变化时更新远程覆写并重新应用。恢复时解除关联。

```text
https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js
```

<a id="flclash"></a>
### FlClash

1. 打开目标配置的菜单，进入「覆写」，选择「脚本」，进入脚本管理并添加脚本。
2. 使用「外部获取 → 通过 URL 导入」填写上面的 JS 地址，或将 [脚本原文](https://raw.githubusercontent.com/tuber0613/clash-rules/main/override.js) 粘贴进编辑器。
3. 返回该配置的覆写页，选中保存的脚本并应用。切换到规则模式，确认规则列表含 `my_DirectCustom`。脚本变化时重新获取并应用。恢复时取消选择脚本。

<a id="yaml"></a>
### Mihomo / YAML 合并

1. 对照 [策略组清单](config/groups.yaml) 确认订阅中的组名完全一致，包括 `Proxies`、`OpenAI`、`Google`、`Hbomax` 和 `Final`。名称不同优先使用上面的 JS 入口，或在本地映射所有策略名和 DNS 中的 `#Proxies`。
2. 在备份上合并 [override.yaml](override.yaml)，保留节点和代理组，合并 `rule-providers`，替换 `rules` 与 `dns`。同一层不要写两次相同的键。
3. 在原配置目录运行 `mihomo -t -d . -f config.yaml` 校验合并后的完整配置。通过后再重新加载。结构改动需重新合并，恢复时换回备份。

## 如何确认同步成功

1. 在客户端的规则集或运行配置中找到 `my_AIExtra`。Stash 的名称为 `tuber_my_AIExtra`。检查最近更新时间、下载错误和规则数量。
2. 新建一个到 `cursor.sh` 的连接，查看是否走 OpenAI 组。域名可能已被上游列表或本地规则提前命中，要以连接详情显示的首条命中为准。
3. 需要单独验证个人规则时，可暂时添加一个自己控制、且未被上游列表覆盖的测试域名，刷新对应规则集并新建连接，验证后删除。旧连接可能沿用原来的出口。
4. 如 GitHub 页面已更新但规则集仍旧，对比 [Raw](https://raw.githubusercontent.com/tuber0613/clash-rules/main/rules/ai_extra.yaml) 和 [CDN](https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules/ai_extra.yaml) 的响应。Raw 能访问但 CDN 长期不可用时，可在来源配置中更换地址，构建后重新加载覆写。

## 进阶维护

分流顺序为个人直连与局域网、国内服务、AI、Apple / Microsoft、流媒体与海外服务、开发与 NAS、通用代理、国内域名与 IP、Final。AI 中的 Copilot 和 Bing 会先于 Microsoft 匹配。Final 只控制未命中的流量，改为 DIRECT 不会改变已有代理规则。JS 和 OpenClash 会尝试匹配订阅中已有的组名，缺少专用组时按清单回退。

| 想改什么 | 修改入口 |
| --- | --- |
| 个人域名或 IP | [rules/](rules/) 下对应文件的 `payload` |
| 匹配顺序、目标策略 | [config/routing.yaml](config/routing.yaml) |
| 新增规则集、URL、刷新间隔 | [config/providers.yaml](config/providers.yaml)，新增时同时在 routing 中引用 |
| 组名识别、别名、缺失时走哪一组 | [config/groups.yaml](config/groups.yaml)，新增组后在 routing 中使用；可选 `filter` 在订阅缺少该组时由 OpenClash 按节点名自动建 url-test 组（如 `StandardHK: ... filter: '香港标准 IEPL'`） |
| Mihomo 系 DNS | [config/dns.yaml](config/dns.yaml)，Stash 保留本地 DNS |
| JS 和 OpenClash 的客户端逻辑 | [templates/](templates/) |

新增一类个人规则时，在 `rules/` 建立含 `payload:` 的文件，在 providers 中注册，例如 `my_Work: [personal, work.yaml]`，并在 routing 的合适位置添加 `- RULE-SET,my_Work,Proxies`。三个改动一起提交。个人规则校验支持 DOMAIN、DOMAIN-SUFFIX、DOMAIN-KEYWORD、IP-CIDR 和 IP-CIDR6，IP 规则可带 no-resolve。

**不要直接编辑生成文件。** [GitHub Actions](.github/workflows/build.yml) 在 PR 上运行检查。推送到 main 后，测试通过才会将有变化的四份覆写提交回 main。已有规则文件由各端直接拉取，工作流无法拦截已经直接提交到 main 的错误条目，建议重要变更先开 PR。若分支保护禁止自动提交，在本地生成并将结果一起提交。

本地需要 Ruby 和 Node.js，无需安装第三方库。在仓库根目录运行以下命令。

```sh
ruby scripts/build.rb
ruby scripts/test.rb
git diff --check
```

测试使用虚拟节点，检查 Stash 策略引用、规则顺序、JS 及 OpenClash 映射、纯节点与纯代理集订阅和路由器本地规则。不会读取真实订阅或修改设备配置。

上游规则来自 [blackmatrix7/ios_rule_script](https://github.com/blackmatrix7/ios_rule_script)。[Mihomo 规则集文档](https://wiki.metacubex.one/config/rule-providers/)
