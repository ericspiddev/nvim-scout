local scout = require('nvim-scout.init')
local utils = require('spec.spec_utils')
local consts = require('nvim-scout.utils.consts')
local def_keymaps = require('nvim-scout.config.config').defaults.keymaps
local func_helpers = require('spec.functional.f_spec_helpers')

local LUA_PATTERN_MODE = consts.modes.lua_pattern
local MATCH_CASE_MODE = consts.modes.case_sensitive
local MATCH_WORD_MODE = consts.modes.match_word

local async_mode_assert = function (...)
    local test_scout, specified_mode, expected_status = ...
    local mode_id = test_scout.mode_mgr.modes[specified_mode].name
    assert(mode_id)
    local banner_window = test_scout.window_manager:get_managed_window(mode_id)
    assert.equals(test_scout.mode_mgr:get_mode_status(specified_mode), expected_status)
    if expected_status then
        assert(banner_window.open)
        assert.equals(banner_window.config.nvim_open_win_config.win, test_scout.searchbar_manager:get_searchbar().id)
        local banner_reads = vim.api.nvim_buf_get_lines(banner_window.buffer, 0, 1, true)[1]
        assert.equals(banner_reads, ' ' .. mode_id ..' ')
    else
        assert(not banner_window.open)
    end
end

local async_match_check = function (...)
    local l_hl, expected = ...
    assert.equals(#l_hl.matches, expected)
end

local async_match_pos_check = function (...)
    local matches = ...
    for _, match in pairs(matches) do
        assert(match.m_start < match.m_end)
    end
end

local async_invalid_check = function (...)
    local test_scout = ...
    local searchbar = test_scout.searchbar_manager:get_searchbar()
    local buffer = searchbar.buffer
    local ext_mark_id = searchbar.extmarks[scout.searchbar_ext_id]
    local extmark_details = vim.api.nvim_buf_get_extmark_by_id(buffer, scout.namespace, ext_mark_id, {details = true})[3]
    assert.equals(extmark_details.virt_text[1][1], consts.virt_text.invalid_pattern)
end

describe('Functional: Modes', function ()
    before_each(function ()
        scout.setup()
        scout.toggle()
        utils:keycodes_user_keypress("<C-w>h") -- switch out of window
    end)

    after_each(function ()
        scout.toggle()
    end)

    it('are able to be toggled all with their keymaps', function ()
        utils:emulate_user_keypress(def_keymaps.toggle_focus)
        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_CASE_MODE, true)

        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, LUA_PATTERN_MODE, true)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_CASE_MODE, true)


        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_CASE_MODE, false)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, LUA_PATTERN_MODE, true)

        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, LUA_PATTERN_MODE, false)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_CASE_MODE, false)
    end)

    it('properly applies the Match Case mode for both on and off', function ()
        local test_buf = "c_buffer.c"
        local hl = scout.highlighter
        local expected_matches = 39
        func_helpers:reset_open_buf(test_buf)
        utils:emulate_user_typing("node")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        func_helpers:reset_search_bar()

        expected_matches = 19
        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        utils:emulate_user_typing("node")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        expected_matches = 20
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("Node")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)


        expected_matches = 0
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("NODE")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        expected_matches = 39
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("NODE")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

    end)

    it('properly applies the lua pattern mode for both on and off', function ()
        local test_buf = "lua_buffer.lua"
        local hl = scout.highlighter
        local expected_matches = 1
        func_helpers:reset_open_buf(test_buf)
        utils:emulate_user_typing("[\"app_name\"]")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)

        expected_matches = 610 -- pattern mode now catches every single ", a,p,_,n,m or e (610 or 611?)
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[\"app_name\"]")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        expected_matches = 38
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("(.*)")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        expected_matches = 33
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("%d")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)

        expected_matches = 0
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("(.*)")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        expected_matches = 2
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("%d")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
    end)

    it('reports an invalid pattern in the search buffer', function ()
        local test_buf = "c_buffer.c"
        local hl = scout.highlighter
        local expected_matches = 0
        func_helpers:reset_search_bar()
        func_helpers:reset_open_buf(test_buf)
        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        utils:emulate_user_typing("%")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("%%%")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[[[[[[[[")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[][][")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[]")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("][")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("%ba")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[^]")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("%10")
        utils:async_asserts(consts.test.async_delay, async_invalid_check, scout, hl)

        expected_matches = 1477
        func_helpers:reset_search_bar()
        utils:emulate_user_typing("[a-z]")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

    end)

    it('can search for patterns that would normally get stuck', function ()
        local test_buf = "c_buffer.c"
        local hl = scout.highlighter
        local expected_matches = 124
        func_helpers:reset_search_bar()
        func_helpers:reset_open_buf(test_buf)
        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        utils:emulate_user_typing(".*") -- search for non empty lines
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        func_helpers:reset_search_bar()
        expected_matches = 0
        utils:emulate_user_typing("$")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        func_helpers:reset_search_bar()
        expected_matches = 2995
        utils:emulate_user_typing(".?")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        func_helpers:reset_search_bar()
        expected_matches = 2995
        utils:emulate_user_typing("--")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
    end)


    it('ignores empty lines when searching', function ()
        local test_buf = "lua_buffer.lua" -- The file has 165 lines
        local hl = scout.highlighter
        local expected_matches = 138 -- Only 138 of them have some sort of content
        func_helpers:reset_search_bar()
        func_helpers:reset_open_buf(test_buf)
        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        utils:emulate_user_typing(".*") -- should search for all lines
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
        utils:async_asserts(consts.test.async_delay, async_match_pos_check, hl.matches)

        expected_matches = 3063 -- Only 138 of them have some sort of content
        func_helpers:reset_open_buf(test_buf)
        utils:emulate_user_typing(".") -- should search for all lines
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
        utils:async_asserts(consts.test.async_delay, async_match_pos_check, hl.matches)
    end)

    it('properly applies the match word mode for both on and off', function ()
        local test_buf = "c_buffer.c"
        local hl = scout.highlighter
        func_helpers:reset_open_buf(test_buf)

        -- without match word: "node" appears as substring in words like "nodeNext", "nodePrev"
        local expected_matches = 39
        utils:emulate_user_typing("node")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        -- enable match word: only standalone "node" occurrences
        utils:keycodes_user_keypress(def_keymaps.word_toggle)
        expected_matches = 26
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_WORD_MODE, true)

        -- disable match word: back to all occurrences
        utils:keycodes_user_keypress(def_keymaps.word_toggle)
        expected_matches = 39
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
        utils:async_asserts(consts.test.async_delay, async_mode_assert, scout, MATCH_WORD_MODE, false)
    end)

    it('adjusts search results when a mode toggles on and off', function ()
        local test_buf = "c_buffer.c"
        local hl = scout.highlighter
        local expected_matches = 5
        func_helpers:reset_search_bar()
        func_helpers:reset_open_buf(test_buf)
        utils:emulate_user_typing("compare")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        expected_matches = 3
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        expected_matches = 5
        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        func_helpers:reset_search_bar()
        utils:emulate_user_typing("Compare")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.case_sensitive_toggle)
        expected_matches = 2
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        test_buf = "lua_buffer.lua"
        expected_matches = 1
        func_helpers:reset_search_bar()
        func_helpers:reset_open_buf(test_buf)
        utils:emulate_user_typing("[\"app_name\"]")
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        expected_matches = 610
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)

        utils:keycodes_user_keypress(def_keymaps.pattern_toggle)
        expected_matches = 1
        utils:async_asserts(consts.test.async_delay, async_match_check, hl, expected_matches)
    end)
end)
