---@diagnostic disable: undefined-global

--@type Config
local config = {
    address = "$XDG_RUNTIME_DIR/mpd/socket",
    mpris = true,
}

-- If you wish to subscribe to additional MPD channels
-- config.subscribe_channels = { "test" }

-- Automatically increment play count on song change
rmpcd.install({ url = "https://github.com/rmpc-org/rmpcd-playcount.git" })

-- Tracking when a song was last played
rmpcd.install({ url = "https://github.com/rmpc-org/rmpcd-lastplayed.git" })

-- Install the auto lyrics download builtin
rmpcd.install({ url = "https://github.com/UnnaturalTwilight/rmpcd-lyrics.git" }):setup({
    enabled = true,
    lyrics_dir = os.getenv("HOME") .. "/Music/lyrics",
})

-- Playlist hackery
--rmpcd.install("plugins.playlists"):setup({
--    enabled = true
--})

return config
