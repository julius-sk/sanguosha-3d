local hongyan = fk.CreateSkill({
  name = "ofl_ex__hongyan",
  tags = { Skill.Compulsory },
})

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["ofl_ex__hongyan"] = "红颜",
  [":ofl_ex__hongyan"] = "锁定技，你的♠牌视为<font color='red'>♥</font>牌；"..
  "游戏开始时，你选择获得一名其他男性角色的一个包含颜色或花色的技能。",

  ["#ofl_ex__hongyan-choice"] = "红颜：获得其中一个技能",
}

local color_and_suit_tags = {
  "颜色", "红色", "黑色",
  "花色", "♠", "♥", "♣", "♦",
  "黑桃", "红桃", "红心", "梅花", "草花", "方片", "方块",
}

hongyan:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hongyan.name)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    local skills = {}
    for _, t in ipairs(room:getOtherPlayers(player, true)) do
      if t:isMale() then
        for _, s in ipairs(t:getSkillNameList()) do
          if table.find(color_and_suit_tags, function (str)
            return string.find(Fk:translate(":"..s, "zh_CN"), str) ~= nil
          end) then
            if table.insertIfNeed(skills, s) then
              if t.deputyGeneral ~= "" and table.contains(Fk.generals[t.deputyGeneral]:getSkillNameList(true), s) then
                table.insert(targets, t.deputyGeneral)
              else
                table.insert(targets, t.general)
              end
            end
          end
        end
      end
    end
    if #skills == 0 then return end
    local choice = U.askToChooseSkills(player, {
      skill_name = hongyan.name,
      skills = skills,
      prompt = "#ofl_ex__hongyan-choice",
      generals = targets,
    })
    room:handleAddLoseSkills(player, choice)
  end,
})

hongyan:addEffect("filter", {
  card_filter = function(self, to_select, player, isJudgeEvent)
    return to_select.suit == Card.Spade and player:hasSkill(hongyan.name) and
    (table.contains(player:getCardIds("he"), to_select.id) or isJudgeEvent)
  end,
  view_as = function(self, player, to_select)
    return Fk:cloneCard(to_select.name, Card.Heart, to_select.number)
  end,
})

return hongyan
