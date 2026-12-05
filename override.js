// Mihomo / Clash Verge Rev / Mihomo Party / FlClash Global Override Script
// Architecture: Anti-Pollution DNS Split + blackmatrix7 Enhanced Whitelist
// Repo: https://github.com/tuber0613/clash-rules

const BM7_BASE = "https://testingcf.jsdelivr.net/gh/blackmatrix7/ios_rule_script@master/rule/Clash";
const MY_BASE = "https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules";

const CN_DOH = [
  "https://dns.alidns.com/dns-query",
  "https://doh.pub/dns-query",
];

const DEFAULT_FAKE_IP_FILTER = [
  "*.lan",
  "*.local",
  "*.localdomain",
  "*.localhost",
  "*.home.arpa",
  "time.*.com",
  "time.*.gov",
  "time.*.edu.cn",
  "time.*.apple.com",
  "ntp.*.com",
  "+.pool.ntp.org",
  "+.msftconnecttest.com",
  "+.msftncsi.com",
  "geosite:cn",
  "geosite:apple-cn",
  "+.cn",
];

function findGroup(groups, patterns, fallback) {
  for (const pat of patterns) {
    const found = groups.find((g) => pat.test(g.name));
    if (found) return found.name;
  }
  return fallback;
}

function moveFirst(arr, item) {
  if (!Array.isArray(arr)) return;
  const idx = arr.indexOf(item);
  if (idx > 0) {
    arr.splice(idx, 1);
    arr.unshift(item);
  }
}

function main(config) {
  if (!config || typeof config !== "object") return config;

  // Ensure proxy-groups exists (handle raw node-only subscriptions gracefully)
  if (!Array.isArray(config["proxy-groups"]) || config["proxy-groups"].length === 0) {
    const allProxyNames = (config.proxies || []).map((p) => p.name).filter(Boolean);
    config["proxy-groups"] = [
      {
        name: "Proxies",
        type: "select",
        proxies: allProxyNames.length > 0 ? allProxyNames : ["DIRECT"],
      },
      {
        name: "Final",
        type: "select",
        proxies: ["Proxies", "DIRECT"],
      },
    ];
  }

  const groups = config["proxy-groups"].filter((g) => g && g.name);

  // Auto-detect strategy group names across different subscription providers
  const firstSelect =
    groups.find((g) => g.type === "select" && !/^(direct|reject|final|漏网|兜底|全球直连)/i.test(g.name))?.name ||
    groups[0]?.name ||
    "DIRECT";

  const gProxies = findGroup(
    groups,
    [/\bProxies\b/i, /\bProxy\b/i, /节点选择/, /手动切换/, /默认代理/, /代理/],
    firstSelect
  );
  const gFinal = findGroup(groups, [/\bFinal\b/i, /漏网之鱼/, /兜底/, /\bMatch\b/i], gProxies);
  const gOpenAI = findGroup(groups, [/OpenAI/i, /ChatGPT/i, /\bAI\b/i, /人工智能/], gProxies);
  const gGoogle = findGroup(groups, [/Google/i, /谷歌/], gProxies);
  const gApple = findGroup(groups, [/Apple/i, /苹果/], "DIRECT");
  const gMicrosoft = findGroup(groups, [/Microsoft/i, /微软/], "DIRECT");
  const gBilibili = findGroup(groups, [/BiliBili/i, /哔哩/], "DIRECT");
  const gSteam = findGroup(groups, [/Steam/i], gProxies);
  const gYouTube = findGroup(groups, [/YouTube/i, /油管/], gProxies);
  const gNetflix = findGroup(groups, [/Netflix/i, /奈飞/], gProxies);
  const gDisney = findGroup(groups, [/Disney/i, /迪士尼/], gProxies);
  const gHBO = findGroup(groups, [/HBO/i], gProxies);
  const gBahamut = findGroup(groups, [/Bahamut/i, /巴哈/], gProxies);
  const gSpotify = findGroup(groups, [/Spotify/i], gProxies);
  const gTelegram = findGroup(groups, [/Telegram/i, /电报/], gProxies);
  const gPayPal = findGroup(groups, [/PayPal/i], gProxies);

  // Tune default ordering: Final -> Proxies first; Apple & Microsoft -> DIRECT first
  for (const g of groups) {
    if (!Array.isArray(g.proxies)) continue;
    if (g.name === gFinal && g.proxies.includes(gProxies)) {
      moveFirst(g.proxies, gProxies);
    }
    if ((g.name === gApple || g.name === gMicrosoft) && g.proxies.includes("DIRECT")) {
      moveFirst(g.proxies, "DIRECT");
    }
  }

  // 1. Anti-pollution DNS Split Configuration
  const foreignDoH =
    gProxies === "DIRECT"
      ? ["https://1.1.1.1/dns-query", "https://8.8.8.8/dns-query"]
      : [`https://1.1.1.1/dns-query#${gProxies}`, `https://8.8.8.8/dns-query#${gProxies}`];

  const existingDns = config.dns && typeof config.dns === "object" ? config.dns : {};
  const fakeIpFilter =
    Array.isArray(existingDns["fake-ip-filter"]) && existingDns["fake-ip-filter"].length > 0
      ? existingDns["fake-ip-filter"]
      : DEFAULT_FAKE_IP_FILTER;

  config.dns = {
    ...existingDns,
    enable: true,
    ipv6: existingDns.ipv6 ?? false,
    "enhanced-mode": existingDns["enhanced-mode"] || "fake-ip",
    "fake-ip-range": existingDns["fake-ip-range"] || "198.18.0.1/16",
    "fake-ip-filter": fakeIpFilter,
    "default-nameserver": ["223.5.5.5", "119.29.29.29"],
    "proxy-server-nameserver": [
      "223.5.5.5",
      "119.29.29.29",
      "https://dns.alidns.com/dns-query",
      "https://doh.pub/dns-query",
    ],
    "direct-nameserver": CN_DOH,
    nameserver: foreignDoH,
    "nameserver-policy": {
      "geosite:cn,private,apple-cn": CN_DOH,
      "rule-set:bm7_ChinaMax_Domain": CN_DOH,
      "+.cn": CN_DOH,
      "+.apple.com": CN_DOH,
      "+.icloud.com": CN_DOH,
      "+.icloud-content.com": CN_DOH,
      "+.mzstatic.com": CN_DOH,
      "+.microsoft.com": CN_DOH,
      "+.msftncsi.com": CN_DOH,
      "+.msftconnecttest.com": CN_DOH,
      "+.windowsupdate.com": CN_DOH,
      "+.bilibili.com": CN_DOH,
      "+.bilivideo.com": CN_DOH,
    },
  };
  delete config.dns.fallback;
  delete config.dns["fallback-filter"];

  // 2. Rule Providers (28 blackmatrix7 sets + 4 personal custom sets)
  const classicalProviders = {
    bm7_Lan: `${BM7_BASE}/Lan/Lan.yaml`,
    bm7_Direct: `${BM7_BASE}/Direct/Direct.yaml`,
    bm7_PrivateTracker: `${BM7_BASE}/PrivateTracker/PrivateTracker.yaml`,
    bm7_Download: `${BM7_BASE}/Download/Download.yaml`,
    bm7_SteamCN: `${BM7_BASE}/SteamCN/SteamCN.yaml`,
    bm7_Bilibili: `${BM7_BASE}/BiliBili/BiliBili.yaml`,
    bm7_OpenAI: `${BM7_BASE}/OpenAI/OpenAI.yaml`,
    bm7_Claude: `${BM7_BASE}/Claude/Claude.yaml`,
    bm7_Copilot: `${BM7_BASE}/Copilot/Copilot.yaml`,
    bm7_Bing: `${BM7_BASE}/Bing/Bing.yaml`,
    bm7_Gemini: `${BM7_BASE}/Gemini/Gemini.yaml`,
    bm7_Apple: `${BM7_BASE}/Apple/Apple_Classical.yaml`,
    bm7_Microsoft: `${BM7_BASE}/Microsoft/Microsoft.yaml`,
    bm7_Steam: `${BM7_BASE}/Steam/Steam.yaml`,
    bm7_YouTube: `${BM7_BASE}/YouTube/YouTube.yaml`,
    bm7_Netflix: `${BM7_BASE}/Netflix/Netflix_Classical.yaml`,
    bm7_Disney: `${BM7_BASE}/Disney/Disney.yaml`,
    bm7_HBO: `${BM7_BASE}/HBO/HBO.yaml`,
    bm7_Bahamut: `${BM7_BASE}/Bahamut/Bahamut.yaml`,
    bm7_Spotify: `${BM7_BASE}/Spotify/Spotify.yaml`,
    bm7_Telegram: `${BM7_BASE}/Telegram/Telegram.yaml`,
    bm7_Google: `${BM7_BASE}/Google/Google.yaml`,
    bm7_GitHub: `${BM7_BASE}/GitHub/GitHub.yaml`,
    bm7_Docker: `${BM7_BASE}/Docker/Docker.yaml`,
    bm7_PayPal: `${BM7_BASE}/PayPal/PayPal.yaml`,
    bm7_GlobalMedia: `${BM7_BASE}/GlobalMedia/GlobalMedia_Classical.yaml`,
    bm7_Proxy: `${BM7_BASE}/Proxy/Proxy_Classical.yaml`,
    // Personal synced custom rule-providers
    my_DirectCustom: `${MY_BASE}/direct_custom.yaml`,
    my_AIExtra: `${MY_BASE}/ai_extra.yaml`,
    my_GeminiExtra: `${MY_BASE}/gemini_extra.yaml`,
    my_NasDevExtra: `${MY_BASE}/nas_dev_extra.yaml`,
  };

  const ruleProviders = { ...(config["rule-providers"] || {}) };
  for (const [name, url] of Object.entries(classicalProviders)) {
    ruleProviders[name] = {
      type: "http",
      behavior: "classical",
      url,
      path: `./ruleset/${name}.yaml`,
      interval: 86400,
    };
  }
  ruleProviders["bm7_ChinaMax_Domain"] = {
    type: "http",
    behavior: "domain",
    url: `${BM7_BASE}/ChinaMax/ChinaMax_Domain.yaml`,
    path: "./ruleset/bm7_ChinaMax_Domain.yaml",
    interval: 86400,
  };
  config["rule-providers"] = ruleProviders;

  // 3. Enhanced Whitelist Rules (priority top -> bottom)
  config.rules = [
    // High-priority personal & domestic DIRECT
    "RULE-SET,my_DirectCustom,DIRECT",
    "RULE-SET,bm7_Lan,DIRECT",
    "RULE-SET,bm7_Direct,DIRECT",
    "RULE-SET,bm7_PrivateTracker,DIRECT",
    "RULE-SET,bm7_Download,DIRECT",
    "RULE-SET,bm7_SteamCN,DIRECT",
    `RULE-SET,bm7_Bilibili,${gBilibili}`,
    "DOMAIN-SUFFIX,cn,DIRECT",

    // AI services (placed before Microsoft & GlobalMedia)
    `RULE-SET,bm7_OpenAI,${gOpenAI}`,
    `RULE-SET,bm7_Claude,${gOpenAI}`,
    `RULE-SET,bm7_Copilot,${gOpenAI}`,
    `RULE-SET,bm7_Bing,${gOpenAI}`,
    `RULE-SET,my_AIExtra,${gOpenAI}`,
    `RULE-SET,bm7_Gemini,${gGoogle}`,
    `RULE-SET,my_GeminiExtra,${gGoogle}`,

    // Apple & Microsoft BEFORE bm7_Proxy (protects iCloud / Windows / Office)
    `RULE-SET,bm7_Apple,${gApple}`,
    `RULE-SET,bm7_Microsoft,${gMicrosoft}`,

    // Streaming media & dedicated overseas services
    `RULE-SET,bm7_YouTube,${gYouTube}`,
    `RULE-SET,bm7_Netflix,${gNetflix}`,
    `RULE-SET,bm7_Disney,${gDisney}`,
    `RULE-SET,bm7_HBO,${gHBO}`,
    `RULE-SET,bm7_Bahamut,${gBahamut}`,
    `RULE-SET,bm7_Spotify,${gSpotify}`,
    `RULE-SET,bm7_Telegram,${gTelegram}`,
    `RULE-SET,bm7_Google,${gGoogle}`,
    `RULE-SET,bm7_PayPal,${gPayPal}`,
    `RULE-SET,bm7_Steam,${gSteam}`,

    // Developer, container registries & NAS media scrapers
    `RULE-SET,bm7_GitHub,${gProxies}`,
    `RULE-SET,bm7_Docker,${gProxies}`,
    `RULE-SET,my_NasDevExtra,${gProxies}`,

    // General overseas media & proxy list
    `RULE-SET,bm7_GlobalMedia,${gProxies}`,
    `RULE-SET,bm7_Proxy,${gProxies}`,

    // Comprehensive CN domain whitelist + clean GeoIP fallback
    "RULE-SET,bm7_ChinaMax_Domain,DIRECT",
    "GEOSITE,cn,DIRECT",
    "GEOIP,CN,DIRECT",

    // Final fallback (Enhanced Whitelist -> Proxies; switch Final to DIRECT for Blacklist mode)
    `MATCH,${gFinal}`,
  ];

  return config;
}
