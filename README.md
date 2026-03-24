# :mag: Nvim-Scout
A neovim searchbar with enhanced options for same-file searching

## :question: What is Nvim-Scout
Nvim-Scout is a neovim extension that enhances same-file search functionality
within neovim. Nvim-Scout adds a UI searchbar that follows you across tabs and windows
so you can always have your last search while jumping around files. It also has
different search modes that give you more control when you search for text. Once you
find what you need you can simply toggle the bar and it's hidden from view until you 
decide to search again

<div align="center">
  <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/demo/nvim-scout.gif" />
</div>

*The side window that shows how scout can resize is not part of scout but is [neotree](https://github.com/nvim-neo-tree/neo-tree.nvim)*

### Features of Nvim-Scout
- Extensible theming system — register and share your own colorschemes
- Stays out of your way when you don't need to search
- Follows through tab/window transition
- Keeps last buffer focus when swapping between windows
- Search Modes for different searching use cases
- Match indexes to show how many matches the current file holds
- Holds history of up to 100 of your last searches (in a session)
- Can grab visual mode highlighted words or phrases and search for them
- Finds the closest match to your spot in the file first
- Resizes when the window it is searching in resizes
- Blocks buffer opens and moves to searching window (good for telescope)
- Switchable focus between searchbar and buffer window being searched
- Fully customizable keymappings, theme and log settings
- More to come....

## TLDR
Use this config and reference the [Default Keymaps](#default-keymaps) for the
quickest setup. (Tested on NVIM v0.11.4)

```lua
return {
    "ericspiddev/nvim-scout",
    opts = {}
}
```

## :blue_book: Nvim-Scout Table of Contents
- [Getting Started](#rocket-getting-started)
- [Nvim Scout Default Keymaps](#abcd-nvim-scout-default-keymaps)
- [Nvim Scout Search Modes](#gear-nvim-scout-search-modes)
- [Nvim Scout Search History](#book-nvim-scout-search-history)
- [Nvim Scout Colorschemes](#art-nvim-scout-colorschemes)
- [Nvim Scout Full Config](#wrench-nvim-scout-full-config)


## :rocket: Getting Started
Installing this plugin is done via lazy and all testing for this
extension was done on NVIM v0.11.4. It may work for earlier versions
but that is untested

NOTE: as of right now no packer support is planned as the project has been
deemed deprecated if other methods are needed for installing please make
an issue


### Configuring Nvim-Scout
For customizing your application further then a minimal customization the config
can look something like this. Each section of configuration is represented in the
config below. For examples with all of the enums see the full default config

```lua
return {
    "ericspiddev/nvim-scout",
    opts = function()
        local config_options = require('nvim-scout.config.config_options') -- access to enums
        return {
            logging = {
                level = config_options.scout_log_level.WARNING
            },
            search = {
                size = config_options.scout_sizes.LARGE
            },
            keymaps = {
                toggle_search = "<leader>?",
                next_entry = "<UP>",
            },
            theme = {
                border_type = config_options.border_types.ASCII,
                colorscheme = "onedark"
            }
        }
    end,
}
```

## :abcd: Nvim-Scout Default Keymaps
For those who don't care and just want to get started using it. Copy the minimal
config above and use the default keymappings to get started happy searching!
*(Locality defines where the keypress takes effect Scout refers to when the searchbar
is the current nvim buffer)*
| Keymap | Mode | Config Var | Action | Locality |
| --- | --- |--- | --- |--- |
| / | n | toggle_search | Toggles the searchbar | Global |
| f | n | toggle_focus | Toggles focus between searchbar and buffer | Global |
| # | n | search_curr_word | Grab current word and move it to searchbar | Global |
| # | v | search_curr_word | Grab current selection and move it to searchbar | Global |
| n | n | next_result | Go to the next match of the current search | Scout |
| N | n | prev_result | Go to the previous match of the current search | Scout |
| c | n | clear_search | Clear searchbar contents | Scout |
| \<UP\> | n | prev_history | Move forward through history | Scout |
| \<DOWN\> | n | next_history | Move backward through history | Scout |
| \<leader\>c| n | case_sensitive |Toggle Match Case Mode | Scout |
| \<leader\>r| n | pattern_toggle |Toggle Lua Pattern Mode | Scout |

For changing these mappings see the example config above and the full config section below.

## :gear: Nvim-Scout Search Modes
A variety of search modes can be toggled on and off while using Scout. The details
of those modes are laid out below

### <ins>Match Case</ins>
Only highlight matches that have the exact case specifed in the
contents of the searchbar if this mode is off all searchs are case insensitive

<div align="center">
  <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/modes/match-case.gif" />
</div>


### <ins>Lua Pattern</ins> 
This mode allows you to search your buffer using Lua's Pattern engine. If you
are not familiar with those I recommend reading this [section](https://www.lua.org/pil/20.2.html)
in the free book *Programming in Lua*. Some quick examples are as follows:

<div align="center">
  <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/modes/lua-pattern.gif" />
</div>


<ins>Extra Lua Pattern Examples</ins>
1. `[node]` - highlights any of the letters n, o, d or e at any point in the buffer
2. `test.*` - highlights "test" and anything after it on the same line
3. `%u` - find all upper case letters in a file

There are many more patterns that can be a lot more useful and they all can be used in
nvim-scout's lua pattern mode. Any invalid pattern will display "Invalid Pattern" in the
searchbar text and pattern captures are disabled for scout.


## :book: Nvim-Scout Search History
Scout allows you to look back at up to 100 of your last searches within a session.
Currently persistent history is not an option so leaving a session resets your history
By using the `prev_history` and `next_history` you can iterate through searches you've
made. It's important to know that until you search something it is not added to the history
list. Something is considered "searched" when you press the `next_result` or `prev_results`
keys with some text in the search bar. Doing so adds it to the history list and it can then
be navigated too using `prev_history` and `next_history`

<div align="center">
  <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/history/history.gif" />
</div>

## :art: Nvim-Scout Colorschemes
Scout comes with the option to use either premade colorschemes or create your own
A colorscheme is a table of `vim.api.keyset.highlight` objects that can set various
colors and styles within scout. The resulting table has each key passed in to the
`nvim_set_hl` call so for all supported options see the neovim documentation [here](https://neovim.io/doc/user/api/#nvim_set_hl()).
As an example here is the default colorscheme of scout which just links to default
hl_groups in neovim.

```lua

-- Default neovim colorscheme
local default_name = "defaults"

local default = {
    search_border_color = { link="FloatBorder", default = true },
    search_title_color = { link="FloatTitle", default = true },
    mode_case_title_color = { link="WarningMsg", default = true },
    mode_case_border_color = { link="FloatBorder", default = true },
    mode_pat_title_color = { link="MoreMsg", default = true },
    mode_pat_border_color = { link="FloatBorder", default = true },
    mode_virt_text_color = { link="FloatTitle", default = true },
    scout_g_search_result = {link="Search", default= true},
    scout_g_selected_result = {link="CurSearch", default= true}
}

Scout_Colorscheme:register_colorscheme(default_name, default)
```


For a colorscheme that defines it's own colors checkout out the
[onedark colorscheme](https://github.com/ericspiddev/nvim-scout/blob/master/lua/nvim-scout/themes/colorschemes/onedark.lua)
The location of the colorscheme at the moment is required to be in the same path
that `onedark.lua` and `default.lua` are found (`nvim-scout/lua/nvim-scout/themes/colorschemes/`)
but adding a more friendly place for themes to be located is on the road map.

### Colorscheme Variable Mappings

<div align="center">

| Variable | Descripiton |
| --- | ---|
| search_border_color | The border of the searchbar |
|search_title_color | The color of the Search title in the searchbar|
|mode_case_title_color | The "Match Case" text color|
|mode_case_border_color | The color of "Match Case" banner border |
|mode_pat_title_color | The "Lua Pattern" text color|
|mode_pat_border_color | The color of "Lua Pattern" banne border |
|mode_virt_text_color | The "mod" on each modes banner color |
|scout_g_search_result | The highlight color of matches NOT selected|
|scout_g_selected_result | The highlight color the cursor is on |

</div>

### Community Colorschemes
Know a popular colorscheme or want to add one of your own? Contributions are welcome
please include a screenshot of what scout looks like and create an MR!

## :wrench: Nvim-Scout Full Config
The example configurations above provide a good base for different values you can
configure but they do not show the entire picture of what can be configured. This
section fully laysout all the settings you can tweak for Scout. If anything is
unclear and you'd like to learn more please create an issue. Here is the full default 
Scout config
```lua
local config_options = require('nvim-scout.config.config_options')

logging_defaults = {
    level = config_options.scout_log_level.OFF
}

search_bar_defaults = {
   size = config_options.scout_sizes.MED,
}

keymap_defaults = {
    toggle_search = '/',
    toggle_focus = 'f',
    clear_search = 'c',
    search_curr_word = '#',
    prev_result = 'N',
    next_result = 'n',
    prev_history = '<UP>',
    next_history = '<DOWN>',
    case_sensitive_toggle = '<leader>c',
    pattern_toggle = '<leader>r',
}

theme_defaults = {
    border_type = config_options.border_types.ROUNDED,
    colorscheme = "default"
}

local config = {
    defaults = {
        keymaps = keymap_defaults,
        search = search_bar_defaults,
        logging = logging_defaults,
        theme = theme_defaults,
    }
}

```

### Config Tables
As can be seen above there are 4 nested tables that make up the full config
value.
<ins> Config Tables </ins>

- `keymaps`: any keymap's key scout supports is set through here see
the defaults for these are listed above and at [default keymaps](#)
- `search`: currently just used to set the size of the searchbar (may be
merged into themes at a later time)
- `logging`: used to set the log level nvim scout will print at while running it
is not recommended to change this above `ERROR` unless you need to. `DEBUG` is especially
spammy.
- `theme`: sets the colorscheme and border type for the searchbar

To adjust any variable for those tables all you need to do is make a nested
table in the `opts` function of your configuration like shown below which
as an examples set's all of the keymaps in order of the alphabet (Not recommended
as an actual config :) )
```lua
    opts = function()
        local config_options = require('nvim-scout.config.config_options') -- access to enums
        return {
            logging = {
                level = config_options.scout_log_level.WARNING
            },
            search = {
                size = config_options.scout_sizes.LARGE
            },
            keymaps = {
                toggle_search = 'a',
                toggle_focus = 'b',
                clear_search = 'c',
                search_curr_word = 'd',
                prev_result = 'e',
                next_result = 'f',
                prev_history = 'g',
                next_history = 'h',
                case_sensitive_toggle = 'i',
                pattern_toggle = 'j',
                toggle_search = "k",
                next_entry = "l",
            },
            theme = {
                border_type = config_options.border_types.SINGLE_BAR,
                colorscheme = "new_scheme"
            }
        }
    end
```

### Config Options
Below you will find all the associated enum values that different keys in each table can
be set too. NOTE in order to use this you must include the line
`local config_options = require('nvim-scout.config.config_options')` at the top of your
opts function so you can access each entry with a `config_options.<ENUM_NAME>`.

#### Search Enums
*scout_sizes*: applies to the `search.size` variable
*Note that each percentage is in width of the current window size and resizes
dynamically*

<div align="center">

| Enum | Width % |
| --- | --- |
| XS | 15% |
| SMALL | 20% |
| MED | 25% |
| LARGE | 30% |
| XL | 50% |
| FULL | 100% |

</div>


#### Theme Enums
*border_types*: applies to the `themes.border` variable

<div align="center">


| Enum | Border Style |
| --- | --- |
| SINGLE_BAR | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/single_bar.png" /> |
| DOUBLE_BAR | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/double_bar.png" />|
| ROUNDED | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/rounded.png" />|
| THICK | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/thick.png" />|
| ASCII | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/ascii.png" />|
| MINIMAL | <img src="https://raw.githubusercontent.com/ericspiddev/nvim-scout/images/v1/borders/minimal.png" />|

</div>


#### Logger Enums
*scout_log_level*: applies to the `logging.level` variable


<div align="center">


| Enum | Debug Level |
| --- | --- |
|DEBUG| Print all Scout logging messages |
| INFO | Print all Scout logging messages info or above |
| WARNING | Print all Scout logging messages warning or above |
| ERROR | Print only Scout logging erorr messages |
| OFF | Disable all Scout logging messages|


</div>
