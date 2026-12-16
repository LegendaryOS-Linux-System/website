#!/usr/bin/env lua
-- Buduje strone LegendaryOS (HackerScript, use <mode:website>) do katalogu dist/ (albo arg[1]).
--   lua build.lua                 -> dist/  (minify + prerendering, jesli jest Node z jsdom)
--   SSR=0 lua build.lua           -> bez prerenderingu
--   lua build.lua dist --dev      -> dodatkowe flagi hackerc trafiaja na koniec
--   lua build.lua --setup         -> (CI) instaluje hackerc 0.7 i jsdom

local HACKERC_URL = "https://github.com/HackerOS-Linux-System/HackerScript/releases/download/v0.7/hackerc"

-- argument bezpiecznie zacytowany dla powloki
local function q(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function ok(cmd)
  local r = os.execute(cmd)
  return r == true or r == 0
end

local function fail(msg)
  io.stderr:write(msg, "\n")
  os.exit(1)
end

local function run(cmd)
  if not ok(cmd) then fail("BLAD polecenia: " .. cmd) end
end

-- praca zawsze w katalogu projektu (tam, gdzie lezy build.lua)
local root = arg[0]:match("^(.*)/[^/]*$") or "."
local function in_root(cmd)
  return "cd " .. q(root) .. " && " .. cmd
end

if arg[1] == "--setup" then
  run("curl -fsSL -o /tmp/hackerc " .. q(HACKERC_URL))
  run("sudo install -m 755 /tmp/hackerc /usr/local/bin/hackerc")
  run(in_root("npm i --no-save jsdom"))
  os.exit(0)
end

local out = arg[1] or "dist"
-- katalog wyjsciowy jest kasowany, wiec nie moze wskazywac na zrodla ani poza nie "w gore"
local norm = out:gsub("^%./", ""):gsub("/+$", "")
local protected = { [""] = true, ["."] = true, cmd = true, images = true, tests = true, [".github"] = true }
if protected[norm] or norm:find("..", 1, true) then
  fail("Niebezpieczny katalog wyjsciowy: " .. out)
end

if not ok("command -v hackerc >/dev/null 2>&1") then
  fail("Brak hackerc w PATH. Pobierz: https://github.com/HackerOS-Linux-System/HackerScript/releases (v0.7)")
end

local flags = "--minify"
if os.getenv("SSR") ~= "0" and ok(in_root("command -v node >/dev/null 2>&1 && node -e \"require('jsdom')\" 2>/dev/null")) then
  flags = flags .. " --ssr"
else
  print("UWAGA: bez prerenderingu (potrzebne: node + 'npm i jsdom' obok projektu)")
end

local extra = {}
for i = 2, #arg do extra[#extra + 1] = q(arg[i]) end

run(in_root("rm -rf " .. q(out)))
run(in_root("hackerc website cmd/main.hcs -o " .. q(out) .. " " .. flags .. " " .. table.concat(extra, " ")))

-- zasoby zostaja w repo tam, gdzie sa: images/ i cmd/fonts/
run(in_root("cp -R images cmd/fonts " .. q(out) .. "/"))

-- statyczny <title> kompilator bierze z nazwy pliku wejsciowego (main) - podmieniamy na wlasciwy
local index = (out:sub(1, 1) == "/" and out or root .. "/" .. out) .. "/index.html"
local f = assert(io.open(index, "rb"))
local html = f:read("a")
f:close()
html = html:gsub("<title>main</title>", "<title>LegendaryOS</title>")
f = assert(io.open(index, "wb"))
f:write(html)
f:close()

print("OK: " .. out .. "/index.html  (podglad: python3 -m http.server -d " .. out .. ")")
