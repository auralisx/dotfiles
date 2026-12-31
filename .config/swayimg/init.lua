-- Only what differs from swayimg's built-in defaults, which stay active.
-- All options and default keys: /usr/share/swayimg/example.lua
-- Lua API: /usr/share/swayimg/swayimg.lua

local viewer, slideshow, gallery = swayimg.viewer, swayimg.slideshow, swayimg.gallery

-- Opening one image also loads the rest of its folder, so n/p can browse it
swayimg.imagelist.adjacent = true

local help = [[
Everywhere
  q  quit             f  fullscreen       t  toggle info
  Enter  gallery      s  slideshow        Space  mark
  y  copy image       Y  copy path (of all marked, if any)
  b  set wallpaper    d  move to trash (gallery: all marked, if any)

Viewer
  n p  next, previous     g G  first, last
  h j k l  move           + -  zoom
  0  fit   1  100%        w  fit width
  [ ]  rotate             m M  flip

Gallery
  h j k l  select         g G  first, last
  Ctrl-d Ctrl-u  page     + -  thumbnail size]]

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------
local function notify(message)
	swayimg.text.status = message
end

-- Quote a path for the shell
local function quote(path)
	return "'" .. path:gsub("'", "'\\''") .. "'"
end

-- LuaJIT returns either 0 or true on success, depending on how it was built
local function run(command)
	local result = os.execute(command)
	return result == 0 or result == true
end

-- Paths of all marked images, or of the current one if none are marked
local function marked_or_current(mode)
	local paths = {}
	for _, entry in ipairs(swayimg.imagelist.get()) do
		if entry.mark then
			table.insert(paths, entry.path)
		end
	end
	local image = mode.get_image()
	if #paths == 0 and image then
		paths = { image.path }
	end
	return paths
end

local function show_help()
	swayimg.text.status_timeout = 10
	notify(help)
	swayimg.defer(10, function()
		swayimg.text.status_timeout = 3
	end)
end

local function copy_image(mode)
	local image = mode.get_image()
	if image then
		local path = quote(image.path)
		local ok = run(('wl-copy --type "$(file -b --mime-type -- %s)" < %s'):format(path, path))
		notify(ok and "Image copied" or "Could not copy image")
	end
end

local function copy_path(mode)
	local paths = marked_or_current(mode)
	local pipe = #paths > 0 and io.popen("wl-copy --type text/plain", "w")
	if pipe then
		pipe:write(table.concat(paths, "\n"))
		pipe:close()
		notify(#paths == 1 and "Path copied" or #paths .. " paths copied")
	end
end

-- Files can be restored from the trash in Nautilus
local function trash(paths)
	local trashed = {}
	for _, path in ipairs(paths) do
		if run("gio trash -- " .. quote(path)) then
			table.insert(trashed, path)
		end
	end
	if #trashed > 0 then
		swayimg.imagelist.remove(trashed)
	end
	if #trashed < #paths then
		notify(("Could not trash %d of %d"):format(#paths - #trashed, #paths))
	elseif #trashed > 0 then
		notify(
			#trashed == 1 and "Moved to trash: " .. trashed[1]:match("[^/]+$") or #trashed .. " images moved to trash"
		)
	end
end

local function set_wallpaper(mode)
	local image = mode.get_image()
	if image then
		local ok = run("noctalia msg wallpaper-set " .. quote(image.path) .. " >/dev/null")
		notify(ok and "Wallpaper set" or "Could not set wallpaper")
	end
end

--------------------------------------------------------------------------------
-- All modes
--------------------------------------------------------------------------------
for _, mode in ipairs({ viewer, slideshow, gallery }) do
	mode.on_key("q", function()
		swayimg.exit()
	end)
	mode.on_key("y", function()
		copy_image(mode)
	end)
	mode.on_key("Shift+y", function()
		copy_path(mode)
	end)
	mode.on_key("b", function()
		set_wallpaper(mode)
	end)
	mode.on_key("Shift+question", show_help)
end

--------------------------------------------------------------------------------
-- Viewer (and slideshow)
--------------------------------------------------------------------------------
-- Move the view by a tenth of the window
local function pan(mode, x, y)
	local window, pos = swayimg.get_window_size(), mode.get_position()
	mode.set_abs_position(pos.x + math.floor(window.width * x / 10), pos.y + math.floor(window.height * y / 10))
end

for _, mode in ipairs({ viewer, slideshow }) do
	local open = { n = "next", p = "prev", g = "first", ["Shift+g"] = "last" }
	for key, direction in pairs(open) do
		mode.on_key(key, function()
			mode.open(direction)
		end)
	end

	local move = { h = { 1, 0 }, j = { 0, -1 }, k = { 0, 1 }, l = { -1, 0 } }
	for key, step in pairs(move) do
		mode.on_key(key, function()
			pan(mode, step[1], step[2])
		end)
	end

	mode.on_key("0", function()
		mode.reset()
	end)
	mode.on_key("1", function()
		mode.set_fix_scale("real")
	end)
	mode.on_key("w", function()
		mode.set_fix_scale("width")
	end)
	mode.on_key("Space", function()
		mode.mark_image()
	end)
end

-- Only the image on screen, as marks on other images aren't visible here
viewer.on_key("d", function()
	local image = viewer.get_image()
	if image then
		trash({ image.path })
	end
end)

--------------------------------------------------------------------------------
-- Gallery
--------------------------------------------------------------------------------
local select = {
	h = "left",
	j = "down",
	k = "up",
	l = "right",
	g = "first",
	["Shift+g"] = "last",
	["Ctrl+d"] = "pgdown",
	["Ctrl+u"] = "pgup",
}
for key, direction in pairs(select) do
	gallery.on_key(key, function()
		gallery.select(direction)
	end)
end

-- Mark and go to the next one, like in Yazi
gallery.on_key("Space", function()
	gallery.mark_image()
	gallery.select("right")
end)

gallery.on_key("d", function()
	trash(marked_or_current(gallery))
end)
