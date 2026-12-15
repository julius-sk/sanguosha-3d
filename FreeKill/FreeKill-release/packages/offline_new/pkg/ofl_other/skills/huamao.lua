local huamao = fk.CreateSkill{
  name = "huamao",
}

Fk:loadTranslationTable{
  ["huamao"] = "华茂",
  [":huamao"] = "首轮开始时，你从“<a href='huamao_skills'>华茂技能池</a>”中随机获得三个描述中花色各不相同的技能直到洗牌，"..
  "然后你可以重新分配这些技能描述中的花色。",

  ["huamao_skills"] = "<font color='red'>♥</font> <a href=':huamao__wushen'>武神</a> <a href=':huamao__liushi'>流矢</a> "..
  "<a href=':huamao__gongxin'>攻心</a> <a href=':huamao__tianxiang'>天香</a> <br>"..
  "<font color='red'>♦</font> <a href=':huamao__guose'>国色</a> <a href=':huamao__limu'>立牧</a> "..
  "<a href=':huamao__fengpo'>凤魄</a> <a href=':huamao__jiexun'>诫训</a> <br>"..
  "♠ <a href=':huamao__leiji'>雷击</a> <a href=':huamao__zuoding'>佐定</a> "..
  "<a href=':huamao__miehai'>灭害</a> <a href=':huamao__jiyu'>讥谀</a> <br>"..
  "♣ <a href=':huamao__luoying'>落英</a> <a href=':huamao__lianhuan'>连环</a> "..
  "<a href=':huamao__zhujiu'>煮酒</a> <a href=':huamao__ninghan'>凝寒</a>",

  ["#huamao-invoke"] = "华茂：是否重新分配华茂技能的花色？",
  ["#huamao-choice"] = "华茂：选择〖%arg〗的花色",
}

local skill_pool = {
  ["heart"] = { "wushen", "liushi", "gongxin", "tianxiang" },
  ["diamond"] = { "guose", "limu", "fengpo", "jiexun" },
  ["spade"] = { "leiji", "zuoding", "miehai", "jiyu" },
  ["club"] = { "luoying", "lianhuan", "zhujiu", "ninghan" },
}
local suit_pool = { "spade", "club", "heart", "diamond" }

huamao:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huamao.name) and player.room:getBanner("RoundCount") == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = room:tableRandomPick({ "spade", "club", "heart", "diamond" }, 3)
    local skills = {}
    for _, suit in ipairs(suits) do
      table.insert(skills, "huamao__"..room:tableRandomPick(skill_pool[suit]))
    end
    room:handleAddLoseSkills(player, skills)
  end,
})

huamao:addEffect(fk.AfterDrawPileShuffle, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(huamao.name) and
      #table.filter(player:getSkillNameList(), function (s)
        return s:startsWith("huamao__")
      end) > 1
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = huamao.name,
      prompt = "#huamao-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skills = table.filter(player:getSkillNameList(), function (s)
      return s:startsWith("huamao__")
    end)
    local suits = {}
    for _, s in ipairs(skills) do
      if player:getTableMark("huamao_suit")[s] then
        table.insert(suits, "log_"..suit_pool[player:getTableMark("huamao_suit")[s]])
      else
        for k, v in pairs(skill_pool) do
          if table.contains(v, string.sub(s, 9)) then
            table.insert(suits, "log_"..k)
          end
        end
      end
    end
    local mark = {}
    for _, s in ipairs(skills) do
      local choice = room:askToChoice(player, {
        choices = suits,
        skill_name = huamao.name,
        prompt = "#huamao-choice:::"..s,
      })
      mark[s] = choice
      table.removeOne(suits, choice)
    end
    room:setPlayerMark(player, "huamao_suit", mark)
  end,
})

return huamao
