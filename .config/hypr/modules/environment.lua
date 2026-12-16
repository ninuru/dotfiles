hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")

local cargoBin = os.getenv("HOME") .. "/.cargo/bin"
local path = os.getenv("PATH") or ""
if not (":" .. path .. ":"):find(":" .. cargoBin .. ":", 1, true) then
    hl.env("PATH", cargoBin .. ":" .. path)
end
