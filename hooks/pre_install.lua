-- Returns download information for a specific version
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#preinstall-hook

-- Windows & FreeBSD builds for arm64 exist since 0.11.0
local function is_older_than_0_11(version)
    local major, minor = version:match("^(%d+)%.(%d+)")
    return major == "0" and tonumber(minor) < 11
end

local function get_platform(version)
    -- RUNTIME object is provided by mise/vfox
    -- RUNTIME.osType: "Windows", "Linux", "Darwin", "FreeBSD"
    -- RUNTIME.archType: "amd64", "386", "arm64", etc.

    local os_name = RUNTIME.osType:lower()
    local arch = RUNTIME.archType

    local platform_map = {
        ["darwin"] = {
            ["amd64"] = "macos-amd64",
            ["arm64"] = "macos-arm64",
        },
        ["linux"] = {
            ["amd64"] = "linux-amd64",
            ["arm64"] = "linux-arm64",
        },
        ["windows"] = {
            ["amd64"] = "windows-amd64",
            ["arm64"] = "windows-arm64",
        },
        ["freebsd"] = {
            ["amd64"] = "freebsd-amd64",
            ["arm64"] = "freebsd-arm64",
        },
    }

    local platform = (platform_map[os_name] or {})[arch]

    if is_older_than_0_11(version) then
        if platform == "windows-arm64" then
            -- the amd64 build runs fine under emulation
            platform = "windows-amd64"
        elseif platform == "freebsd-arm64" then
            platform = nil
        end
    end

    if not platform then
        error("No Arturo " .. version .. " build available for " .. os_name .. "/" .. arch)
    end

    return platform
end

function PLUGIN:PreInstall(ctx)
    local version = ctx.version
    local platform = get_platform(version)
    local url = "https://github.com/arturo-lang/arturo/releases/download/v" .. version .. "/arturo-" .. version .. "-" .. platform .. ".zip"

    return {
        version = version,
        url = url,
        note = "Downloading arturo " .. version,
    }
end
