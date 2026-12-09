addon.name      = 'brdcalc';
addon.author    = 'thayos';
addon.version   = '1.1.0';
addon.desc      = 'Pre-WotG 75-Cap Bard Song Potency, Duration & Debuff Calculator';
addon.link      = 'https://github.com/Thayos/Phoenix-Bard-Calculator/tree/main';

require('common');
local imgui = require('imgui');

local ui = {
    is_open = { true },
    active_tab = 1,
    theme = 1, -- 1 = PhoenixTracker, 2 = Classic

    sing_skill   = { 291 },
    wind_skill   = { 291 },
    string_skill = { 276 },
    base_chr     = { 70 },
    plus_chr     = { 25 },
    dur_gear     = { 0 },
    soul_voice   = { false },
    troubadour   = { false },
    nightingale  = { false },

    s1_song_idx  = 6,
    s1_inst_idx  = 1,
    s1_bonus     = { 2 },
    s1_merit     = { 0 },

    d1_song_idx  = 6,
    d1_inst_idx  = 1,
    d1_bonus     = { 2 },
    d1_merit     = { 0 },
    d2_song_idx  = 10,
    d2_inst_idx  = 1,
    d2_bonus     = { 2 },
    d2_merit     = { 0 },

    debuff_idx   = 1,
    debuff_inst  = 1,
    debuff_bonus = { 2 },
    macc_gear    = { 10 },
    mob_lvl      = { 80 },
    mob_chr      = { 75 }
};

local INST_TYPES = { 'Wind Instrument', 'String Instrument', 'None (Voice Only)' };

local GEAR_PRESETS = {
    { label = 'Naked 75',    sing = 276, wind = 276, str = 276, chr = 0,  inst = 1, bonus = 0, macc = 0  },
    { label = '+2 Wind',     sing = 291, wind = 291, str = 276, chr = 25, inst = 1, bonus = 2, macc = 10 },
    { label = '+2 Harp',     sing = 291, wind = 276, str = 291, chr = 20, inst = 2, bonus = 2, macc = 10 },
    { label = 'Gjallarhorn', sing = 301, wind = 301, str = 276, chr = 35, inst = 1, bonus = 2, macc = 25 },
    { label = 'Max +CHR',    sing = 296, wind = 296, str = 286, chr = 65, inst = 1, bonus = 2, macc = 35 }
};

local ENHANCING_SONGS = {
    { name = "Mage's Ballad",     unit = 'MP/tick',    base = 1,   sreq = 0,   cap = 1,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Mage's Ballad II",  unit = 'MP/tick',    base = 2,   sreq = 0,   cap = 2,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Valor Minuet",      unit = 'Attack',     base = 5,   sreq = 50,  cap = 32,   mult = 3,   div = 4.3, merit = 'minuet'   },
    { name = "Valor Minuet II",   unit = 'Attack',     base = 10,  sreq = 100, cap = 64,   mult = 6,   div = 3.9, merit = 'minuet'   },
    { name = "Valor Minuet III",  unit = 'Attack',     base = 24,  sreq = 200, cap = 96,   mult = 9,   div = 3.5, merit = 'minuet'   },
    { name = "Valor Minuet IV",   unit = 'Attack',     base = 31,  sreq = 300, cap = 112,  mult = 11,  div = 3.3, merit = 'minuet'   },
    { name = "Sword Madrigal",    unit = 'Accuracy',   base = 5,   sreq = 85,  cap = 45,   mult = 4.5, div = 18,  merit = 'madrigal' },
    { name = "Blade Madrigal",    unit = 'Accuracy',   base = 9,   sreq = 130, cap = 60,   mult = 6,   div = 18,  merit = 'madrigal' },
    { name = "Advancing March",   unit = 'Haste %',    base = 3.5, sreq = 200, cap = 9.4,  mult = 1.1, div = 7,   merit = 'none'     },
    { name = "Victory March",     unit = 'Haste %',    base = 4.3, sreq = 300, cap = 12.5, mult = 1.6, div = 7,   merit = 'none'     },
    { name = "Knight's Minne",    unit = 'Defense',    base = 8,   sreq = 0,   cap = 30,   mult = 3,   div = 10,  merit = 'minne'    },
    { name = "Knight's Minne II", unit = 'Defense',    base = 12,  sreq = 0,   cap = 69,   mult = 7,   div = 10,  merit = 'minne'    },
    { name = "Knight's Minne III",unit = 'Defense',    base = 18,  sreq = 0,   cap = 108,  mult = 11,  div = 10,  merit = 'minne'    },
    { name = "Knight's Minne IV", unit = 'Defense',    base = 30,  sreq = 0,   cap = 164,  mult = 16,  div = 10,  merit = 'minne'    },
    { name = "Sheepfoe Mambo",    unit = 'Evasion',    base = 5,   sreq = 85,  cap = 48,   mult = 5,   div = 18,  merit = 'none'     },
    { name = "Dragonfoe Mambo",   unit = 'Evasion',    base = 9,   sreq = 130, cap = 60,   mult = 6,   div = 18,  merit = 'none'     },
    { name = "Hunter's Prelude",  unit = 'Ranged Acc', base = 10,  sreq = 85,  cap = 45,   mult = 4.5, div = 18,  merit = 'none'     },
    { name = "Archer's Prelude",  unit = 'Ranged Acc', base = 20,  sreq = 130, cap = 60,   mult = 6,   div = 18,  merit = 'none'     },
    { name = "Army's Paeon",      unit = 'HP/tick',    base = 1,   sreq = 0,   cap = 1,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Army's Paeon II",   unit = 'HP/tick',    base = 2,   sreq = 150, cap = 3,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Army's Paeon III",  unit = 'HP/tick',    base = 3,   sreq = 200, cap = 4,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Army's Paeon IV",   unit = 'HP/tick',    base = 4,   sreq = 250, cap = 5,    mult = 1,   div = 0,   merit = 'none'     },
    { name = "Army's Paeon V",    unit = 'HP/tick',    base = 5,   sreq = 350, cap = 7,    mult = 1,   div = 0,   merit = 'none'     }
};

local DEBUFF_SONGS = {
    { id = 'elegy2',   name = 'Carnage Elegy (Slow -50%)',    dur = 180 },
    { id = 'elegy1',   name = 'Battlefield Elegy (Slow -25%)',dur = 120 },
    { id = 'lullaby2', name = 'Horde Lullaby (AoE Sleep)',    dur = 30  },
    { id = 'lullaby1', name = 'Foe Lullaby (Single Sleep)',   dur = 30  },
    { id = 'requiem6', name = 'Foe Requiem VI (DoT 12/tick)', dur = 112 },
    { id = 'finale',   name = 'Magic Finale (Dispel)',        dur = 0   },
    { id = 'threnody', name = 'Elemental Threnody (-Res)',    dur = 60  }
};


local function push_theme()
    if ui.theme ~= 1 then
        return;
    end
    imgui.PushStyleVar(ImGuiStyleVar_WindowRounding, 6.0);
    imgui.PushStyleVar(ImGuiStyleVar_FrameRounding, 5.0);
    imgui.PushStyleVar(ImGuiStyleVar_GrabRounding, 5.0);
    imgui.PushStyleVar(ImGuiStyleVar_FrameBorderSize, 1.0);
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 12, 12 });
    imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, { 8, 7 });

    imgui.PushStyleColor(ImGuiCol_WindowBg,       { 0.10, 0.09, 0.10, 0.96 });
    imgui.PushStyleColor(ImGuiCol_TitleBg,        { 0.14, 0.12, 0.13, 1.00 });
    imgui.PushStyleColor(ImGuiCol_TitleBgActive,  { 0.16, 0.14, 0.15, 1.00 });
    imgui.PushStyleColor(ImGuiCol_Border,         { 0.25, 0.22, 0.24, 0.80 });
    imgui.PushStyleColor(ImGuiCol_FrameBg,        { 0.15, 0.14, 0.15, 1.00 });
    imgui.PushStyleColor(ImGuiCol_FrameBgHovered, { 0.22, 0.20, 0.21, 1.00 });
    imgui.PushStyleColor(ImGuiCol_FrameBgActive,  { 0.28, 0.24, 0.26, 1.00 });
    imgui.PushStyleColor(ImGuiCol_Button,         { 0.16, 0.15, 0.16, 1.00 });
    imgui.PushStyleColor(ImGuiCol_ButtonHovered,  { 0.24, 0.21, 0.22, 1.00 });
    imgui.PushStyleColor(ImGuiCol_ButtonActive,   { 0.78, 0.34, 0.34, 1.00 });
    imgui.PushStyleColor(ImGuiCol_Header,         { 0.16, 0.14, 0.15, 1.00 });
    imgui.PushStyleColor(ImGuiCol_HeaderHovered,  { 0.22, 0.19, 0.20, 1.00 });
    imgui.PushStyleColor(ImGuiCol_HeaderActive,   { 0.26, 0.22, 0.24, 1.00 });
    imgui.PushStyleColor(ImGuiCol_Separator,      { 0.24, 0.21, 0.23, 0.80 });
end

local function pop_theme()
    if ui.theme ~= 1 then
        return;
    end
    imgui.PopStyleColor(14);
    imgui.PopStyleVar(6);
end

local function get_accent_colors()
    if ui.theme == 1 then
        return { 0.78, 0.34, 0.34, 1.00 }, { 0.84, 0.40, 0.40, 1.00 }, { 1.00, 1.00, 1.00, 1.00 };
    else
        return { 0.22, 0.74, 0.97, 1.00 }, { 0.30, 0.80, 1.00, 1.00 }, { 0.05, 0.08, 0.12, 1.00 };
    end
end

local function draw_toggle_pill(label, state_tbl, width)
    local btn_col, hov_col, txt_col = get_accent_colors();
    if state_tbl[1] then
        imgui.PushStyleColor(ImGuiCol_Button, btn_col);
        imgui.PushStyleColor(ImGuiCol_ButtonHovered, hov_col);
        imgui.PushStyleColor(ImGuiCol_Text, txt_col);
        if imgui.Button(label, { width, 26 }) then
            state_tbl[1] = false;
        end
        imgui.PopStyleColor(3);
    else
        if imgui.Button(label, { width, 26 }) then
            state_tbl[1] = true;
        end
    end
end

local function draw_kv_row(label, value, val_color)
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, label);
    local text_w = imgui.CalcTextSize(value);
    local avail_w = imgui.GetContentRegionAvail();
    imgui.SameLine(imgui.GetCursorPosX() + avail_w - text_w);
    if val_color then
        imgui.TextColored(val_color, value);
    else
        imgui.Text(value);
    end
end

local function round1(num)
    return math.floor(num * 10 + 0.5) / 10;
end

local function format_duration(sec)
    if sec <= 0 then
        return 'Instant';
    end
    local m = math.floor(sec / 60);
    local s = sec % 60;
    return string.format('%dm %ds (%ds)', m, s, sec);
end

local function apply_preset(p)
    ui.sing_skill[1]   = p.sing;
    ui.wind_skill[1]   = p.wind;
    ui.string_skill[1] = p.str;
    ui.base_chr[1]     = 70;
    ui.plus_chr[1]     = p.chr;
    ui.s1_inst_idx     = p.inst;
    ui.s1_bonus[1]     = p.bonus;
    ui.d1_inst_idx     = p.inst;
    ui.d1_bonus[1]     = p.bonus;
    ui.debuff_inst     = p.inst;
    ui.debuff_bonus[1] = p.bonus;
    ui.macc_gear[1]    = p.macc;
end

local function calc_song_potency(song_idx, inst_idx, inst_bonus, merit_lv)
    local song = ENHANCING_SONGS[song_idx] or ENHANCING_SONGS[1];
    local sing = ui.sing_skill[1];
    local inst_skill = (inst_idx == 1 and ui.wind_skill[1]) or (inst_idx == 2 and ui.string_skill[1]) or 0;
    local total_skill = sing + inst_skill;

    local skill_pot = song.base;
    if song.div > 0 and total_skill > song.sreq then
        skill_pot = song.base + math.floor((total_skill - song.sreq) / song.div);
    end
    local is_capped = skill_pot >= song.cap;
    if skill_pot > song.cap then
        skill_pot = song.cap;
    end

    local eff_bonus = (inst_idx == 3) and 0 or inst_bonus;
    local inst_added = eff_bonus * song.mult;

    local merit_added = 0;
    if song.merit == 'minuet' or song.merit == 'madrigal' then
        merit_added = merit_lv * 1;
    elseif song.merit == 'minne' then
        merit_added = merit_lv * 2;
    end

    local total_pot = skill_pot + inst_added + merit_added;
    if ui.soul_voice[1] then
        total_pot = total_pot * 2;
    end
    total_pot = round1(total_pot);

    local dur_mult = 1 + (ui.dur_gear[1] / 100) + (eff_bonus * 0.10);
    if ui.troubadour[1] then
        dur_mult = dur_mult * 2;
    end
    local final_sec = math.floor(120 * dur_mult + 0.5);
    local skill_cap_req = (song.div > 0) and math.ceil(song.sreq + (song.cap - song.base) * song.div) or song.sreq;

    return {
        song = song,
        total_pot = total_pot,
        is_capped = is_capped,
        total_skill = total_skill,
        skill_cap_req = skill_cap_req,
        skill_pot = skill_pot,
        inst_added = inst_added,
        merit_added = merit_added,
        dur_text = format_duration(final_sec)
    };
end

local function draw_song_combo(label, current_idx)
    local preview = ENHANCING_SONGS[current_idx].name;
    if imgui.BeginCombo(label, preview) then
        for i, song in ipairs(ENHANCING_SONGS) do
            local is_selected = (i == current_idx);
            if imgui.Selectable(song.name, is_selected) then
                current_idx = i;
            end
            if is_selected then
                imgui.SetItemDefaultFocus();
            end
        end
        imgui.EndCombo();
    end
    return current_idx;
end

local function draw_inst_combo(label, current_idx)
    local preview = INST_TYPES[current_idx];
    if imgui.BeginCombo(label, preview) then
        for i, name in ipairs(INST_TYPES) do
            local is_selected = (i == current_idx);
            if imgui.Selectable(name, is_selected) then
                current_idx = i;
            end
            if is_selected then
                imgui.SetItemDefaultFocus();
            end
        end
        imgui.EndCombo();
    end
    return current_idx;
end


local function draw_tab_single(avail_w)
    local btn_col = get_accent_colors();
    imgui.PushItemWidth(avail_w);
    ui.s1_song_idx = draw_song_combo('##s1song', ui.s1_song_idx);
    ui.s1_inst_idx = draw_inst_combo('##s1inst', ui.s1_inst_idx);
    imgui.PopItemWidth();

    local half_w = (avail_w - 8) / 2;
    imgui.PushItemWidth(half_w);
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Instrument +X');
    imgui.SameLine(12 + half_w + 8);
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'G1 Merit (0-5)');
    imgui.InputInt('##s1b', ui.s1_bonus, 1, 1);
    imgui.SameLine();
    imgui.InputInt('##s1m', ui.s1_merit, 1, 1);
    imgui.PopItemWidth();

    ui.s1_bonus[1] = math.max(0, math.min(4, ui.s1_bonus[1]));
    ui.s1_merit[1] = math.max(0, math.min(5, ui.s1_merit[1]));

    local res = calc_song_potency(ui.s1_song_idx, ui.s1_inst_idx, ui.s1_bonus[1], ui.s1_merit[1]);
    imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'POTENCY OUTPUT');
    imgui.TextColored({ 0.29, 0.87, 0.50, 1.00 }, string.format('+%s %s', tostring(res.total_pot), res.song.unit));

    local cap_txt = res.is_capped and 'SKILL CAPPED' or 'UNCAPPED';
    local cw = imgui.CalcTextSize(cap_txt);
    imgui.SameLine(imgui.GetCursorPosX() + imgui.GetContentRegionAvail() - cw);
    imgui.TextColored(btn_col, cap_txt);

    imgui.Separator();

    draw_kv_row('Buff Duration', res.dur_text);
    draw_kv_row('Combined Skill', string.format('%d / %d cap', res.total_skill, res.skill_cap_req));
    draw_kv_row('Base Skill Potency', string.format('+%s / +%s', tostring(res.skill_pot), tostring(res.song.cap)));
    draw_kv_row('Inst + Merit Bonus', '+' .. tostring(round1(res.inst_added + res.merit_added)), { 0.40, 0.82, 0.55, 1.00 });
end

local function draw_tab_dual(avail_w)
    local half_w = (avail_w - 8) / 2;
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'SONG 1');
    imgui.PushItemWidth(half_w);
    ui.d1_song_idx = draw_song_combo('##d1s', ui.d1_song_idx);
    imgui.SameLine();
    ui.d1_inst_idx = draw_inst_combo('##d1i', ui.d1_inst_idx);
    imgui.InputInt('Inst +X##d1b', ui.d1_bonus, 1, 1);
    imgui.SameLine();
    imgui.InputInt('Merit##d1m', ui.d1_merit, 1, 1);
    imgui.PopItemWidth();

    ui.d1_bonus[1] = math.max(0, math.min(4, ui.d1_bonus[1]));
    ui.d1_merit[1] = math.max(0, math.min(5, ui.d1_merit[1]));

    imgui.Spacing();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'SONG 2');
    imgui.PushItemWidth(half_w);
    ui.d2_song_idx = draw_song_combo('##d2s', ui.d2_song_idx);
    imgui.SameLine();
    ui.d2_inst_idx = draw_inst_combo('##d2i', ui.d2_inst_idx);
    imgui.InputInt('Inst +X##d2b', ui.d2_bonus, 1, 1);
    imgui.SameLine();
    imgui.InputInt('Merit##d2m', ui.d2_merit, 1, 1);
    imgui.PopItemWidth();

    ui.d2_bonus[1] = math.max(0, math.min(4, ui.d2_bonus[1]));
    ui.d2_merit[1] = math.max(0, math.min(5, ui.d2_merit[1]));

    local r1 = calc_song_potency(ui.d1_song_idx, ui.d1_inst_idx, ui.d1_bonus[1], ui.d1_merit[1]);
    local r2 = calc_song_potency(ui.d2_song_idx, ui.d2_inst_idx, ui.d2_bonus[1], ui.d2_merit[1]);

    imgui.Spacing();
    imgui.Separator();
    draw_kv_row(r1.song.name, string.format('+%s %s (%s)', tostring(r1.total_pot), r1.song.unit, r1.dur_text));
    draw_kv_row(r2.song.name, string.format('+%s %s (%s)', tostring(r2.total_pot), r2.song.unit, r2.dur_text));
    imgui.Separator();

    if r1.song.unit == r2.song.unit then
        draw_kv_row('Combined ' .. r1.song.unit, '+' .. tostring(round1(r1.total_pot + r2.total_pot)), { 0.40, 0.82, 0.55, 1.00 });
    else
        draw_kv_row('Total ' .. r1.song.unit, '+' .. tostring(r1.total_pot), { 0.40, 0.82, 0.55, 1.00 });
        draw_kv_row('Total ' .. r2.song.unit, '+' .. tostring(r2.total_pot), { 0.40, 0.82, 0.55, 1.00 });
    end
end

local function draw_tab_debuff(avail_w)
    local btn_col = get_accent_colors();
    local half_w = (avail_w - 8) / 2;
    imgui.PushItemWidth(half_w);
    local d_song = DEBUFF_SONGS[ui.debuff_idx];
    if imgui.BeginCombo('##debsong', d_song.name) then
        for i, ds in ipairs(DEBUFF_SONGS) do
            local sel = (i == ui.debuff_idx);
            if imgui.Selectable(ds.name, sel) then ui.debuff_idx = i; end
            if sel then imgui.SetItemDefaultFocus(); end
        end
        imgui.EndCombo();
    end
    imgui.SameLine();
    ui.debuff_inst = draw_inst_combo('##debinst', ui.debuff_inst);

    imgui.InputInt('Inst +X##debb', ui.debuff_bonus, 1, 1);
    imgui.SameLine();
    imgui.InputInt('MAcc Gear##debm', ui.macc_gear, 1, 5);

    imgui.InputInt('Mob Lv##debl', ui.mob_lvl, 1, 5);
    imgui.SameLine();
    imgui.InputInt('Mob CHR##debc', ui.mob_chr, 1, 5);
    imgui.PopItemWidth();

    ui.debuff_bonus[1] = math.max(0, math.min(4, ui.debuff_bonus[1]));
    ui.mob_lvl[1]      = math.max(1, math.min(99, ui.mob_lvl[1]));

    local bonus      = (ui.debuff_inst == 3) and 0 or ui.debuff_bonus[1];
    local inst_skill = (ui.debuff_inst == 1 and ui.wind_skill[1]) or (ui.debuff_inst == 2 and ui.string_skill[1]) or 0;
    local comb_skill = ui.sing_skill[1] + inst_skill;
    local total_chr  = ui.base_chr[1] + ui.plus_chr[1];
    local d_chr      = total_chr - ui.mob_chr[1];
    local chr_macc   = (d_chr > 0) and math.floor(d_chr * 0.5) or d_chr;
    local eff_macc   = comb_skill + ui.macc_gear[1] + chr_macc + (bonus * 5) + (ui.troubadour[1] and 25 or 0);

    local lvl = ui.mob_lvl[1];
    local mob_meva = (lvl <= 50 and math.floor(lvl * 4.2 + 0.5)) or (lvl <= 75 and math.floor(210 + (lvl - 50) * 13.6 + 0.5)) or (550 + (lvl - 75) * 10);
    local d_macc   = eff_macc - mob_meva;
    local raw_rate = (d_macc >= 0) and (95 + d_macc * 0.25) or (90 + d_macc * 0.5);
    local hit_rate = math.min(95, math.max(5, math.floor(raw_rate + 0.5)));

    local effect_str = '';
    local base_dur = d_song.dur;
    if d_song.id == 'elegy2' then effect_str = string.format('Slow -%d%%', 50 + bonus * 5);
    elseif d_song.id == 'elegy1' then effect_str = string.format('Slow -%d%%', 25 + bonus * 5);
    elseif d_song.id == 'lullaby2' then effect_str = 'AoE Sleep'; base_dur = 30 + bonus * 3;
    elseif d_song.id == 'lullaby1' then effect_str = 'Single Sleep'; base_dur = 30 + bonus * 3;
    elseif d_song.id == 'requiem6' then effect_str = string.format('DoT %d HP/tick', 12 + bonus * 2);
    elseif d_song.id == 'finale' then effect_str = 'Dispel 1 Buff';
    elseif d_song.id == 'threnody' then effect_str = string.format('-%d Elem Res', 50 + bonus * 10);
    end

    local final_dur = 0;
    if base_dur > 0 then
        local mult = 1 + (ui.dur_gear[1] / 100) + (bonus * 0.10);
        if ui.troubadour[1] then mult = mult * 2; end
        final_dur = math.floor(base_dur * mult + 0.5);
    end

        imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'ESTIMATED LAND RATE');
    imgui.TextColored({ 0.29, 0.87, 0.50, 1.00 }, string.format('~%d%%', hit_rate));

    local ew = imgui.CalcTextSize(effect_str);
    imgui.SameLine(imgui.GetCursorPosX() + imgui.GetContentRegionAvail() - ew);
    imgui.TextColored(btn_col, effect_str);

    imgui.Separator();

    draw_kv_row('Unresisted Duration', format_duration(final_dur));
    draw_kv_row('dCHR (You vs Mob)', string.format('%d vs %d (%+d)', total_chr, ui.mob_chr[1], d_chr));
    draw_kv_row('Effective MAcc vs MEVA', string.format('%d vs %d (%+d)', eff_macc, mob_meva, d_macc), { 0.40, 0.82, 0.55, 1.00 });
end


local function draw_tab_ref()
    imgui.Columns(4, 'ref_cols', false);
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Song'); imgui.NextColumn();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Cap Pot'); imgui.NextColumn();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Skill Cap'); imgui.NextColumn();
    imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, '+1 Inst'); imgui.NextColumn();
    imgui.Separator();

    for _, s in ipairs(ENHANCING_SONGS) do
        local cap_req = (s.div > 0) and tostring(math.ceil(s.sreq + (s.cap - s.base) * s.div)) or (s.sreq > 0 and tostring(s.sreq) or 'Base');
        imgui.Text(s.name); imgui.NextColumn();
        imgui.Text('+' .. tostring(s.cap)); imgui.NextColumn();
        imgui.Text(cap_req); imgui.NextColumn();
        imgui.TextColored({ 0.40, 0.82, 0.55, 1.00 }, '+' .. tostring(s.mult)); imgui.NextColumn();
    end
    imgui.Columns(1);
end

ashita.events.register('command', 'brdcalc_command_cb', function(e)
    local args = e.command:args();
    if #args == 0 or (args[1]:lower() ~= '/brdcalc') then
        return;
    end
    e.blocked = true;
    if #args >= 2 and args[2]:lower() == 'theme' then
        ui.theme = (ui.theme == 1) and 2 or 1;
        return;
    end
    ui.is_open[1] = not ui.is_open[1];
end);

ashita.events.register('d3d_present', 'brdcalc_present_cb', function()
    if not ui.is_open[1] then
        return;
    end

    push_theme();
    imgui.SetNextWindowSize({ 460, 620 }, ImGuiCond_FirstUseEver);
    if imgui.Begin('PhoenixBardCalc', ui.is_open, ImGuiWindowFlags_NoCollapse) then
        local avail_w = imgui.GetContentRegionAvail();
        local btn_col, hov_col, txt_col = get_accent_colors();

        -- Top Header Bar + Theme Switcher
        local comb_wind = ui.sing_skill[1] + ui.wind_skill[1];
        local comb_str  = ui.sing_skill[1] + ui.string_skill[1];
        imgui.TextColored(btn_col, string.format('Wind: %d  |  String: %d', comb_wind, comb_str));

        local theme_label = (ui.theme == 1) and 'Theme: Phoenix' or 'Theme: Classic';
        local tw = imgui.CalcTextSize(theme_label) + 16;
        imgui.SameLine(imgui.GetCursorPosX() + imgui.GetContentRegionAvail() - tw);
        if imgui.Button(theme_label, { tw, 22 }) then
            ui.theme = (ui.theme == 1) and 2 or 1;
        end
        imgui.Separator();

        -- Main Mode Tabs
        local tabs = { 'Single Buff', '2-Song Buffs', 'Debuffs', 'Skill Caps' };
        local tab_w = (avail_w - (8 * (#tabs - 1))) / #tabs;
        for i, tname in ipairs(tabs) do
            if i > 1 then imgui.SameLine(); end
            if ui.active_tab == i then
                imgui.PushStyleColor(ImGuiCol_Button, btn_col);
                imgui.PushStyleColor(ImGuiCol_ButtonHovered, hov_col);
                imgui.PushStyleColor(ImGuiCol_Text, txt_col);
                if imgui.Button(tname, { tab_w, 28 }) then ui.active_tab = i; end
                imgui.PopStyleColor(3);
            else
                if imgui.Button(tname, { tab_w, 28 }) then ui.active_tab = i; end
            end
        end

        -- Gear Presets Row
        imgui.Spacing();
        imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'GEAR PRESETS');
        local p_w = (avail_w - (8 * (#GEAR_PRESETS - 1))) / #GEAR_PRESETS;
        for i, p in ipairs(GEAR_PRESETS) do
            if i > 1 then imgui.SameLine(); end
            if imgui.Button(p.label, { p_w, 24 }) then
                apply_preset(p);
            end
        end

        -- Active Abilities Pill Toggles
        imgui.Spacing();
        imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'ACTIVE ABILITIES');
        local pill_w = (avail_w - 16) / 3;
        draw_toggle_pill('Soul Voice (2x)', ui.soul_voice, pill_w);
        imgui.SameLine();
        draw_toggle_pill('Troubadour (2x)', ui.troubadour, pill_w);
        imgui.SameLine();
        draw_toggle_pill('Nightingale', ui.nightingale, pill_w);

        -- Collapsible Character Stats Section
        imgui.Spacing();
        if imgui.CollapsingHeader('Character Stats & Gear', ImGuiTreeNodeFlags_DefaultOpen) then
            local col_w = (avail_w - 16) / 3;
            imgui.PushItemWidth(col_w);
            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Singing');
            imgui.SameLine(12 + col_w + 8);
            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Wind');
            imgui.SameLine(12 + (col_w + 8) * 2);
            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'String');

            imgui.InputInt('##sing', ui.sing_skill, 0, 0);
            imgui.SameLine();
            imgui.InputInt('##wind', ui.wind_skill, 0, 0);
            imgui.SameLine();
            imgui.InputInt('##str', ui.string_skill, 0, 0);

            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Base CHR');
            imgui.SameLine(12 + col_w + 8);
            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, '+CHR Gear');
            imgui.SameLine(12 + (col_w + 8) * 2);
            imgui.TextColored({ 0.62, 0.60, 0.62, 1.00 }, 'Duration %');

            imgui.InputInt('##bchr', ui.base_chr, 0, 0);
            imgui.SameLine();
            imgui.InputInt('##pchr', ui.plus_chr, 0, 0);
            imgui.SameLine();
            imgui.InputInt('##durg', ui.dur_gear, 0, 0);
            imgui.PopItemWidth();
        end

        imgui.Spacing();
        imgui.Separator();

        if ui.active_tab == 1 then
            draw_tab_single(avail_w);
        elseif ui.active_tab == 2 then
            draw_tab_dual(avail_w);
        elseif ui.active_tab == 3 then
            draw_tab_debuff(avail_w);
        elseif ui.active_tab == 4 then
            draw_tab_ref();
        end
    end
    imgui.End();
    pop_theme();
end);
