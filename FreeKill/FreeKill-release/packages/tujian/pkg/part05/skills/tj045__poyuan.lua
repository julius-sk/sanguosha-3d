-- 刘晔 (tj045__liuye) / 破垣 (tj045__poyuan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/poyuan.lua (FreeKill community package, GPL-3.0)

local tj045__poyuan = fk.CreateSkill {
  name = "tj045__poyuan",
}

Fk:loadTranslationTable{
  ["tj045__poyuan"] = "破垣",
  [":tj045__poyuan"] = "游戏开始时，或回合开始时，若你的装备区里没有【霹雳车】，则你可以将【霹雳车】置入你的装备区，否则你可以弃置一名其他角色的至多两张牌。",

  ["#tj045__poyuan-choose"] = "破垣：你可以弃置一名其他角色至多两张牌",
  ["#tj045__poyuan-invoke"] = "破垣：你可以装备【霹雳车】",

}

-- the catapult is a derived card of the tenyear package; do nothing if it is not installed
local function catapultIds(room)
  if Fk.all_card_types["ty__catapult"] == nil then return {} end
  return room:prepareDeriveCards({{ "ty__catapult", Card.Diamond, 9 }}, tj045__poyuan.name)
end

tj045__poyuan:addEffect(fk.GameStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj045__poyuan.name) then
      local catapult = table.find(catapultIds(player.room), function (id)
        return player.room:getCardArea(id) == Card.Void
      end)
      return catapult and player:canMoveCardIntoEquip(catapult)
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj045__poyuan.name,
      prompt = "#tj045__poyuan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local catapult = table.find(catapultIds(room), function (id)
      return player.room:getCardArea(id) == Card.Void
    end)
    if catapult then
      room:setCardMark(Fk:getCardById(catapult), MarkEnum.DestructOutMyEquip, 1)
      room:moveCardIntoEquip(player, catapult, tj045__poyuan.name, true, player)
    end
  end,
})

tj045__poyuan:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj045__poyuan.name) then
      if table.find(player:getEquipments(Card.SubtypeTreasure), function(id)
        return Fk:getCardById(id).name == "ty__catapult"
      end) then
        return table.find(player.room:getOtherPlayers(player, false), function(p)
          return not p:isNude()
        end)
      else
        local catapult = table.find(catapultIds(player.room), function (id)
          return player.room:getCardArea(id) == Card.Void
        end)
        return catapult and player:canMoveCardIntoEquip(catapult)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if table.find(player:getEquipments(Card.SubtypeTreasure), function(id)
      return Fk:getCardById(id).name == "ty__catapult"
    end) then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj045__poyuan-choose",
        skill_name = tj045__poyuan.name,
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    elseif room:askToSkillInvoke(player, {
        skill_name = tj045__poyuan.name,
        prompt = "#tj045__poyuan-invoke",
      }) then
      event:setCostData(self, nil)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if event:getCostData(self) ~= nil then
      local to = event:getCostData(self).tos[1]
      local cards = room:askToChooseCards(player, {
        target = to,
        min = 1,
        max = 2,
        flag = "he",
        skill_name = tj045__poyuan.name,
      })
      room:throwCard(cards, tj045__poyuan.name, to, player)
    else
      local catapult = table.find(catapultIds(room), function (id)
        return player.room:getCardArea(id) == Card.Void
      end)
      if catapult then
        room:setCardMark(Fk:getCardById(catapult), MarkEnum.DestructOutMyEquip, 1)
        room:moveCardIntoEquip(player, catapult, tj045__poyuan.name, true, player)
      end
    end
  end,
})

tj045__poyuan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

tj045__poyuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        local ret, _ = ai:askToChooseCards({
          min = 1,
          max = 2,
          cards = p:getCardIds("he"),
          skill_name = self.skill_name,
          data = {
            toArea = Card.DiscardPile,
            reason = fk.ReasonDiscard,
            proposer = ai.player,
          }
        })
        logic:throwCard(ret, self.skill_name, p, ai.player)
      end,
    })
  end,
})

return tj045__poyuan
