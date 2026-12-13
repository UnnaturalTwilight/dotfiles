---@class SamplePluginArgs
---@field enabled? boolean

---@class SamplePlugin : RmpcdPlugin<SamplePluginArgs>
---@field enabled boolean

---@type SamplePlugin
local M = {
    enabled = true
}

M.setup = function(self, args)
    self.enabled = args.enabled
end

M.start = function(self)
    local playlists = mpd.list_playlists()
    if playlists then
        log.info("Playlist count " .. #playlists)
        -- util.dump_table(playlists)
        for idx, list in ipairs(playlists) do
            if list and list.name then
                local songs = mpd.list_playlist(list.name)
                log.info("Playlist " .. idx .. ": " .. list.name .. " has " .. #songs .. " tracks")
                local new_name = list.name .. " - " .. #songs .. " tracks"
                log.info(new_name)
            else
                log.info("Platlist name is not valid")
                return
            end
        end
    end
end

return M
