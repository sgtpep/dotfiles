local function sh(cmd, path)
  return os.execute(cmd:format("'" .. path:gsub("'", "'\\''") .. "'"))
end

local function remove(mode)
  local img = swayimg[mode].get_image()
  if img and sh("gio trash %s", img.path) then
    swayimg.imagelist.remove(img.path)
    swayimg.text.status = "Removed"
  end
end

local function copy(mode)
  local img = swayimg[mode].get_image()
  if img and sh("printf %%s %s | wl-copy", img.path) then
    swayimg.text.status = "Copied"
  end
end

swayimg.fullscreen = true

swayimg.imagelist.adjacent = true
swayimg.imagelist.fsmon = false

swayimg.text.timeout = 0
swayimg.text.visible = false

swayimg.gallery.aspect = "fit"
swayimg.gallery.window_color = 0xff000000
swayimg.gallery.text = {
  topleft = {},
  topright = {},
  bottomleft = { "{name}" },
  bottomright = { "{list.index}/{list.total}" },
}
swayimg.gallery.on_key("d", function() remove("gallery") end)
swayimg.gallery.on_key("y", function() copy("gallery") end)

swayimg.viewer.set_window_background(0xff000000)
swayimg.viewer.text = {
  topleft = {},
  topright = {},
  bottomleft = { "{name}" },
  bottomright = { "{list.index}/{list.total}" },
}

for key, angle in pairs({ ["1"] = "-1", ["2"] = "-2", ["9"] = "-9" }) do
  swayimg.viewer.on_key(key, function()
    local img = swayimg.viewer.get_image()
    if img and sh("exiftran " .. angle .. "i %s", img.path) then
      swayimg.viewer.reload()
      swayimg.text.status = "Rotated"
    end
  end)
end
swayimg.viewer.on_key("space", function() swayimg.viewer.open("next") end)
swayimg.viewer.on_key({ "BackSpace", "Shift+space" }, function() swayimg.viewer.open("prev") end)
swayimg.viewer.on_key("d", function() remove("viewer") end)
swayimg.viewer.on_key("e", function()
  local img = swayimg.viewer.get_image()
  if img then
    sh("gimp %s", img.path)
    swayimg.viewer.reload()
  end
end)
swayimg.viewer.on_key("y", function() copy("viewer") end)

for _, mode in ipairs({ "viewer", "slideshow", "gallery" }) do
  swayimg[mode].on_key("i", function() swayimg.text.visible = not swayimg.text.visible end)
  swayimg[mode].on_key("q", function() swayimg.exit() end)
end
