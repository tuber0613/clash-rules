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

function main(config) {
  if (!config || typeof config !== "object") return config;
  const spec = __SPEC__;
  let groups = (config["proxy-groups"] || []).filter(g => g && g.name);
  if (!groups.length) {
    const nodes = (config.proxies || []).map(p => p.name).filter(Boolean);
    const use = Object.keys(config["proxy-providers"] || {});
    if (!nodes.length && !use.length) throw new Error("No proxies or proxy providers");
    const proxy = {name: "Proxies", type: "select"};
    if (nodes.length) proxy.proxies = nodes;
    if (use.length) proxy.use = use;
    groups = [proxy, {name: "Final", type: "select", proxies: ["Proxies", "DIRECT"]}];
    config["proxy-groups"] = groups;
  }

  const first = groups.find(g => g.type === "select" && !/direct|reject|final|漏网|兜底|直连/i.test(g.name)) || groups[0];
  const target = {DIRECT: "DIRECT", REJECT: "REJECT", select: first.name};
  for (const [key, def] of Object.entries(spec.groups)) {
    target[key] = target[def.fallback];
    for (const pattern of def.match) {
      const re = new RegExp(pattern, "i");
      const hit = groups.find(g => re.test(g.name));
      if (hit) {
        target[key] = hit.name;
        break;
      }
    }
  }

  for (const g of groups) {
    if (!Array.isArray(g.proxies) || g.name === target.Proxies) continue;
    const prefer = g.name === target.Final ? target.Proxies :
      [target.Apple, target.Microsoft].includes(g.name) ? "DIRECT" : null;
    const idx = g.proxies.indexOf(prefer);
    if (prefer && idx > 0) g.proxies.unshift(g.proxies.splice(idx, 1)[0]);
  }

  const original = config.dns || {};
  const dns = Object.assign({}, original, spec.dns);
  for (const key of ["ipv6", "enhanced-mode", "fake-ip-range"]) {
    if (original[key] != null) dns[key] = original[key];
  }
  if (!Array.isArray(dns["fake-ip-filter"]) || !dns["fake-ip-filter"].length) {
    dns["fake-ip-filter"] = DEFAULT_FAKE_IP_FILTER;
  }
  dns.nameserver = dns.nameserver.map(url => url.replace(/#Proxies$/, () =>
    target.Proxies === "DIRECT" ? "" : "#" + target.Proxies));
  delete dns.fallback;
  delete dns["fallback-filter"];
  config.dns = dns;
  config["rule-providers"] = Object.assign({}, config["rule-providers"], spec["rule-providers"]);
  config.rules = spec.rules.map(rule => rule.replace(/[^,]+$/, key => target[key]));
  return config;
}
