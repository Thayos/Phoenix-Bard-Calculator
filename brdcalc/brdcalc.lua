addon.name      = 'brdcalc';
addon.author    = 'thayos';
addon.version   = '1.0.2';
addon.desc      = 'Pre-WotG 75-Cap Bard Song Potency, Duration & Debuff Calculator';
addon.link      = 'https://github.com/Thayos/Phoenix-Bard-Calculator/tree/main';

require('common');
local imgui = require('imgui');

local ui = {
    is_open = { true },
    active_tab = 1,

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
    { label = 'Lv.75 Naked (276)',   sing = 276, wind = 276, str = 276, chr = 0,  inst = 1, bonus = 0, macc = 0  },
    { label = 'Standard +2 Wind',    sing = 291, wind = 291, str = 276, chr = 25, inst = 1, bonus = 2, macc = 10 },
    { label = 'String / Harp (+2)',  sing = 291, wind = 276, str = 291, chr = 20, inst = 2, bonus = 2, macc = 10 },
    { label = 'Gjallarhorn (+2)',    sing = 301, wind = 301, str = 276, chr = 35, inst = 1, bonus = 2, macc = 25 },
    { label = 'Max +CHR / Debuff',   sing = 296, wind = 296, str = 286, chr = 65, inst = 1, bonus = 2, macc = 35 }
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
    { name = "Advancing March",   unit = 'Haste %',    base = 35,  sreq = 200, cap = 108,  mult = 11,  div = 7,   merit = 'none', is_march = true },
    { name = "Victory March",     unit = 'Haste %',    base = 43,  sreq = 300, cap = 163,  mult = 16,  div = 7,   merit = 'none', is_march = true },
    { name = "Knight's Minne",    unit = 'Defense',    base = 8,   sreq = 0,   cap = 30,   mult = 3,   div = 10,  merit = 'minne'    },
    { name = "Knight's Minne II", unit = 'Defense',    base = 12,  sreq = 0,   cap = 69,   mult = 7,   div = 10,  merit = 'minne'    },
    { name = "Knight's Minne III",unit = 'Defense',    base = 18,  sreq = 0,   cap = 108,  mult = 11,  div = 10,  merit = 'minne'    },
    { name = "Knight's Minne IV", unit = 'Defense',    base = 30,  sreq = 0,   cap = 164,  mult = 16,  div = 10,  merit = 'minne'    },
    { name = "Sheepfoe Mambo",    unit = 'Evasion',    base = 5,   sreq = 85,  cap = 48,   mult = 5,   div = 18,  merit = 'none'     },
    { name = "Dragonfoe Mambo",   unit = 'Evasion',    base = 9,   sreq = 130, cap = 48,   mult = 7,   div = 18,  merit = 'none'     },
    { name = "Hunter's Prelude",  unit = 'Ranged Acc', base = 10,  sreq = 85,  cap = 45,   mult = 4.5, div = 18,  merit = 'none'     },
    { name = "Archer's Prelude",  unit = 'Ranged Acc', base = 20,  sreq = 130, cap = 60,   mult = 6,   div = 18,  merit = 'none'     },
    { name = "Army's Paeon",      unit = 'HP/tick',    base = 1,   sreq = 100, cap = 2,    mult = 1,   div = 0,   merit = 'none'     },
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
    { id = 'requiem6', name = 'Foe Requiem VI (DoT 6/tick)',  dur = 144 },
    { id = 'finale',   name = 'Magic Finale (Dispel)',        dur = 0   },
    { id = 'threnody', name = 'Elemental Threnody (-Res)',    dur = 60  }
};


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
    if total_skill > song.sreq then
        if song.div == 0 then
            if song.sreq > 0 then
                skill_pot = song.base + 1;
            end
        else
            skill_pot = math.floor(song.base + (total_skill - song.sreq) / song.div);
        end
    end
    local is_capped = skill_pot >= song.cap;
    if skill_pot > song.cap then
        skill_pot = song.cap;
    end

    local eff_bonus = (inst_idx == 3) and 0 or inst_bonus;
    local total_pot = math.floor(skill_pot + eff_bonus * song.mult);
    local inst_added = total_pot - skill_pot;

    local merit_added = 0;
    if song.merit == 'minuet' or song.merit == 'madrigal' then
        merit_added = merit_lv * 1;
    elseif song.merit == 'minne' then
        merit_added = merit_lv * 2;
    end
    total_pot = math.floor(total_pot + merit_added);

    if ui.soul_voice[1] then
        total_pot = math.floor(total_pot * 2);
    end

    -- Convert March internal 1024-scale power to true Haste %
    local disp_total = total_pot;
    local disp_skill = skill_pot;
    local disp_cap   = song.cap;
    local disp_added = inst_added + merit_added;
    if song.is_march then
        disp_total = round1((total_pot / 1024) * 100);
        disp_skill = round1((skill_pot / 1024) * 100);
        disp_cap   = round1((song.cap / 1024) * 100);
        disp_added = round1((disp_added / 1024) * 100);
    end

    local dur_mult = 1 + (eff_bonus * 0.10) + (ui.dur_gear[1] / 100);
    local final_sec = math.floor(120 * dur_mult);
    if ui.troubadour[1] then
        final_sec = math.floor(final_sec * 2);
    end
    local skill_cap_req = (song.div > 0) and math.ceil(song.sreq + (song.cap - song.base) * song.div) or song.sreq;

    return {
        song = song,
        total_pot = disp_total,
        is_capped = is_capped,
        total_skill = total_skill,
        skill_cap_req = skill_cap_req,
        skill_pot = disp_skill,
        cap_pot = disp_cap,
        inst_added = disp_added,
        merit_added = 0,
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

local function draw_tab_single()
    imgui.PushItemWidth(220);
    ui.s1_song_idx = draw_song_combo('Enhancing Song##s1', ui.s1_song_idx);
    ui.s1_inst_idx = draw_inst_combo('Instrument Type##s1', ui.s1_inst_idx);
    imgui.PopItemWidth();

    imgui.PushItemWidth(110);
    imgui.InputInt('Instrument Bonus (+X)##s1', ui.s1_bonus);
    imgui.SameLine();
    imgui.InputInt('G1 Song Merit (0-5)##s1', ui.s1_merit);
    imgui.PopItemWidth();

    ui.s1_bonus[1] = math.max(0, math.min(4, ui.s1_bonus[1]));
    ui.s1_merit[1] = math.max(0, math.min(5, ui.s1_merit[1]));

    local res = calc_song_potency(ui.s1_song_idx, ui.s1_inst_idx, ui.s1_bonus[1], ui.s1_merit[1]);
    imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.29, 0.87, 0.50, 1.0 }, string.format('%s: +%s %s', res.song.name, tostring(res.total_pot), res.song.unit));
    imgui.SameLine();
    imgui.TextColored({ 0.98, 0.80, 0.08, 1.0 }, res.is_capped and '[SKILL CAPPED]' or '[UNCAPPED]');
    imgui.Text('Buff Duration: ' .. res.dur_text);
    imgui.Text(string.format('Combined Skill Used: %d (Cap: %d)', res.total_skill, res.skill_cap_req));
    imgui.Text(string.format('Base Skill Potency (Pre-Inst): +%s / +%s', tostring(res.skill_pot), tostring(res.song.cap)));
    imgui.Text(string.format('Instrument + Merit Added: +%s', tostring(round1(res.inst_added + res.merit_added))));
    imgui.Separator();
end

local function draw_tab_dual()
    imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, 'Song 1 Setup:');
    imgui.PushItemWidth(200);
    ui.d1_song_idx = draw_song_combo('Song 1##d1s', ui.d1_song_idx);
    imgui.SameLine();
    ui.d1_inst_idx = draw_inst_combo('Inst 1##d1i', ui.d1_inst_idx);
    imgui.PopItemWidth();

    imgui.PushItemWidth(110);
    imgui.InputInt('Inst +X##d1b', ui.d1_bonus);
    imgui.SameLine();
    imgui.InputInt('G1 Merit##d1m', ui.d1_merit);
    imgui.PopItemWidth();

    ui.d1_bonus[1] = math.max(0, math.min(4, ui.d1_bonus[1]));
    ui.d1_merit[1] = math.max(0, math.min(5, ui.d1_merit[1]));

    imgui.Spacing();
    imgui.Separator();

    imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, 'Song 2 Setup:');
    imgui.PushItemWidth(200);
    ui.d2_song_idx = draw_song_combo('Song 2##d2s', ui.d2_song_idx);
    imgui.SameLine();
    ui.d2_inst_idx = draw_inst_combo('Inst 2##d2i', ui.d2_inst_idx);
    imgui.PopItemWidth();

    imgui.PushItemWidth(110);
    imgui.InputInt('Inst +X##d2b', ui.d2_bonus);
    imgui.SameLine();
    imgui.InputInt('G1 Merit##d2m', ui.d2_merit);
    imgui.PopItemWidth();

    ui.d2_bonus[1] = math.max(0, math.min(4, ui.d2_bonus[1]));
    ui.d2_merit[1] = math.max(0, math.min(5, ui.d2_merit[1]));

    local r1 = calc_song_potency(ui.d1_song_idx, ui.d1_inst_idx, ui.d1_bonus[1], ui.d1_merit[1]);
    local r2 = calc_song_potency(ui.d2_song_idx, ui.d2_inst_idx, ui.d2_bonus[1], ui.d2_merit[1]);

    imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.29, 0.87, 0.50, 1.0 }, 'Active Party Buffs Breakdown:');
    imgui.Text(string.format('  1) %s: +%s %s  [%s]', r1.song.name, tostring(r1.total_pot), r1.song.unit, r1.dur_text));
    imgui.Text(string.format('  2) %s: +%s %s  [%s]', r2.song.name, tostring(r2.total_pot), r2.song.unit, r2.dur_text));

    imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.98, 0.80, 0.08, 1.0 }, 'Combined Totals:');
    if r1.song.unit == r2.song.unit then
        local total_val = round1(r1.total_pot + r2.total_pot);
        imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, string.format('  Total %s: +%s %s', r1.song.unit, tostring(total_val), r1.song.unit));
    else
        imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, string.format('  Total %s: +%s %s', r1.song.unit, tostring(r1.total_pot), r1.song.unit));
        imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, string.format('  Total %s: +%s %s', r2.song.unit, tostring(r2.total_pot), r2.song.unit));
    end
    imgui.Separator();
end


local function draw_tab_debuff()
    imgui.PushItemWidth(240);
    local d_song = DEBUFF_SONGS[ui.debuff_idx];
    if imgui.BeginCombo('Debuff Song', d_song.name) then
        for i, ds in ipairs(DEBUFF_SONGS) do
            local sel = (i == ui.debuff_idx);
            if imgui.Selectable(ds.name, sel) then ui.debuff_idx = i; end
            if sel then imgui.SetItemDefaultFocus(); end
        end
        imgui.EndCombo();
    end
    ui.debuff_inst = draw_inst_combo('Instrument##deb', ui.debuff_inst);
    imgui.PopItemWidth();

    imgui.PushItemWidth(110);
    imgui.InputInt('Song Bonus (+X)##deb', ui.debuff_bonus);
    imgui.SameLine();
    imgui.InputInt('MAcc Gear##deb', ui.macc_gear);

    imgui.InputInt('Mob Level##deb', ui.mob_lvl);
    imgui.SameLine();
    imgui.InputInt('Mob CHR (Est.)##deb', ui.mob_chr);
    imgui.PopItemWidth();

    ui.debuff_bonus[1] = math.max(0, math.min(4, ui.debuff_bonus[1]));
    ui.mob_lvl[1]      = math.max(1, math.min(99, ui.mob_lvl[1]));

    local bonus      = (ui.debuff_inst == 3) and 0 or ui.debuff_bonus[1];
    local inst_skill = (ui.debuff_inst == 1 and ui.wind_skill[1]) or (ui.debuff_inst == 2 and ui.string_skill[1]) or 0;
    local comb_skill = ui.sing_skill[1] + inst_skill;
    local total_chr  = ui.base_chr[1] + ui.plus_chr[1];
    local d_chr      = total_chr - ui.mob_chr[1];
    local chr_macc   = (d_chr > 0) and math.floor(d_chr * 0.5) or d_chr;

    -- Finale gets +175 innate MAcc + 5*bonus per enfeebling_song.lua
    local finale_macc = (d_song.id == 'finale') and (175 + bonus * 5) or 0;
    local eff_macc    = comb_skill + ui.macc_gear[1] + chr_macc + finale_macc + (ui.troubadour[1] and 25 or 0);

    local lvl = ui.mob_lvl[1];
    local mob_meva = 0;
    if lvl <= 50 then
        mob_meva = math.floor(lvl * 4.2 + 0.5);
    elseif lvl <= 75 then
        mob_meva = math.floor(210 + (lvl - 50) * 13.6 + 0.5);
    else
        mob_meva = 550 + (lvl - 75) * 10;
    end

    local d_macc   = eff_macc - mob_meva;
    local raw_rate = (d_macc >= 0) and (95 + d_macc * 0.25) or (90 + d_macc * 0.5);
    local hit_rate = math.min(95, math.max(5, math.floor(raw_rate + 0.5)));

    local effect_str = '';
    if d_song.id == 'elegy2' then
        local slow = 50 + (math.floor(bonus * 25.6) * 100 / 1024);
        if ui.soul_voice[1] then slow = math.min(100, slow * 2); end
        effect_str = string.format('Slow -%.1f%%', slow);
    elseif d_song.id == 'elegy1' then
        local slow = 25 + (math.floor(bonus * 25.6) * 100 / 1024);
        if ui.soul_voice[1] then slow = math.min(50, slow * 2); end
        effect_str = string.format('Slow -%.1f%%', slow);
    elseif d_song.id == 'lullaby2' then
        effect_str = 'AoE Sleep';
    elseif d_song.id == 'lullaby1' then
        effect_str = 'Single Target Sleep';
    elseif d_song.id == 'requiem6' then
        local dot = 6 + math.max(0, bonus - 1);
        if ui.soul_voice[1] then dot = dot * 2; end
        effect_str = string.format('DoT %d HP/tick', dot);
    elseif d_song.id == 'finale' then
        effect_str = 'Removes 1 Beneficial Effect (+175 MAcc)';
    elseif d_song.id == 'threnody' then
        local res = 50 + bonus * 5;
        if ui.soul_voice[1] then res = math.min(95, res * 2); end
        effect_str = string.format('-%d Elemental Res', res);
    end

    local final_dur = 0;
    if d_song.dur > 0 then
        final_dur = math.floor(d_song.dur * (1 + (bonus / 10) + (ui.dur_gear[1] / 100)));
        if ui.troubadour[1] then
            final_dur = math.floor(final_dur * 2);
        end
    end

    imgui.Spacing();
    imgui.Separator();
    imgui.TextColored({ 0.29, 0.87, 0.50, 1.0 }, string.format('%s: %s', d_song.name, effect_str));
    imgui.Text('Unresisted Duration: ' .. format_duration(final_dur));
    imgui.Text(string.format('Total CHR vs Mob CHR: %d vs %d (%+d dCHR)', total_chr, ui.mob_chr[1], d_chr));
    imgui.Text(string.format('Effective MAcc vs Est. Mob MEVA: %d vs %d (%+d)', eff_macc, mob_meva, d_macc));
    imgui.Text(string.format('Est. Land Rate (vs Lv.%d): ~%d%%', lvl, hit_rate));
    imgui.Separator();
end



local function draw_tab_ref()
    imgui.TextWrapped('Combined Skill = Singing + Instrument. At Lv.75 naked caps (276 + 276 = 552), most high-tier songs are near or at their pre-instrument potency cap.');
    imgui.Spacing();
    imgui.Separator();
    imgui.Columns(5, 'ref_cols', true);
    imgui.Text('Song Name'); imgui.NextColumn();
    imgui.Text('Base'); imgui.NextColumn();
    imgui.Text('Max Pre-Inst'); imgui.NextColumn();
    imgui.Text('Skill Cap'); imgui.NextColumn();
    imgui.Text('+1 Inst'); imgui.NextColumn();
    imgui.Separator();

    for _, s in ipairs(ENHANCING_SONGS) do
        local cap_req = (s.div > 0) and tostring(math.ceil(s.sreq + (s.cap - s.base) * s.div)) or (s.sreq > 0 and tostring(s.sreq) or 'Base');
        imgui.Text(s.name); imgui.NextColumn();
        imgui.Text('+' .. tostring(s.base)); imgui.NextColumn();
        imgui.Text('+' .. tostring(s.cap)); imgui.NextColumn();
        imgui.Text(cap_req); imgui.NextColumn();
        imgui.Text('+' .. tostring(s.mult)); imgui.NextColumn();
    end
    imgui.Columns(1);
    imgui.Separator();
end


ashita.events.register('command', 'brdcalc_command_cb', function(e)
    local args = e.command:args();
    if #args == 0 or (args[1]:lower() ~= '/brdcalc') then
        return;
    end
    e.blocked = true;
    ui.is_open[1] = not ui.is_open[1];
end);

ashita.events.register('d3d_present', 'brdcalc_present_cb', function()
    if not ui.is_open[1] then
        return;
    end

    imgui.SetNextWindowSize({ 620, 640 }, ImGuiCond_FirstUseEver);
    if imgui.Begin('Phoenix Era Bard Calculator (Pre-WotG 75 Cap)', ui.is_open) then
        local comb_wind = ui.sing_skill[1] + ui.wind_skill[1];
        local comb_str  = ui.sing_skill[1] + ui.string_skill[1];

        imgui.TextColored({ 0.22, 0.74, 0.97, 1.0 }, string.format('Singing + Wind: %d   |   Singing + String: %d', comb_wind, comb_str));
        imgui.Separator();

        imgui.Text('Luashitacast Gear Presets:');
        for i, p in ipairs(GEAR_PRESETS) do
            if i > 1 then imgui.SameLine(); end
            if imgui.Button(p.label) then
                apply_preset(p);
            end
        end
        imgui.Separator();

        imgui.Text('Bard Stats & Pre-WotG Abilities / Merits');
        imgui.PushItemWidth(110);
        imgui.InputInt('Singing Skill', ui.sing_skill);
        imgui.SameLine();
        imgui.InputInt('Wind Skill', ui.wind_skill);
        imgui.SameLine();
        imgui.InputInt('String Skill', ui.string_skill);

        imgui.InputInt('Base CHR', ui.base_chr);
        imgui.SameLine();
        imgui.InputInt('+CHR Gear', ui.plus_chr);
        imgui.SameLine();
        imgui.InputInt('Duration Gear %', ui.dur_gear);
        imgui.PopItemWidth();

        imgui.Checkbox('Soul Voice (2x Potency)', ui.soul_voice);
        imgui.SameLine();
        imgui.Checkbox('Troubadour (2x Duration)', ui.troubadour);
        imgui.SameLine();
        imgui.Checkbox('Nightingale (1/2 Cast/Recast)', ui.nightingale);
        imgui.Separator();

        local tabs = { 'Single Buff Song', '2-Song Active Buffs', 'Debuff Songs', 'Skill Cap Reference' };
        for i, tname in ipairs(tabs) do
            if i > 1 then imgui.SameLine(); end
            if ui.active_tab == i then
                imgui.PushStyleColor(ImGuiCol_Button, { 0.22, 0.74, 0.97, 1.0 });
                imgui.PushStyleColor(ImGuiCol_Text, { 0.05, 0.08, 0.12, 1.0 });
                if imgui.Button(tname) then ui.active_tab = i; end
                imgui.PopStyleColor(2);
            else
                if imgui.Button(tname) then ui.active_tab = i; end
            end
        end
        imgui.Separator();

        if ui.active_tab == 1 then
            draw_tab_single();
        elseif ui.active_tab == 2 then
            draw_tab_dual();
        elseif ui.active_tab == 3 then
            draw_tab_debuff();
        elseif ui.active_tab == 4 then
            draw_tab_ref();
        end
    end
    imgui.End();
end);
