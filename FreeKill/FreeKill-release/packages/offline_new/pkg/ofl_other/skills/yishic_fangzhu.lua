
local fangzhu = fk.CreateSkill {
  name = "yishic__fangzhu",
}

Fk:loadTranslationTable{
  ["yishic__fangzhu"] = "放逐",
  [":yishic__fangzhu"] = "当你受到伤害后，你可以令曹丕翻面，然后其摸X张牌（X为你已损失的体力值）。",

  ["#yishic__fangzhu-choose"] = "放逐：你可以令曹丕翻面，然后其摸%arg张牌",

  ["$yishic__fangzhu1"] = "死罪可免，活罪难赦！",
  ["$yishic__fangzhu2"] = "给我翻过来！",
}

fangzhu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fangzhu.name) and
      table.find(player:getTableMark("yishic"), function (p)
        return not p.dead and p ~= player
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = player:getTableMark("yishic"),
      skill_name = fangzhu.name,
      prompt = "#yishic__fangzhu-choose:::" .. player:getLostHp(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    to:turnOver()
    if not to.dead and player:getLostHp() > 0 then
      to:drawCards(player:getLostHp(), "fangzhu")
    end
  end,
})

fangzhu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = fangzhu.name,
      benefit_func = function (logic, p)
        logic:setPlayerProperty(p, "faceup", not p.faceup)
        logic:drawCards(p, ai.player:getLostHp(), fangzhu.name)
      end,
    })
  end,
})

return fangzhu
