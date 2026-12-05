--[[ ==========================================================================
  Devine Loader  v1.0.0
  ---------------------------------------------------------------------------
  One line for your users:

      loadstring(game:HttpGet("https://raw.githubusercontent.com/DevineFeline/devine/main/DevineLoader.luau"))()

  This file is the only thing you hand out. It decides which script to run for
  whichever game the player is in, so supporting a new game = add one line to
  the Scripts table below and re-upload this file.

  ---------------------------------------------------------------------------
  SETUP (do this once)
  ---------------------------------------------------------------------------
  1. Put your obfuscated hub on GitHub, e.g. DevineDoors.luau
  2. Copy its Raw URL (github page -> Raw button -> copy address bar)
  3. Paste it into Scripts below, replacing YOURNAME/YOURREPO
  4. Upload this file to the same repo as DevineLoader.luau
  5. Use the loader's Raw URL as your one-line loadstring

  ---------------------------------------------------------------------------
  ADDING ANOTHER GAME
  ---------------------------------------------------------------------------
  Find the game's PlaceId (the number in its roblox.com/games/XXXX/ URL) and add:

      [123456789] = { Name = "Some Game", URL = "https://raw.githubusercontent.com/.../DevineSomeGame.luau" },

  ---------------------------------------------------------------------------
  IMPORTANT
  ---------------------------------------------------------------------------
  * Keep this file plain text. It is not the valuable part, and you need to be
    able to edit it later. Never upload your un-obfuscated hub to GitHub.
  * If someone steals this loader, they still only get a URL that points at
    YOUR repo. They cannot stop you from updating it.
========================================================================== ]]

local LOADER_VERSION = "1.0.0"

local CONFIG = {
  Name = "Devine hub",

  -- Launch notification on success
  NotifyOnLoad = true,

  -- Append ?v=<unix time> so GitHub's 5 minute CDN cache never serves an old build
  CacheBust = true,

  -- Minimum size (bytes) a downloaded script must have. Stops "404: Not Found"
  -- and half-finished uploads from being loadstring'd.
  MinSize = 2000,

  -- PlaceId -> script
  Scripts = {
    [6516141723] = {
      Name = "DOORS",
      URL = "https://raw.githubusercontent.com/YOURNAME/YOURREPO/main/DevineDoors.luau",
    },

    -- Copy this block for each new game:
    -- [123456789] = {
    --   Name = "Other Game",
    --   URL = "https://raw.githubusercontent.com/YOURNAME/YOURREPO/main/DevineOtherGame.luau",
    -- },
  },

  -- Run this when the player is in a game you have not mapped yet (nil = do nothing)
  FallbackURL = nil,
}

-- ============================== helpers =====================================

local function Notify(Title, Text, Duration)
  pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
      Title = tostring(Title),
      Text = tostring(Text),
      Duration = Duration or 6,
    })
  end)
  pcall(function()
    print(("[%s] %s - %s"):format(CONFIG.Name, tostring(Title), tostring(Text)))
  end)
end

local function Fetch(URL)
  local Target = URL
  if CONFIG.CacheBust then
    local Separator = URL:find("?", 1, true) and "&" or "?"
    Target = URL .. Separator .. "v=" .. tostring(os.time())
  end

  local Ok, Body = pcall(function()
    return game:HttpGet(Target)
  end)
  if not Ok or type(Body) ~= "string" then
    -- older executors only expose the Async variant
    local Ok2, Body2 = pcall(function()
      return game:HttpGetAsync(Target)
    end)
    if not Ok2 or type(Body2) ~= "string" then
      return nil, "download failed"
    end
    Body = Body2
  end

  if Body:sub(1, 3) == "404" or Body:lower():find("404: not found", 1, true) then
    return nil, "file not found (check the URL and that the repo is public)"
  end
  if #Body < CONFIG.MinSize then
    return nil, ("file is too small (%d bytes) - upload may not have finished"):format(#Body)
  end

  return Body
end

-- ============================== main ========================================

getgenv().DevineLoader = {
  Version = LOADER_VERSION,
  PlaceId = game.PlaceId,
}

do
  -- kill switch: if the player already has a hub of ours loaded, unload it first
  local Existing = getgenv().DevineHub or getgenv().MasterHub
  if Existing and Existing.Interface and Existing.Interface.Library and Existing.Interface.Library.Unload then
    pcall(function()
      Existing.Interface.Library:Unload()
    end)
  end
end

local Entry = CONFIG.Scripts[game.PlaceId]
local URL = Entry and Entry.URL or CONFIG.FallbackURL

if not URL then
  Notify(CONFIG.Name, "This game is not supported yet. (PlaceId " .. tostring(game.PlaceId) .. ")", 8)
  return
end

if URL:find("YOURNAME", 1, true) or URL:find("YOURREPO", 1, true) then
  Notify(CONFIG.Name .. " (not configured)", "Edit DevineLoader.luau and paste your GitHub raw URL into Scripts.", 10)
  return
end

local Source, Err = Fetch(URL)
if not Source then
  Notify(CONFIG.Name, "Could not load: " .. tostring(Err), 8)
  return
end

local Chunk, CompileErr = loadstring(Source)
if not Chunk then
  Notify(CONFIG.Name, "Downloaded file is not valid Lua. " .. tostring(CompileErr), 10)
  return
end

local Ok, RunErr = pcall(Chunk)
if not Ok then
  Notify(CONFIG.Name, "Script error: " .. tostring(RunErr), 10)
  return
end

if CONFIG.NotifyOnLoad then
  Notify(CONFIG.Name, ("Loaded %s (loader v%s)"):format(Entry and Entry.Name or "script", LOADER_VERSION), 5)
end
