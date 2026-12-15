-- General: 来莺儿 (tj337__laiyinger) / Skill: 沙舞
-- adapted from tenyear/pkg/tenyear_huicui/skills/shawu.lua
local shawu = fk.CreateSkill {
  name = "tj337__shawu",
}

Fk:loadTranslationTable{
  ["tj337__shawu"] = "沙舞",
  [":tj337__shawu"] = "当你使用【杀】指定一名角色为目标后，你可以弃置两张手牌或移去1个“沙”标记，对其造成1点伤害。然后若你移去了“沙”标记，你摸两张牌。",

  ["#tj337__shawu-invoke"] = "沙舞：你可执行一项，对 %dest 造成1点伤害",
  ["tj337__shawu_discard"] = "弃置两张牌",
  ["tj337__shawu_remove"] = "移去1枚“沙”标记"
}

shawu:addAuxActiveSkill("tj337__shawu_active", {
  interaction = function(self, player)
    local choices = { "tj337__shawu_discard", "tj337__shawu_remove" }
    if player:getMark("@tj337__xiaowu_sand") == 0 then
      table.remove(choices, 2)
    end

    return UI.ComboBox { choices = choices, all_choices = { "tj337__shawu_discard", "tj337__shawu_remove" } }
  end,
  card_num = function(self, player)
    return self.interaction.data == "tj337__shawu_discard" and 2 or 0
  end,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if self.interaction.data == "tj337__shawu_discard" then
      return
        #selected < 2 and
        Fk:currentRoom():getCardArea(to_select) == Card.PlayerHand and
        not player:prohibitDiscard(to_select)
    end
    return false
  end,
})

shawu:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shawu.name) and data.card.trueName == "slash" and
      (player:getMark("@tj337__xiaowu_sand") > 0 or player:getHandcardNum() > 1) and
      not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj337__shawu_active",
      prompt = "#tj337__shawu-invoke::" .. data.to.id,
    })
    if success and dat then
      event:setCostData(self, {tos = {data.to}, cards = dat.cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local draw2 = false
    if #event:getCostData(self).cards > 1 then
      room:throwCard(event:getCostData(self).cards, shawu.name, player, player)
    else
      room:removePlayerMark(player, "@tj337__xiaowu_sand")
      draw2 = true
    end
    if not data.to.dead then
      room:damage{
        from = player,
        to = data.to,
        damage = 1,
        skillName = shawu.name,
      }
    end
    if draw2 and not player.dead then
      player:drawCards(2, shawu.name)
    end
  end,
})

-- AI: 只对敌人发动；有“沙”就移去（还能摸两张），否则手牌够多时弃两张最不值钱的
shawu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" or ai.data[1] ~= "tj337__shawu_active" then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if not (to and ai:isEnemy(to)) then return nil end
    local player = ai.player
    if player:getMark("@tj337__xiaowu_sand") > 0 then
      return { {}, {}, "tj337__shawu_remove" }, 100
    end
    local hand = table.filter(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    if #hand < 3 and not (#hand == 2 and to.hp <= 1) then return nil end
    ai:sortCards(hand, "keep_value")
    return { { hand[1], hand[2] }, {}, "tj337__shawu_discard" }, 50
  end,
})

return shawu
