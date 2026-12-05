#!/bin/sh
. /usr/share/openclash/ruby.sh
. /usr/share/openclash/log.sh
. /lib/functions.sh

# OpenClash Custom Overwrite Script
# Architecture: Anti-Pollution DNS Split + blackmatrix7 Enhanced Whitelist
# Repo: https://github.com/tuber0613/clash-rules
#
# Install path on OpenWrt:
#   /etc/openclash/custom/openclash_custom_overwrite.sh
# Automatically preserves OpenClash WebUI custom rules:
#   - /etc/openclash/custom/openclash_custom_rules.list (top priority)
#   - /etc/openclash/custom/openclash_custom_rules_2.list (before MATCH)

LOG_OUT "Tip: Start Running Custom Overwrite Scripts (DNS Split + blackmatrix7 Enhanced Whitelist)..."
LOG_FILE="/tmp/openclash.log"
CONFIG_FILE="$1"

if [ -z "$CONFIG_FILE" ] || [ ! -f "$CONFIG_FILE" ]; then
    LOG_OUT "Error: Custom Overwrite CONFIG_FILE not found: $CONFIG_FILE"
    exit 1
fi

ruby -ryaml -E UTF-8 -e '
config_file = ARGV[0]
cfg = YAML.load_file(config_file)
raise "Invalid YAML config" unless cfg.is_a?(Hash)

groups = (cfg["proxy-groups"] || []).select { |g| g.is_a?(Hash) && g["name"] }
find_group = lambda do |patterns, fallback|
  patterns.each do |pat|
    hit = groups.find { |g| g["name"] =~ pat }
    return hit["name"] if hit
  end
  fallback
end

first_select = (groups.find { |g| g["type"] == "select" && g["name"] !~ /^(direct|reject|final|漏网|兜底|全球直连)/i } || groups.first || {})["name"] || "DIRECT"

g_proxies   = find_group.call([/\bProxies\b/i, /\bProxy\b/i, /节点选择/, /手动切换/, /代理/], first_select)
g_final     = find_group.call([/\bFinal\b/i, /漏网之鱼/, /兜底/, /\bMatch\b/i], g_proxies)
g_openai    = find_group.call([/OpenAI/i, /ChatGPT/i, /\bAI\b/i, /人工智能/], g_proxies)
g_google    = find_group.call([/Google/i, /谷歌/], g_proxies)
g_apple     = find_group.call([/Apple/i, /苹果/], "DIRECT")
g_microsoft = find_group.call([/Microsoft/i, /微软/], "DIRECT")
g_bilibili  = find_group.call([/BiliBili/i, /哔哩/], "DIRECT")
g_steam     = find_group.call([/Steam/i], g_proxies)
g_youtube   = find_group.call([/YouTube/i, /油管/], g_proxies)
g_netflix   = find_group.call([/Netflix/i, /奈飞/], g_proxies)
g_disney    = find_group.call([/Disney/i, /迪士尼/], g_proxies)
g_hbo       = find_group.call([/HBO/i], g_proxies)
g_bahamut   = find_group.call([/Bahamut/i, /巴哈/], g_proxies)
g_spotify   = find_group.call([/Spotify/i], g_proxies)
g_telegram  = find_group.call([/Telegram/i, /电报/], g_proxies)
g_paypal    = find_group.call([/PayPal/i], g_proxies)

# 1. Anti-pollution DNS Split Configuration
cn_doh = [
  "https://dns.alidns.com/dns-query",
  "https://doh.pub/dns-query"
]
foreign_doh = g_proxies == "DIRECT" ? [
  "https://1.1.1.1/dns-query",
  "https://8.8.8.8/dns-query"
] : [
  "https://1.1.1.1/dns-query##{g_proxies}",
  "https://8.8.8.8/dns-query##{g_proxies}"
]

cfg["dns"] ||= {}
cfg["dns"]["default-nameserver"] = ["223.5.5.5", "119.29.29.29"]
cfg["dns"]["proxy-server-nameserver"] = [
  "223.5.5.5",
  "119.29.29.29",
  "https://dns.alidns.com/dns-query",
  "https://doh.pub/dns-query"
]
cfg["dns"]["direct-nameserver"] = cn_doh
cfg["dns"]["nameserver"] = foreign_doh
cfg["dns"].delete("fallback")
cfg["dns"].delete("fallback-filter")
cfg["dns"]["nameserver-policy"] = {
  "geosite:cn,private,apple-cn" => cn_doh,
  "rule-set:bm7_ChinaMax_Domain" => cn_doh,
  "+.cn" => cn_doh,
  "+.apple.com" => cn_doh,
  "+.icloud.com" => cn_doh,
  "+.icloud-content.com" => cn_doh,
  "+.mzstatic.com" => cn_doh,
  "+.microsoft.com" => cn_doh,
  "+.msftncsi.com" => cn_doh,
  "+.msftconnecttest.com" => cn_doh,
  "+.windowsupdate.com" => cn_doh,
  "+.bilibili.com" => cn_doh,
  "+.bilivideo.com" => cn_doh
}

# 2. Tune default proxy-group ordering
groups.each do |g|
  next unless g["proxies"].is_a?(Array)
  if g["name"] == g_final && g["proxies"].include?(g_proxies)
    g["proxies"].delete(g_proxies)
    g["proxies"].unshift(g_proxies)
  elsif [g_microsoft, g_apple].include?(g["name"]) && g["proxies"].include?("DIRECT")
    g["proxies"].delete("DIRECT")
    g["proxies"].unshift("DIRECT")
  end
end

# 3. Inject rule-providers (blackmatrix7 + personal synced rules)
bm7_base = "https://testingcf.jsdelivr.net/gh/blackmatrix7/ios_rule_script@master/rule/Clash"
my_base  = "https://testingcf.jsdelivr.net/gh/tuber0613/clash-rules@main/rules"

classical_providers = {
  "bm7_Lan"            => "#{bm7_base}/Lan/Lan.yaml",
  "bm7_Direct"         => "#{bm7_base}/Direct/Direct.yaml",
  "bm7_PrivateTracker" => "#{bm7_base}/PrivateTracker/PrivateTracker.yaml",
  "bm7_Download"       => "#{bm7_base}/Download/Download.yaml",
  "bm7_SteamCN"        => "#{bm7_base}/SteamCN/SteamCN.yaml",
  "bm7_Bilibili"       => "#{bm7_base}/BiliBili/BiliBili.yaml",
  "bm7_OpenAI"         => "#{bm7_base}/OpenAI/OpenAI.yaml",
  "bm7_Claude"         => "#{bm7_base}/Claude/Claude.yaml",
  "bm7_Copilot"        => "#{bm7_base}/Copilot/Copilot.yaml",
  "bm7_Bing"           => "#{bm7_base}/Bing/Bing.yaml",
  "bm7_Gemini"         => "#{bm7_base}/Gemini/Gemini.yaml",
  "bm7_Apple"          => "#{bm7_base}/Apple/Apple_Classical.yaml",
  "bm7_Microsoft"      => "#{bm7_base}/Microsoft/Microsoft.yaml",
  "bm7_Steam"          => "#{bm7_base}/Steam/Steam.yaml",
  "bm7_YouTube"        => "#{bm7_base}/YouTube/YouTube.yaml",
  "bm7_Netflix"        => "#{bm7_base}/Netflix/Netflix_Classical.yaml",
  "bm7_Disney"         => "#{bm7_base}/Disney/Disney.yaml",
  "bm7_HBO"            => "#{bm7_base}/HBO/HBO.yaml",
  "bm7_Bahamut"        => "#{bm7_base}/Bahamut/Bahamut.yaml",
  "bm7_Spotify"        => "#{bm7_base}/Spotify/Spotify.yaml",
  "bm7_Telegram"       => "#{bm7_base}/Telegram/Telegram.yaml",
  "bm7_Google"         => "#{bm7_base}/Google/Google.yaml",
  "bm7_GitHub"         => "#{bm7_base}/GitHub/GitHub.yaml",
  "bm7_Docker"         => "#{bm7_base}/Docker/Docker.yaml",
  "bm7_PayPal"         => "#{bm7_base}/PayPal/PayPal.yaml",
  "bm7_GlobalMedia"    => "#{bm7_base}/GlobalMedia/GlobalMedia_Classical.yaml",
  "bm7_Proxy"          => "#{bm7_base}/Proxy/Proxy_Classical.yaml",
  "my_DirectCustom"    => "#{my_base}/direct_custom.yaml",
  "my_AIExtra"         => "#{my_base}/ai_extra.yaml",
  "my_GeminiExtra"     => "#{my_base}/gemini_extra.yaml",
  "my_NasDevExtra"     => "#{my_base}/nas_dev_extra.yaml"
}

cfg["rule-providers"] ||= {}
classical_providers.each do |name, url|
  cfg["rule-providers"][name] = {
    "type"     => "http",
    "behavior" => "classical",
    "url"      => url,
    "path"     => "./rule_provider/#{name}.yaml",
    "interval" => 86400
  }
end

cfg["rule-providers"]["bm7_ChinaMax_Domain"] = {
  "type"     => "http",
  "behavior" => "domain",
  "url"      => "#{bm7_base}/ChinaMax/ChinaMax_Domain.yaml",
  "path"     => "./rule_provider/bm7_ChinaMax_Domain.yaml",
  "interval" => 86400
}

# 4. Preserve OpenClash WebUI custom rules
load_custom_rules = lambda do |path|
  return [] unless File.exist?(path)
  begin
    data = YAML.load_file(path)
    data.is_a?(Hash) && data["rules"].is_a?(Array) ? data["rules"].map(&:to_s).reject(&:empty?) : []
  rescue
    []
  end
end

custom_top_rules    = load_custom_rules.call("/etc/openclash/custom/openclash_custom_rules.list")
custom_bottom_rules = load_custom_rules.call("/etc/openclash/custom/openclash_custom_rules_2.list")

# 5. Build Enhanced Whitelist Rules
new_rules = []
new_rules.concat(custom_top_rules)
new_rules.concat([
  "RULE-SET,my_DirectCustom,DIRECT",
  "RULE-SET,bm7_Lan,DIRECT",
  "RULE-SET,bm7_Direct,DIRECT",
  "RULE-SET,bm7_PrivateTracker,DIRECT",
  "RULE-SET,bm7_Download,DIRECT",
  "RULE-SET,bm7_SteamCN,DIRECT",
  "RULE-SET,bm7_Bilibili,#{g_bilibili}",
  "DOMAIN-SUFFIX,cn,DIRECT",
  "RULE-SET,bm7_OpenAI,#{g_openai}",
  "RULE-SET,bm7_Claude,#{g_openai}",
  "RULE-SET,bm7_Copilot,#{g_openai}",
  "RULE-SET,bm7_Bing,#{g_openai}",
  "RULE-SET,my_AIExtra,#{g_openai}",
  "RULE-SET,bm7_Gemini,#{g_google}",
  "RULE-SET,my_GeminiExtra,#{g_google}",
  "RULE-SET,bm7_Apple,#{g_apple}",
  "RULE-SET,bm7_Microsoft,#{g_microsoft}",
  "RULE-SET,bm7_YouTube,#{g_youtube}",
  "RULE-SET,bm7_Netflix,#{g_netflix}",
  "RULE-SET,bm7_Disney,#{g_disney}",
  "RULE-SET,bm7_HBO,#{g_hbo}",
  "RULE-SET,bm7_Bahamut,#{g_bahamut}",
  "RULE-SET,bm7_Spotify,#{g_spotify}",
  "RULE-SET,bm7_Telegram,#{g_telegram}",
  "RULE-SET,bm7_Google,#{g_google}",
  "RULE-SET,bm7_PayPal,#{g_paypal}",
  "RULE-SET,bm7_Steam,#{g_steam}",
  "RULE-SET,bm7_GitHub,#{g_proxies}",
  "RULE-SET,bm7_Docker,#{g_proxies}",
  "RULE-SET,my_NasDevExtra,#{g_proxies}",
  "RULE-SET,bm7_GlobalMedia,#{g_proxies}",
  "RULE-SET,bm7_Proxy,#{g_proxies}",
  "RULE-SET,bm7_ChinaMax_Domain,DIRECT",
  "GEOSITE,cn,DIRECT",
  "GEOIP,CN,DIRECT"
])
new_rules.concat(custom_bottom_rules)
new_rules << "MATCH,#{g_final}"

cfg["rules"] = new_rules.uniq
File.open(config_file, "w") { |f| YAML.dump(cfg, f) }
' "$CONFIG_FILE" >> "$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
    LOG_OUT "Tip: Custom Overwrite (DNS Split + Enhanced Whitelist) Applied Successfully!"
else
    LOG_OUT "Error: Custom Overwrite Script Failed! Check $LOG_FILE"
fi

exit 0
