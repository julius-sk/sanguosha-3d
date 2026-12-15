-- General: 界吕蒙 (tj187__jielvmeng) / Skill: 攻心 (tj187__gongxin)
-- adapted from shzl/pkg/god/skills/gongxin.lua (FreeKill community package, GPL-3.0)
-- 【白衣渡江】 = crossing_the_river_in_white (packages/tujian/pkg/cards).
local gongxin = fk.CreateSkill {
  name = "tj187__gongxin",
}

Fk:loadTranslationTable{
  ["tj187__gongxin"] = "攻心",
  [":tj187__gongxin"] = "出牌阶段限一次，你可以观看一名其他角色的手牌，然后你可以展示其中的一张♥牌并选择一项：1.弃置其所有同名牌；2.将其所有与此牌点数相同的牌置于牌堆顶；3.你将一张同名牌或点数相同的牌当【白衣渡江】使用。",

  ["#tj187__gongxin"] = "攻心：观看一名其他角色的手牌",
  ["#tj187__gongxin-view"] = "攻心：观看%dest的手牌，可以展示其中一张<font color='red'>♥</font>牌并选择一项",
  ["tj187__gongxin_discard"] = "弃置其所有同名牌",
  ["tj187__gongxin_put"] = "将其所有点数相同的牌置于牌堆顶",
  ["tj187__gongxin_use"] = "将一张同名或点数相同的牌当【白衣渡江】使用",
  ["#tj187__gongxin-use"] = "攻心：将一张同名或点数相同的牌当【白衣渡江】使用",
}

-- internal name of the card 【白衣渡江】, should some package provide it
local BAIYI_CARD = "crossing_the_river_in_white"

gongxin:addEffect("active", {
  anim_type = "control",
  prompt = "#tj187__gongxin",
  target_num = 1,
  card_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(gongxin.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = target:getCardIds("h")
    local hearts = table.filter(cards, function (id)
      return Fk:getCardById(id).suit == Card.Heart
    end)
    local choices = {"tj187__gongxin_discard", "tj187__gongxin_put"}
    if Fk.all_card_types[BAIYI_CARD] ~= nil then
      table.insert(choices, "tj187__gongxin_use")
    end
    local ids, choice = room:askToChooseCardsAndChoice(player, {
      cards = hearts,
      choices = choices,
      skill_name = gongxin.name,
      prompt = "#tj187__gongxin-view::" .. target.id,
      cancel_choices = {"Cancel"},
      min_num = 1,
      max_num = 1,
      all_cards = cards
    })
    if not ids or #ids == 0 or choice == "Cancel" or not table.contains(choices, choice) then return end
    local shown = Fk:getCardById(ids[1])
    local name, number = shown.trueName, shown.number
    target:showCards(ids)
    if player.dead then return end
    if choice == "tj187__gongxin_discard" then
      if target.dead then return end
      local throw = table.filter(target:getCardIds("he"), function (id)
        return Fk:getCardById(id).trueName == name
      end)
      if #throw > 0 then
        room:throwCard(throw, gongxin.name, target, player)
      end
    elseif choice == "tj187__gongxin_put" then
      if target.dead then return end
      local put = table.filter(target:getCardIds("he"), function (id)
        return Fk:getCardById(id).number == number
      end)
      if #put > 0 then
        room:moveCards({
          ids = put,
          from = target,
          toArea = Card.DrawPile,
          moveReason = fk.ReasonPut,
          skillName = gongxin.name,
          proposer = player,
          moveVisible = true,
        })
      end
    elseif choice == "tj187__gongxin_use" then
      local mine = table.filter(player:getCardIds("he"), function (id)
        local c = Fk:getCardById(id)
        return c.trueName == name or c.number == number
      end)
      if #mine > 0 then
        room:askToUseVirtualCard(player, {
          name = BAIYI_CARD,
          skill_name = gongxin.name,
          prompt = "#tj187__gongxin-use",
          cancelable = true,
          card_filter = {
            n = 1,
            cards = mine,
          },
        })
      end
    end
  end,
})

-- AI: look at the enemy with the most hand cards (the follow-up pick uses the engine default:
-- a random ♥ card + "discard all same-named", so never aim it at friends)
gongxin:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p:getHandcardNum() > n then
        best, n = p, p:getHandcardNum()
      end
    end
    if best then return { {}, { best } }, 40 + 10 * n end
  end,
})

return gongxin
