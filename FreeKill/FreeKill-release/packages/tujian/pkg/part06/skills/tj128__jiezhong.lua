-- General: tj128__guanping (关平)  Skill: tj128__jiezhong (竭忠)
-- adapted from tenyear/tenyear_ex/skills/jiezhong.lua
local jiezhong = fk.CreateSkill{
  name = "tj128__jiezhong",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj128__jiezhong"] = "竭忠",
  [":tj128__jiezhong"] = "限定技，一名角色的回合结束时，你可以将手牌摸至体力上限并使用一张牌。",

  ["#tj128__jiezhong-invoke"] = "竭忠：是否将手牌摸至体力上限，然后使用一张牌？",
  ["#tj128__jiezhong-use"] = "竭忠：你可以使用一张牌",
}

jiezhong:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiezhong.name) and
      player:usedSkillTimes(jiezhong.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiezhong.name,
      prompt = "#tj128__jiezhong-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, jiezhong.name)
    end
    if player.dead then return end
    room:askToUseRealCard(player, {
      pattern = ".",
      skill_name = jiezhong.name,
      prompt = "#tj128__jiezhong-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

-- AI (batch3): limited skill; fire when it draws >= 3 cards, or any cards at 1 hp.
jiezhong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local n = ai.player.maxHp - ai.player:getHandcardNum()
    return n >= 3 or (n >= 1 and ai.player.hp <= 1)
  end,
})

return jiezhong
