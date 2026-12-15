-- General: 界荀彧 (tj014__jiexunyu) / Skill: 匡祚 (tj014__kuangzuo)
-- adapted from tenyear/pkg/tenyear_star/skills/kuangzuo.lua (FreeKill community package, GPL-3.0)
local tj014__kuangzuo = fk.CreateSkill {
  name = "tj014__kuangzuo",
  tags = { Skill.Limited },
  related_skills = { "tj014__chengfeng", "tj014__tongyin" },
}

Fk:loadTranslationTable{
  ["tj014__kuangzuo"] = "匡祚",
  [":tj014__kuangzuo"] = "限定技，出牌阶段，你可以选择一名角色获得技能“承奉”（若其为主公且没有主公技，其再获得技能“统荫”），然后你尽可能将每种花色的各一张牌置于其武将牌上，称为“匡祚”。",

  ["#tj014__kuangzuo"] = "匡祚：令一名角色获得技能〖承奉〗，若其为主公且没有主公技，则额外获得〖统荫〗",
  ["#tj014__kuangzuo-ask"] = "匡祚：请将每种花色各一张牌置为 %dest 的“匡祚”牌",

}

tj014__kuangzuo:addAuxActiveSkill("tj014__kuangzuo_active", {
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).suit ~= Card.NoSuit and
      table.every(selected, function(id)
        return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
      end)
  end,
  feasible = function (self, player, selected, selected_cards)
    local suits = {}
    for _, id in ipairs(player:getCardIds("he")) do
      table.insertIfNeed(suits, Fk:getCardById(id).suit)
    end
    table.removeOne(suits, Card.NoSuit)
    return #selected_cards == #suits
  end,
})

tj014__kuangzuo:addEffect("active", {
  anim_type = "support",
  prompt = "#tj014__kuangzuo",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj014__kuangzuo.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local skills = {"tj014__chengfeng"}
    if target.role == "lord" and not table.find(target:getSkillNameList(), function(s)
      return Fk.skills[s]:hasTag(Skill.Lord)
    end) then
      table.insert(skills, "tj014__tongyin")
    end
    room:handleAddLoseSkills(target, table.concat(skills, "|"))
    if player.dead or target.dead then return end
    -- per the text, YOU place one card of each suit (as many suits as possible)
    if player:isNude() then return end
    local to = player
    local success, dat = room:askToUseActiveSkill(to, {
      skill_name = "tj014__kuangzuo_active",
      prompt = "#tj014__kuangzuo-ask::" .. target.id,
      cancelable = false,
    })
    if success and dat then
    else
      dat = {
        cards = {},
      }
      for _, id in ipairs(to:getCardIds("he")) do
        local card = Fk:getCardById(id)
        if card.suit ~= Card.NoSuit and not table.find(dat.cards, function (id2)
          return card:compareSuitWith(Fk:getCardById(id2))
        end) then
          table.insert(dat.cards, id)
        end
      end
    end
    if #dat.cards > 0 then
      target:addToPile(tj014__kuangzuo.name, dat.cards, true, tj014__kuangzuo.name, to)
    end
  end,
})

-- AI（限定技）：体力 ≤ 2 时对自己发动（“匡祚”牌当【闪】/【无懈可击】保命）；每种花色放最不值钱的一张
tj014__kuangzuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "tj014__kuangzuo_active" then
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      local picked, suits = {}, {}
      for _, id in ipairs(cards) do
        local suit = Fk:getCardById(id).suit
        if suit ~= Card.NoSuit and not suits[suit] then
          suits[suit] = true
          table.insert(picked, id)
        end
      end
      return { picked, {} }, 1
    elseif ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if player.hp > 2 or #player:getCardIds("he") < 2 then return nil end
    if not table.contains(ai:getEnabledTargets(), player) then return nil end
    return { {}, { player } }, 50
  end,
})

return tj014__kuangzuo
