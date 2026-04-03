mock_mode_manager = {}
mock_mode_manager.__index = mock_mode_manager
function mock_mode_manager:new()
    local obj = {
        match_case = false,
        lua_pattern = false,
        match_word = false,
    }

    return setmetatable(obj, self)
end


function mock_mode_manager:apply_lua_pattern_mode()
    return not self.lua_pattern
end

function mock_mode_manager:apply_modes_to_search_text(line, pattern)
    if not self.match_case then
        line = string.lower(line)
        pattern = string.lower(pattern)
    end
    return line, pattern
end

function mock_mode_manager:is_word_match(line, match_start, match_end)
    if not self.match_word then
        return true
    end
    local word_char = "[%w_]"
    local before = line:sub(match_start - 1, match_start - 1)
    local after = line:sub(match_end + 1, match_end + 1)
    return before:match(word_char) == nil and after:match(word_char) == nil
end

return mock_mode_manager
