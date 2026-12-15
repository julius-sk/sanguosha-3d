
local rule = fk.CreateSkill {
  name = "#ofl_qugui_rule&",
}

Fk:loadTranslationTable{
  ["#ofl_qugui_rule&"] = "驱鬼逐邪",
}

rule:addEffect(fk.GameOverJudge, {
  priority = 0,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      table.contains(player.room:getBanner("ofl_qugui_ghost"), player) and
      #player:getFriends(false) == 0
  end,
  on_trigger = function (self, event, target, player, data)
    local room = player.room
    local story = tonumber(room:getBanner("@ofl_qugui_story")[17])
    story = story + 1
    if story > 4 then return end
    room:setBanner("@ofl_qugui_story", "ofl_qugui_story_"..story)
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl_qugui_rule = story
    player.rest = 1
  end,
})

rule:addEffect(fk.Deathed, {
  priority = 0,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      data.extra_data and data.extra_data.ofl_qugui_rule
  end,
  on_trigger = function (self, event, target, player, data)
    local room = player.room
    player.rest = 0
    local story = data.extra_data.ofl_qugui_rule
    local story_generals = {
      {
        { "qg_chi", "qg_mei", "qg_wang", "qg_liang", "mengpo" },
        { "qinguangwang", "ofl_qg__mengpo" },
      },
      {
        { "niutou", "mamian" },
        { "chujiangwang", "songdiwang", "wuguanwang", "yanluowang" },
      },
      {
        { "heiwuchang", "baiwuchang", "heiwuchangbaiwuchang", "ofl_qg__niutoumamian" },
        { "bianchengwang", "taishanwang", "dushiwang", "pingdengwang", "qg_baowei", "qg_niaozui", "qg_yusai", "qg_huangfeng" },
      },
      {
        { "raksasi", "yaksha", "riyoushenyeyoushen", "guiwang" },
        { "zhuanlunwang", "dizangwang", "ofl_qg__yanluowang" },
      },
    }
    for i = 1, 2 do
      local p = room:getBanner("ofl_qugui_ghost")[i]
      local skills = table.map(p:getSkillNameList(), function (s)
        return "-"..s
      end)
      local result = room:askToChooseIniticalGeneral(p, {
        targets = { p },
        generals = story_generals[story][i],
        needDeputy = room:getSettings("enableDeputy"),
        hideRole = true,
      })
      for _, g in ipairs(result[p]) do
        table.insertTableIfNeed(skills, Fk.generals[g]:getSkillNameList())
      end
      room:changeHero(p, result[p][1], true, false)
      if result[2] then
        room:changeHero(p, result[p][2], true, true)
      end
      room:handleAddLoseSkills(p, skills, nil, false, true)
      room:revivePlayer(p, false, "game_rule")
    end
    GameEvent.DrawInitial:create(DrawInitialData:new({
      who = room:getBanner("ofl_qugui_ghost"),
      disable_luck = true,
    })):exec()
  end,
})

return rule
