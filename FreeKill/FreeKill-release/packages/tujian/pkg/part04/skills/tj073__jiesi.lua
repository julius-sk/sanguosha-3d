-- General: tj073__zuzhongyu (族钟毓)  Skill: 捷思
-- 改编自十周年 钟毓〖捷思〗(packages/tenyear/pkg/tenyear_huicui/skills/jiesi.lua, GPL-3.0)
-- 与官方的区别：牌面写「从牌堆获得」，所以只在牌堆里找；找不到就得不到牌（官方会去弃牌堆找，再不行就摸牌堆顶）。

local jiesi = fk.CreateSkill {
  name = "tj073__jiesi",
}

Fk:loadTranslationTable{
  ["tj073__jiesi"] = "捷思",
  [":tj073__jiesi"] = "出牌阶段限一次，你可以选择一个数字，从牌堆获得一张牌名字数与之相等的牌，若获得的牌的牌名与本阶段以此法获得的均不同，"..
  "你可以弃置此牌牌名字数张牌，令此技能视为未发动过。",

  ["#tj073__jiesi"] = "捷思：选择一个数字，从牌堆获得一张牌名字数与之相等的牌",
  ["#tj073__jiesi-discard"] = "捷思：是否弃置 %arg 张牌，令〖捷思〗视为未发动过？",
}

jiesi:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj073__jiesi",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = 5,
    }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(jiesi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = table.filter(room.draw_pile, function(id)
      return Fk:getCardById(id):getNameLength() == self.interaction.data
    end)
    if #cards == 0 then return end
    local card = Fk:getCardById(room:tableRandomPick(cards))
    local yes = room:addTableMarkIfNeed(player, "tj073__jiesi-phase", card.trueName)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, jiesi.name, nil, false, player)
    if yes and not player:isNude() and not player.dead then
      local n = card:getNameLength()
      if #room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = jiesi.name,
        cancelable = true,
        prompt = "#tj073__jiesi-discard:::" .. n,
      }) == n then
        player:setSkillUseHistory(jiesi.name, 0, Player.HistoryPhase)
      end
    end
  end,
})

-- AI：受伤且手牌少时选 1（杀闪桃酒），否则选 4（四字锦囊居多）；拿到 1 字新牌名时弃一张最不值钱的牌复原
local jiesi_keep = { peach = true, jink = true, analeptic = true, nullification = true }
jiesi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local n = (ai.player:isWounded() and ai.player:getHandcardNum() <= 2) and 1 or 4
    return { {}, {}, n }, 30
  end,
})
jiesi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.min_num ~= 1 then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return not jiesi_keep[Fk:getCardById(id).trueName]
    end)
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return jiesi
