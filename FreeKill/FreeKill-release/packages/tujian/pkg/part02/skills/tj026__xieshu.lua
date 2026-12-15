-- General: 族钟会 (tj026__zuzhonghui) / Skill: 挟术 (tj026__xieshu)
-- adapted from ol/pkg/menfa/skills/xieshu.lua (FreeKill community package, GPL-3.0); rewritten
local xieshu = fk.CreateSkill{
  name = "tj026__xieshu",
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["tj026__xieshu"] = "挟术",
  [":tj026__xieshu"] = "当你造成或受到牌的伤害后，你可以重铸一张本回合未以此法重铸过的花色的牌，然后将X张牌蓄谋或弃置（X为此牌牌名字数）并摸等同于你已损失体力值数量张牌。",

  ["tj026__xieshu_active"] = "挟术",
  ["#tj026__xieshu-invoke"] = "挟术：你可以重铸一张牌，然后将%arg张牌蓄谋或弃置，摸%arg2张牌",
  ["#tj026__xieshu-cards"] = "挟术：选择%arg张牌蓄谋或弃置",
  ["#tj026__xieshu-choice"] = "挟术：将这些牌蓄谋，或弃置这些牌",
  ["tj026__xieshu_premeditate"] = "蓄谋",
  ["tj026__xieshu_discard"] = "弃置",
  ["@tj026__xieshu-turn"] = "挟术",
}

xieshu:addAuxActiveSkill("tj026__xieshu_active", {
  target_num = 0,
  card_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      not table.contains(player:getTableMark("@tj026__xieshu-turn"), Fk:getCardById(to_select):getSuitString(true))
  end,
})

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xieshu.name) and data.card and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "tj026__xieshu_active",
      prompt = "#tj026__xieshu-invoke:::"..data.card:getNameLength()..":"..player:getLostHp(),
      cancelable = true,
    })
    if success and dat and #dat.cards > 0 then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    room:addTableMarkIfNeed(player, "@tj026__xieshu-turn", Fk:getCardById(id):getSuitString(true))
    room:recastCard({ id }, player, xieshu.name)
    if player.dead then return end
    -- X: name length of the card that dealt the damage
    local n = math.min(data.card:getNameLength(), #player:getCardIds("he"))
    if n > 0 then
      local cards = room:askToCards(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = xieshu.name,
        prompt = "#tj026__xieshu-cards:::"..n,
        cancelable = false,
      })
      if #cards < n then
        cards = table.random(player:getCardIds("he"), n)
      end
      local choices = { "tj026__xieshu_premeditate", "tj026__xieshu_discard" }
      if table.contains(player.sealedSlots, Player.JudgeSlot) then
        table.remove(choices, 1)
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        all_choices = { "tj026__xieshu_premeditate", "tj026__xieshu_discard" },
        skill_name = xieshu.name,
        prompt = "#tj026__xieshu-choice",
      })
      if choice == "tj026__xieshu_premeditate" and table.contains(choices, choice) then
        for _, cid in ipairs(cards) do
          if player.dead then break end
          if table.contains(player:getCardIds("he"), cid) then
            U.premeditate(player, cid, xieshu.name, player)
          end
        end
      else
        room:throwCard(cards, xieshu.name, player, player)
      end
    end
    if not player.dead and player:isWounded() then
      player:drawCards(player:getLostHp(), xieshu.name)
    end
  end,
}
xieshu:addEffect(fk.Damage, spec)
xieshu:addEffect(fk.Damaged, spec)

-- AI: invoke when the cards drawn (lost hp) roughly make up for the X cards stored/discarded;
-- recast and give away the cheapest cards (stored by 蓄谋 by default).
xieshu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj026__xieshu_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local x, lost = tonumber(parts[4]) or 1, ai.player:getLostHp()
    if lost == 0 or lost < x - 1 then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, {} }, 1
  end,
})
xieshu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= xieshu.name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.min_num or 1) + 1), 1
  end,
})

return xieshu
