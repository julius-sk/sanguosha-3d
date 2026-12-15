-- General: 界关羽 (tj099__jieguanyu) / Skill: 念恩 (tj099__nianen)
-- adapted from jsrg/pkg/continue/skills/nianen.lua (FreeKill community package, GPL-3.0)
local tj099__nianen = fk.CreateSkill {
  name = "tj099__nianen",
}

Fk:loadTranslationTable{
  ["tj099__nianen"] = "念恩",
  [":tj099__nianen"] = "你可以将一张牌当任意基本牌使用或打出，然后若你以此法转化后的牌不为红色普通【杀】，则直到此回合结束，你视为拥有“马术”且不能发动本技能。",

  ["#tj099__nianen"] = "念恩：将一张牌当任意基本牌使用或打出，若转化后的牌不为红色普【杀】，“念恩”失效且本回合获得“马术”",

}

tj099__nianen:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  mute = true,
  prompt = "#tj099__nianen",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(tj099__nianen.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = tj099__nianen.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:notifySkillInvoked(player, tj099__nianen.name)
    if use.card.name ~= "slash" or use.card.color ~= Card.Red then
      player:broadcastSkillInvoke(tj099__nianen.name, math.random(3, 4))
      room:invalidateSkill(player, tj099__nianen.name, "-turn")
      local curTurn = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if not player:hasSkill("mashu", true) and curTurn then
        room:handleAddLoseSkills(player, "mashu")
        curTurn:addCleaner(function()
          room:handleAddLoseSkills(player, "-mashu")
        end)
      end
    else
      player:broadcastSkillInvoke(tj099__nianen.name, math.random(1, 2))
    end
  end,
})

-- AI：出牌阶段把最不值钱的红色牌当普通【杀】用（红杀不会令念恩失效）；闪/桃/酒等响应走引擎默认（任意牌转化）。
tj099__nianen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not (spec and table.contains(spec.choices or {}, "slash")) then return nil end
    ai.handler:update("Interaction", "1", "update", "slash")
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return c.color == Card.Red and c.trueName ~= "peach" and c.trueName ~= "slash"
    end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, targets, "slash" }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best, best_val
  end,
})

return tj099__nianen
