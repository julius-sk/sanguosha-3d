-- General: 魔貂蝉 (tj272__modiaochan) / Skill: 离间 (tj272__lijian)
-- adapted from mobile/pkg/mobile_mougong/skills/lijian.lua (FreeKill community package, GPL-3.0)
local mouLijian = fk.CreateSkill({
  name = "tj272__lijian",
})

Fk:loadTranslationTable{
  ["tj272__lijian"] = "离间",
  [":tj272__lijian"] = "出牌阶段限一次，你可以选择至少两名其他角色并弃置X-1张牌（X为你选择的角色数），这些角色依次视为对逆时针最近座次的你选择的另一名角色使用一张【决斗】。",
  ["#tj272__lijian"] = "离间：弃置%arg张牌，令%arg2名角色互相决斗！",

}

mouLijian:addEffect("active", {
  anim_type = "offensive",
  min_card_num = 1,
  min_target_num = 2,
  prompt = function (self, player, selected_cards)
    return "#tj272__lijian:::" .. #selected_cards .. ":".. (#selected_cards + 1)
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(mouLijian.name) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < #Fk:currentRoom().alive_players and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected < #selected_cards + 1 and to_select ~= player
  end,
  feasible = function (self, player, selected, selected_cards)
    return #selected > 1 and #selected == #selected_cards + 1
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, self.name, player, player)
    local tos = effect.tos
    local targets = table.simpleClone(tos)
    room:sortByAction(tos)
    for _, src in ipairs(tos) do
      if not src.dead then
        if table.contains(targets, src) then
          local dest = src:getNextAlive()
          while not table.contains(tos, dest) do
            dest = dest:getNextAlive()
          end
          if dest == src then break end
          table.removeOne(targets, src)
          room:useVirtualCard("duel", nil, src, dest, self.name)
        else
          break
        end
      end
    end
  end,
})

-- 选两名敌人互相【决斗】，弃一张最不值钱的牌；收益按两次决斗推演
mouLijian:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 4,
  think = function(self, ai)
    local enemies = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
    local cards = ai:getEnabledCards()
    if #enemies < 2 or #cards == 0 then return nil, 0 end
    ai:sortCards(cards, "keep_value")
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    local a, b = enemies[1], enemies[2]
    local duel = Fk:cloneCard("duel")
    duel.skillName = self.skill_name
    local v = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ cards[1] }, self.skill_name, ai.player, ai.player)
      logic:useCard { from = a, tos = { b }, card = duel }
      logic:useCard { from = b, tos = { a }, card = duel }
    end)
    return { { cards[1] }, { a, b } }, v
  end,
})

return mouLijian
