require "yaml"
require "json"
require "tmpdir"
require "open3"
Dir.chdir(File.expand_path("..", __dir__))

def check(value, message)
  raise message unless value
end

def run(*args, input: "")
  out, err, status = Open3.capture3(*args, stdin_data: input)
  raise "#{args.first} failed: #{out} #{err}" unless status.success?
  out
end

def read(path)
  YAML.safe_load(File.read(path))
end

base = read("override.yaml")
stash = read("stash/Tuber.stoverride")
check(!stash.key?("dns") && File.read("stash/Tuber.stoverride").include?("rules: #!replace"), "Stash merge")
check(!stash.key?("proxy-groups") && !stash.key?("proxies") && !stash.key?("proxy-providers"), "Stash must preserve subscription groups and nodes")
check(stash["arguments-version"] == 1, "Stash arguments version")
defaults = stash.fetch("arguments").transform_values { |arg| arg.fetch("default") }
render = lambda do |params|
  stash.fetch("rules").map do |rule|
    rule.sub("RULE-SET,tuber_", "RULE-SET,").gsub(/\$\{args\.(\w+)\}/) { params.fetch(Regexp.last_match(1)) }
  end
end
original = read("config/groups.yaml")
expected = base.fetch("rules").map do |rule|
  rule.sub(/[^,]+$/) { |name| original.dig(name, "stash") || name }
end
check(render.call(defaults) == expected, "Stash route order and original group references")
custom = defaults.transform_values { "🇺🇸 美国" }
check(render.call(custom) == expected.map { |rule| rule.sub(/[^,]+$/) { |name| %w[DIRECT REJECT].include?(name) ? name : "🇺🇸 美国" } }, "Stash custom names")
base["rule-providers"].each do |k, p|
  mobile = stash["rule-providers"].fetch("tuber_"+k)
  check(%w[behavior url interval].all? { |key| mobile[key] == p[key] }, "Stash provider #{k}")
end

js = <<~'JS'
  const fs = require('fs');
  const main = require('vm').runInNewContext(fs.readFileSync('override.js', 'utf8') + '\nmain');
  const result = main(JSON.parse(fs.readFileSync(0, 'utf8')));
  if (JSON.stringify(result) !== JSON.stringify(main(JSON.parse(JSON.stringify(result))))) {
    throw new Error('JS override not idempotent');
  }
  console.log(JSON.stringify(result));
JS
hook = "openclash/openclash_custom_overwrite.sh"
run("sh", "-n", hook)
# Run the complete hook in a throwaway directory with a local logger.
script = File.read(hook).sub(". /usr/share/openclash/log.sh", 'LOG_FILE="$2/test.log"; LOG_OUT() { echo "$1"; }')
                      .sub(' "$1" /etc/openclash/custom', ' "$1" "$2"')
node = {"name"=>"Example", "type"=>"socks5", "server"=>"127.0.0.1", "port"=>65534}
standard = read("config/groups.yaml").keys
fixtures = [standard, ["🚀 节点选择", "谷歌", "人工智能", "漏网之鱼", "苹果"], ["Manual"], [], nil]
Dir.mktmpdir do |tmp|
  File.write("#{tmp}/hook.sh", script)
  File.write("#{tmp}/openclash_custom_rules.list", "rules: [ 'DOMAIN,first.example,DIRECT' ]\n")
  File.write("#{tmp}/openclash_custom_rules_2.list", "rules: [ 'DOMAIN,last.example,DIRECT' ]\n")
  fixtures.each do |labels|
    cfg = {"dns"=>{"ipv6"=>true, "fallback"=>["1.0.0.1"]}, "rules"=>["MATCH,REJECT"]}
    if labels
      cfg["proxies"] = [node]
      cfg["proxy-groups"] = labels.map do |name|
        {"name"=>name, "type"=>"select", "proxies"=>["Example", "DIRECT"] + (name=="Final" ? ["Proxies"] : [])}
      end
    else
      cfg["proxy-providers"] = {"remote"=>{"type"=>"http","url"=>"https://example.org/nodes"}}
    end
    result = JSON.parse(run("node", "-e", js, input: JSON.generate(cfg)))
    file = "#{tmp}/profile.yaml"
    File.write(file, YAML.dump(cfg))
    begin
      run("sh", "#{tmp}/hook.sh", file, tmp)
    rescue
      warn File.read("#{tmp}/test.log")
      raise
    end
    router = read(file)
    check(router["rules"].shift == "DOMAIN,first.example,DIRECT" && router["rules"].delete_at(-2) == "DOMAIN,last.example,DIRECT", "OpenClash local rules")
    check(router["rules"] == result["rules"] && router["proxy-groups"] == result["proxy-groups"], "JS and shell disagree")
    check(result["dns"]["ipv6"] && !result["dns"].key?("fallback"), "DNS")
    check(router["dns"]["nameserver"] == result["dns"]["nameserver"], "DNS mapping")
    check(result["rule-providers"] == base["rule-providers"], "JS providers")
    router["rule-providers"].each { |_,p| p["path"].sub!("./rule_provider/", "./ruleset/") }
    check(router["rule-providers"] == base["rule-providers"], "router providers")
    known = result["proxy-groups"].map { |g| g["name"] } + %w[DIRECT REJECT]
    check(result["rules"].all? { |rule| known.include?(rule.split(",").last) }, "missing group")
    if labels == standard
      check(result["rules"] == base["rules"], "JS route order")
    elsif labels && labels.include?("谷歌")
      check(result["rules"].last == "MATCH,漏网之鱼" && result["dns"]["nameserver"].first.end_with?("#🚀 节点选择"), "Chinese aliases")
    elsif labels.nil?
      check(result["proxy-groups"].first["use"] == ["remote"], "provider-only subscription")
    end
  end
end
puts "OK: Stash, Mihomo YAML, JS and OpenClash (#{fixtures.length} profiles)"
