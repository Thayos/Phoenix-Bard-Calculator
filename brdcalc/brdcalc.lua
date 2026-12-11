addon.name      = 'brdcalc'
addon.author    = 'PhoenixBRD'
addon.version   = '1.5'
addon.desc      = 'Phoenix XI 75-Era Pre-WotG Bard Song & Debuff Calculator'
addon.link      = 'https://phoenix-xi.com'

require('common')
local imgui = require('imgui')

--------------------------------------------------------------------------------
-- State & Settings
--------------------------------------------------------------------------------
local state = {
    is_open         = { true },

    -- Skills & Stats
    singing_skill   = { 276 },
    wind_skill      = { 276 },
    string_skill    = { 276 },
    chr_base        = { 72 },
    chr_bonus       = { 0 },
    macc_bonus      = { 0 },

    -- Instrument & Merits
    inst_type       = { 0 }, -- 0 = Wind, 1 = String, 2 = None (Voice Only)
    inst_bonus      = { 2 }, -- +0 to +4
    duration_bonus  = { 0 }, -- % duration bonus gear (e.g. 10 for +10%)
    merit_minuet    = { 0 }, -- 0 to 5 (+1 Att per merit)
    merit_minne     = { 0 }, -- 0 to 5 (+1 Def per merit)
    merit_madrigal  = { 0 }, -- 0 to 5 (+1 Acc per merit)
    merit_lullaby   = { 0 }, -- 0 to 5 (+5 M.Acc per merit)

    -- Job Abilities (Pre-WotG Level 75)
    soul_voice      = { false },
    nightingale     = { false },
    troubadour      = { false },

    -- Active Songs (Slot 1 & Slot 2)
    song1_idx       = { 1 },
    song2_idx       = { 9 },

    -- Debuff Target Settings
    debuff_idx      = { 1 },
    mob_level       = { 82 },
    mob_chr         = { 70 },
    mob_meva_bonus  = { 0 },
}

local inst_types = { 'Wind Instrument', 'String Instrument', 'None (Voice Only)' }

--------------------------------------------------------------------------------
-- Presets (75-Era Phoenix XI Gear & Testing Setups)
--------------------------------------------------------------------------------
local function apply_preset(preset_id)
    if preset_id == 'naked75' then
        state.singing_skill[1]  = 276
        state.wind_skill[1]     = 276
        state.string_skill[1]   = 276
        state.chr_base[1]       = 72
        state.chr_bonus[1]      = 0
        state.macc_bonus[1]     = 0
        state.inst_type[1]      = 0
        state.inst_bonus[1]     = 0
        state.duration_bonus[1] = 0
    elseif preset_id == 'melee75' then
        state.singing_skill[1]  = 312
        state.wind_skill[1]     = 318
        state.string_skill[1]   = 276
        state.chr_base[1]       = 72
        state.chr_bonus[1]      = 23
        state.macc_bonus[1]     = 5
        state.inst_type[1]      = 0
        state.inst_bonus[1]     = 2
        state.duration_bonus[1] = 10
        state.song1_idx[1]      = 4  -- Valor Minuet IV
        state.song2_idx[1]      = 10 -- Blade Madrigal
    elseif preset_id == 'debuff75' then
        state.singing_skill[1]  = 315
        state.wind_skill[1]     = 324
        state.string_skill[1]   = 295
        state.chr_base[1]       = 72
        state.chr_bonus[1]      = 46
        state.macc_bonus[1]     = 25
        state.inst_type[1]      = 0
        state.inst_bonus[1]     = 2
        state.duration_bonus[1] = 10
        state.debuff_idx[1]     = 1  -- Foe Lullaby
    elseif preset_id == 'march75' then
        state.singing_skill[1]  = 305
        state.wind_skill[1]     = 310
        state.string_skill[1]   = 276
        state.chr_base[1]       = 72
        state.chr_bonus[1]      = 18
        state.macc_bonus[1]     = 0
        state.inst_type[1]      = 0
        state.inst_bonus[1]     = 2
        state.duration_bonus[1] = 10
        state.song1_idx[1]      = 12 -- Victory March
        state.song2_idx[1]      = 11 -- Advancing March
    end
end

--------------------------------------------------------------------------------
-- Exact Phoenix XI Enhancing Song Database (Merged songPTable + Module Patch)
--------------------------------------------------------------------------------
local enhancing_songs = {
    -- Minuets
    { name = 'Valor Minuet I',         stat = 'Attack / R.Attack', unit = '',        mode = 'standard', base = 5,  sreq = 50,  div = 6.0,   cap = 16, mult = 2.5,  merit = 'minuet',   sv = true  },
    { name = 'Valor Minuet II',        stat = 'Attack / R.Attack', unit = '',        mode = 'standard', base = 10, sreq = 85,  div = 6.0,   cap = 32, mult = 2.5,  merit = 'minuet',   sv = true  },
    { name = 'Valor Minuet III',       stat = 'Attack / R.Attack', unit = '',        mode = 'standard', base = 24, sreq = 200, div = 6.0,   cap = 48, mult = 2.5,  merit = 'minuet',   sv = true  },
    { name = 'Valor Minuet IV',        stat = 'Attack / R.Attack', unit = '',        mode = 'standard', base = 29, sreq = 300, div = 6.0,   cap = 56, mult = 2.5,  merit = 'minuet',   sv = true  },

    -- Minnes
    { name = "Knight's Minne I",       stat = 'Defense',           unit = '',        mode = 'standard', base = 5,  sreq = 0,   div = 15.0,  cap = 13, mult = 2.5,  merit = 'minne',    sv = true  },
    { name = "Knight's Minne II",      stat = 'Defense',           unit = '',        mode = 'standard', base = 6,  sreq = 0,   div = 15.0,  cap = 27, mult = 2.5,  merit = 'minne',    sv = true  },
    { name = "Knight's Minne III",     stat = 'Defense',           unit = '',        mode = 'standard', base = 10, sreq = 0,   div = 15.0,  cap = 40, mult = 2.5,  merit = 'minne',    sv = true  },
    { name = "Knight's Minne IV",      stat = 'Defense',           unit = '',        mode = 'standard', base = 12, sreq = 0,   div = 15.0,  cap = 48, mult = 2.5,  merit = 'minne',    sv = true  },

    -- Madrigals
    { name = 'Sword Madrigal',         stat = 'Accuracy',          unit = '',        mode = 'standard', base = 5,  sreq = 40,  div = 23.25, cap = 15, mult = 2.0,  merit = 'madrigal', sv = true  },
    { name = 'Blade Madrigal',         stat = 'Accuracy',          unit = '',        mode = 'standard', base = 9,  sreq = 130, div = 18.0,  cap = 30, mult = 2.0,  merit = 'madrigal', sv = true  },

    -- Marches (1024-scale Haste)
    { name = 'Advancing March',        stat = 'Magic Haste',       unit = '%',       mode = 'march',    base = 35, sreq = 200, div = 7.0,   cap = 64, mult = 16.0, merit = nil,        sv = true  },
    { name = 'Victory March',          stat = 'Magic Haste',       unit = '%',       mode = 'march',    base = 53, sreq = 300, div = 7.0,   cap = 96, mult = 16.0, merit = nil,        sv = true  },

    -- Ballads
    { name = "Mage's Ballad I",        stat = 'Refresh',           unit = ' MP/tick', mode = 'fixed',   base = 1,  mult = 1.0, sv = true  },
    { name = "Mage's Ballad II",       stat = 'Refresh',           unit = ' MP/tick', mode = 'fixed',   base = 2,  mult = 1.0, sv = true  },

    -- Paeons
    { name = "Army's Paeon I",         stat = 'Regen',             unit = ' HP/tick', mode = 'paeon',   base = 1,  sreq = 100, mult = 1.0, sv = true  },
    { name = "Army's Paeon II",        stat = 'Regen',             unit = ' HP/tick', mode = 'paeon',   base = 2,  sreq = 150, mult = 1.0, sv = true  },
    { name = "Army's Paeon III",       stat = 'Regen',             unit = ' HP/tick', mode = 'paeon',   base = 3,  sreq = 200, mult = 1.0, sv = true  },
    { name = "Army's Paeon IV",        stat = 'Regen',             unit = ' HP/tick', mode = 'paeon',   base = 4,  sreq = 250, mult = 1.0, sv = true  },
    { name = "Army's Paeon V",         stat = 'Regen',             unit = ' HP/tick', mode = 'paeon',   base = 5,  sreq = 350, mult = 1.0, sv = true  },

    -- Mambos & Preludes
    { name = 'Sheepfoe Mambo',         stat = 'Evasion',           unit = '',        mode = 'standard', base = 5,  sreq = 85,  div = 18.0,  cap = 15, mult = 2.5,  merit = nil,        sv = true  },
    { name = 'Dragonfoe Mambo',        stat = 'Evasion',           unit = '',        mode = 'standard', base = 9,  sreq = 130, div = 18.0,  cap = 23, mult = 2.5,  merit = nil,        sv = true  },
    { name = "Hunter's Prelude",       stat = 'Ranged Accuracy',   unit = '',        mode = 'standard', base = 10, sreq = 85,  div = 18.0,  cap = 15, mult = 2.0,  merit = nil,        sv = true  },
    { name = "Archer's Prelude",       stat = 'Ranged Accuracy',   unit = '',        mode = 'standard', base = 20, sreq = 130, div = 18.0,  cap = 30, mult = 2.0,  merit = nil,        sv = true  },

    -- Etudes (Exact breakpoints from enhancing_song.lua)
    { name = 'Etude Tier 1 (STR-CHR)', stat = 'Selected Stat',     unit = '',        mode = 'etude1',   base = 3,  mult = 1.0, sv = true  },
    { name = 'Etude Tier 2 (STR-CHR)', stat = 'Selected Stat',     unit = '',        mode = 'etude2',   base = 12, mult = 1.0, sv = true  },

    -- Carols, Enmity Songs & Mazurka
    { name = 'Elemental Carol I',      stat = 'Elemental Resist',  unit = '',        mode = 'standard', base = 20, sreq = 200, div = 10.0,  cap = 40, mult = 5.0,  merit = nil,        sv = true  },
    { name = 'Foe Sirvente',           stat = 'Enmity + (Merit)',  unit = '%',       mode = 'sirvente', base = 0,  mult = 1.0, sv = true  },
    { name = "Adventurer's Dirge",     stat = 'Enmity - (Merit)',  unit = '',        mode = 'dirge',    base = 0,  mult = 0.0, sv = true  },
    { name = 'Raptor Mazurka',         stat = 'Movement Speed',    unit = '%',       mode = 'fixed',    base = 12, mult = 0.0, sv = false },
    { name = 'Chocobo Mazurka',        stat = 'Movement Speed',    unit = '%',       mode = 'fixed',    base = 24, mult = 0.0, sv = false },
}

--------------------------------------------------------------------------------
-- Pre-WotG Enfeebling Song Database (From enfeebling_song.lua)
--------------------------------------------------------------------------------
local enfeebling_songs = {
    { name = 'Foe Lullaby',            type = 'lullaby',  base = 1,    cap = 1,    dur = 30,  innate_macc = 0   },
    { name = 'Horde Lullaby',          type = 'lullaby',  base = 1,    cap = 1,    dur = 30,  innate_macc = 0   },
    { name = 'Battlefield Elegy',      type = 'elegy',    base = 2500, cap = 5000, dur = 120, innate_macc = 0   },
    { name = 'Carnage Elegy',          type = 'elegy',    base = 5000, cap = 5000, dur = 180, innate_macc = 0   },
    { name = 'Magic Finale',           type = 'finale',   base = 1,    cap = 1,    dur = 0,   innate_macc = 175 },
    { name = 'Foe Requiem I',          type = 'requiem',  base = 1,    cap = 300,  dur = 64,  innate_macc = 0   },
    { name = 'Foe Requiem II',         type = 'requiem',  base = 2,    cap = 300,  dur = 80,  innate_macc = 0   },
    { name = 'Foe Requiem III',        type = 'requiem',  base = 3,    cap = 300,  dur = 96,  innate_macc = 0   },
    { name = 'Foe Requiem IV',         type = 'requiem',  base = 4,    cap = 300,  dur = 112, innate_macc = 0   },
    { name = 'Foe Requiem V',          type = 'requiem',  base = 5,    cap = 300,  dur = 128, innate_macc = 0   },
    { name = 'Foe Requiem VI',         type = 'requiem',  base = 6,    cap = 300,  dur = 144, innate_macc = 0   },
    { name = 'Elemental Threnody',     type = 'threnody', base = 50,   cap = 95,   dur = 60,  innate_macc = 0   },
}

--------------------------------------------------------------------------------
-- Calculation Helpers (Exact Phoenix Server Order of Operations)
--------------------------------------------------------------------------------
local function get_combined_skill()
    local sing = state.singing_skill[1]
    if state.inst_type[1] == 0 then
        return sing + state.wind_skill[1]
    elseif state.inst_type[1] == 1 then
        return sing + state.string_skill[1]
    else
        return sing -- Voice Only: server excludes instrument skill
    end
end

local function get_effective_inst_bonus()
    if state.inst_type[1] == 2 then
        return 0
    end
    return state.inst_bonus[1]
end

local function get_total_chr()
    return state.chr_base[1] + state.chr_bonus[1]
end

local function calc_enhancing_song(song)
    local skill = get_combined_skill()
    local boost = get_effective_inst_bonus()
    local power = song.base

    if song.mode == 'standard' or song.mode == 'march' then
        -- 1. Skill scaling
        if skill > song.sreq then
            power = math.floor(song.base + (skill - song.sreq) / song.div)
        end
        -- 2. Apply base potency cap BEFORE instrument boost & merits
        if power > song.cap then
            power = song.cap
        end
        -- 3. Apply instrument multiplier (e.g. boost * 2.5 floored)
        power = math.floor(power + boost * song.mult)
        -- 4. Apply Group 1 Merits
        if song.merit == 'minuet' then
            power = math.floor(power + state.merit_minuet[1])
        elseif song.merit == 'minne' then
            power = math.floor(power + state.merit_minne[1])
        elseif song.merit == 'madrigal' then
            power = math.floor(power + state.merit_madrigal[1])
        end

    elseif song.mode == 'etude1' then
        local bonus = 0
        if skill >= 450 then bonus = 6
        elseif skill >= 397 then bonus = 5
        elseif skill >= 343 then bonus = 4
        elseif skill >= 289 then bonus = 3
        elseif skill >= 236 then bonus = 2
        elseif skill >= 182 then bonus = 1
        end
        power = math.floor(song.base + bonus + boost * song.mult)

    elseif song.mode == 'etude2' then
        local bonus = 0
        if skill >= 475 then bonus = 3
        elseif skill >= 446 then bonus = 2
        elseif skill >= 417 then bonus = 1
        end
        power = math.floor(song.base + bonus + boost * song.mult)

    elseif song.mode == 'paeon' then
        if skill > song.sreq then
            power = song.base + 1
        end
        power = math.floor(power + boost * song.mult)

    elseif song.mode == 'fixed' then
        power = math.floor(song.base + boost * song.mult)

    elseif song.mode == 'sirvente' then
        power = math.floor(boost * song.mult)

    elseif song.mode == 'dirge' then
        power = 0
    end

    -- 5. Soul Voice doubles potency
    if song.sv and state.soul_voice[1] then
        power = math.floor(power * 2)
    end

    -- Format display value
    local display_val = ''
    if song.mode == 'march' then
        local bp = math.floor((power / 1024) * 10000)
        display_val = string.format('+%.2f%%', bp / 100)
    elseif song.mode == 'sirvente' then
        display_val = string.format('+%d%% (+5%%/merit)', power)
    elseif song.mode == 'dirge' then
        display_val = '-3 Enmity/merit'
    else
        display_val = string.format('+%d%s', power, song.unit)
    end

    -- Duration calculation (enhancing_song.lua)
    local duration = 120
    duration = math.floor(duration * ((boost * 0.1) + (state.duration_bonus[1] / 100) + 1))
    if not song.sv and state.soul_voice[1] then
        duration = math.floor(duration * 2)
    end
    if state.troubadour[1] then
        duration = math.floor(duration * 2)
    end

    return display_val, duration
end

local function calc_enfeebling_song(song)
    local skill = get_combined_skill()
    local boost = get_effective_inst_bonus()

    -- Potency (enfeebling_song.lua)
    local power = song.base
    if song.type == 'requiem' then
        local gear_add = math.max(0, math.min(20, boost - 1))
        power = power + gear_add
    elseif song.type == 'elegy' then
        power = power + math.floor(boost * 25.6) * 10000 / 1024
    elseif song.type == 'threnody' then
        power = power + boost * 5
    end

    if (song.type == 'elegy' or song.type == 'requiem' or song.type == 'threnody') and state.soul_voice[1] then
        power = power * 2
    end
    power = math.floor(math.max(0, math.min(song.cap, power)))

    -- Duration
    local duration = song.dur
    if duration > 0 then
        duration = math.floor(duration * (1 + (boost / 10) + (state.duration_bonus[1] / 100)))
        if state.troubadour[1] then
            duration = math.floor(duration * 2)
        end
    end

    -- Magic Accuracy vs Level-Scaled Mob MEVA
    local macc = skill + state.macc_bonus[1] + song.innate_macc
    if song.type == 'finale' then
        macc = macc + boost * 5
    elseif song.type == 'lullaby' then
        macc = macc + (state.merit_lullaby[1] * 5)
    end

    local d_chr = get_total_chr() - state.mob_chr[1]
    if d_chr > 0 then
        macc = macc + math.floor(d_chr * 0.5)
    else
        macc = macc + d_chr
    end

    local mob_lvl = state.mob_level[1]
    local base_meva = math.floor(mob_lvl * 3.8 + (mob_lvl > 75 and (mob_lvl - 75) * 18 or 0))
    local total_meva = base_meva + state.mob_meva_bonus[1]

    local diff = macc - total_meva
    local hit_rate = 50
    if diff >= 0 then
        hit_rate = math.min(95, 50 + math.floor(diff * 0.5))
    else
        hit_rate = math.max(5, 50 + math.floor(diff * 0.5))
    end

    return power, duration, macc, total_meva, hit_rate
end

local function format_time(sec)
    local m = math.floor(sec / 60)
    local s = sec % 60
    return string.format('%d:%02d', m, s)
end

--------------------------------------------------------------------------------
-- Theme Styling (Phoenix XI Dark Ember Palette)
--------------------------------------------------------------------------------
local function push_theme()
    imgui.PushStyleColor(ImGuiCol_WindowBg,         { 0.07, 0.08, 0.11, 0.96 })
    imgui.PushStyleColor(ImGuiCol_ChildBg,          { 0.10, 0.12, 0.16, 0.95 })
    imgui.PushStyleColor(ImGuiCol_TitleBg,          { 0.14, 0.08, 0.06, 1.00 })
    imgui.PushStyleColor(ImGuiCol_TitleBgActive,    { 0.55, 0.20, 0.08, 1.00 })
    imgui.PushStyleColor(ImGuiCol_FrameBg,          { 0.14, 0.17, 0.22, 1.00 })
    imgui.PushStyleColor(ImGuiCol_FrameBgHovered,   { 0.22, 0.26, 0.34, 1.00 })
    imgui.PushStyleColor(ImGuiCol_Button,           { 0.65, 0.24, 0.09, 1.00 })
    imgui.PushStyleColor(ImGuiCol_ButtonHovered,    { 0.80, 0.30, 0.12, 1.00 })
    imgui.PushStyleColor(ImGuiCol_Header,           { 0.55, 0.20, 0.08, 0.85 })
    imgui.PushStyleColor(ImGuiCol_HeaderHovered,    { 0.70, 0.26, 0.10, 0.95 })
    imgui.PushStyleColor(ImGuiCol_CheckMark,        { 0.95, 0.45, 0.18, 1.00 })
end

local function pop_theme()
    imgui.PopStyleColor(11)
end

--------------------------------------------------------------------------------
-- Ashita Events
--------------------------------------------------------------------------------
ashita.events.register('command', 'brdcalc_command', function(e)
    local args = e.command:args()
    if #args == 0 then return end
    local cmd = string.lower(args[1])
    if cmd == '/brdcalc' or cmd == '/brd' then
        state.is_open[1] = not state.is_open[1]
        e.blocked = true
    end
end)

ashita.events.register('d3d_present', 'brdcalc_present', function()
    if not state.is_open[1] then return end

    push_theme()
    imgui.SetNextWindowSize({ 700, 600 }, ImGuiCond_FirstUseEver)

    if imgui.Begin('Phoenix XI BRD Calculator (75-Era Pre-WotG)##brdcalc', state.is_open) then
        -- Top Row 1: Combined Skill & Total CHR Readout on its own line
        imgui.TextColored({ 1.0, 0.75, 0.30, 1.0 }, string.format('Combined Skill: %d   |   Total CHR: %d', get_combined_skill(), get_total_chr()))

        -- Top Row 2: Gear & Skill Presets on a separate line
        imgui.Text('Presets:')
        imgui.SameLine()
        if imgui.Button('75 Naked (276)') then apply_preset('naked75') end
        imgui.SameLine()
        if imgui.Button('75 Melee (+2)') then apply_preset('melee75') end
        imgui.SameLine()
        if imgui.Button('75 Debuff (+2)') then apply_preset('debuff75') end
        imgui.SameLine()
        if imgui.Button('75 March (+2)') then apply_preset('march75') end

        imgui.Separator()

        -- Left Pane: Skills, Instrument & Merits
        imgui.BeginChild('LeftPane', { 330, 0 }, ImGuiChildFlags_Borders or 1)
        imgui.TextColored({ 0.95, 0.55, 0.25, 1.0 }, '1. SKILLS & INSTRUMENT')
        imgui.Separator()

        imgui.PushItemWidth(130)
        imgui.InputInt('Singing Skill', state.singing_skill)
        imgui.InputInt('Wind Skill', state.wind_skill)
        imgui.InputInt('String Skill', state.string_skill)
        imgui.InputInt('CHR Base', state.chr_base)
        imgui.InputInt('CHR +', state.chr_bonus)
        imgui.InputInt('Song M.Acc +', state.macc_bonus)

        imgui.Spacing()
        if imgui.BeginCombo('Instrument Slot', inst_types[state.inst_type[1] + 1]) then
            for i = 0, #inst_types - 1 do
                local selected = (state.inst_type[1] == i)
                if imgui.Selectable(inst_types[i + 1], selected) then
                    state.inst_type[1] = i
                end
                if selected then imgui.SetItemDefaultFocus() end
            end
            imgui.EndCombo()
        end

        imgui.SliderInt('Song +Bonus', state.inst_bonus, 0, 4)
        imgui.InputInt('Duration +% Gear', state.duration_bonus)
        imgui.PopItemWidth()

        imgui.Spacing()
        imgui.TextColored({ 0.95, 0.55, 0.25, 1.0 }, '2. GROUP 1 MERITS & JAs')
        imgui.Separator()
        imgui.PushItemWidth(110)
        imgui.SliderInt('Minuet Merits', state.merit_minuet, 0, 5)
        imgui.SliderInt('Minne Merits', state.merit_minne, 0, 5)
        imgui.SliderInt('Madrigal Merits', state.merit_madrigal, 0, 5)
        imgui.SliderInt('Lullaby Merits', state.merit_lullaby, 0, 5)
        imgui.PopItemWidth()

        imgui.Spacing()
        imgui.Checkbox('Soul Voice (2x Potency)', state.soul_voice)
        imgui.Checkbox('Nightingale (-50% Cast/Recast)', state.nightingale)
        imgui.Checkbox('Troubadour (2x Duration)', state.troubadour)
        imgui.EndChild()

        imgui.SameLine()

        -- Right Pane: Active Songs & Debuffs
        imgui.BeginChild('RightPane', { 0, 0 }, ImGuiChildFlags_Borders or 1)
        imgui.TextColored({ 0.95, 0.55, 0.25, 1.0 }, '3. ACTIVE ENHANCING SONGS')
        imgui.Separator()

        imgui.PushItemWidth(210)
        -- Song 1 Selector
        if imgui.BeginCombo('Song 1', enhancing_songs[state.song1_idx[1]].name) then
            for i, s in ipairs(enhancing_songs) do
                local selected = (state.song1_idx[1] == i)
                if imgui.Selectable(s.name .. '##s1', selected) then
                    state.song1_idx[1] = i
                end
                if selected then imgui.SetItemDefaultFocus() end
            end
            imgui.EndCombo()
        end

        -- Song 2 Selector
        if imgui.BeginCombo('Song 2', enhancing_songs[state.song2_idx[1]].name) then
            for i, s in ipairs(enhancing_songs) do
                local selected = (state.song2_idx[1] == i)
                if imgui.Selectable(s.name .. '##s2', selected) then
                    state.song2_idx[1] = i
                end
                if selected then imgui.SetItemDefaultFocus() end
            end
            imgui.EndCombo()
        end
        imgui.PopItemWidth()

        local s1 = enhancing_songs[state.song1_idx[1]]
        local s2 = enhancing_songs[state.song2_idx[1]]
        local val1, dur1 = calc_enhancing_song(s1)
        local val2, dur2 = calc_enhancing_song(s2)

        local cast_time = state.nightingale[1] and 4.0 or 8.0
        local recast_time = state.nightingale[1] and 12.0 or 24.0

        imgui.Spacing()
        imgui.TextColored({ 0.45, 0.90, 0.55, 1.0 }, string.format('Song 1: %s -> %s (%s)', s1.stat, val1, format_time(dur1)))
        imgui.TextColored({ 0.45, 0.90, 0.55, 1.0 }, string.format('Song 2: %s -> %s (%s)', s2.stat, val2, format_time(dur2)))
        imgui.Text(string.format('Cast: %.1fs | Recast: %.1fs', cast_time, recast_time))

        imgui.Spacing()
        imgui.Separator()
        imgui.TextColored({ 0.95, 0.55, 0.25, 1.0 }, '4. DEBUFF & LAND RATE ESTIMATOR')
        imgui.Separator()

        imgui.PushItemWidth(180)
        if imgui.BeginCombo('Debuff Song', enfeebling_songs[state.debuff_idx[1]].name) then
            for i, d in ipairs(enfeebling_songs) do
                local selected = (state.debuff_idx[1] == i)
                if imgui.Selectable(d.name .. '##db', selected) then
                    state.debuff_idx[1] = i
                end
                if selected then imgui.SetItemDefaultFocus() end
            end
            imgui.EndCombo()
        end
        imgui.PopItemWidth()

        imgui.PushItemWidth(110)
        imgui.InputInt('Target Level', state.mob_level)
        imgui.InputInt('Target CHR', state.mob_chr)
        imgui.InputInt('Target MEVA +', state.mob_meva_bonus)
        imgui.PopItemWidth()

        local db = enfeebling_songs[state.debuff_idx[1]]
        local d_pow, d_dur, d_macc, d_meva, d_hit = calc_enfeebling_song(db)

        imgui.Spacing()
        if db.type == 'elegy' then
            imgui.TextColored({ 0.40, 0.80, 1.0, 1.0 }, string.format('Slow Potency: %.2f%% | Duration: %s', d_pow / 100, format_time(d_dur)))
        elseif db.type == 'requiem' then
            imgui.TextColored({ 0.40, 0.80, 1.0, 1.0 }, string.format('DoT: %d HP/tick | Duration: %s', d_pow, format_time(d_dur)))
        elseif db.type == 'threnody' then
            imgui.TextColored({ 0.40, 0.80, 1.0, 1.0 }, string.format('Element Resist: -%d | Duration: %s', d_pow, format_time(d_dur)))
        elseif db.type == 'finale' then
            imgui.TextColored({ 0.40, 0.80, 1.0, 1.0 }, 'Effect: Dispels 1 Beneficial Status')
        else
            imgui.TextColored({ 0.40, 0.80, 1.0, 1.0 }, string.format('Sleep Duration: %s', format_time(d_dur)))
        end

        imgui.Text(string.format('Song M.Acc: %d vs Mob MEVA: %d', d_macc, d_meva))
        imgui.TextColored({ 1.0, 0.85, 0.35, 1.0 }, string.format('Estimated Land Rate: %d%%', d_hit))
        imgui.EndChild()
    end
    imgui.End()
    pop_theme()
end)
