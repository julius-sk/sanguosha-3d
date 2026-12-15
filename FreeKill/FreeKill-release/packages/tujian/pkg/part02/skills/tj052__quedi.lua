-- General: 文鸯 (tj052__wenyang) / Skill: 却敌 (tj052__quedi)
-- adapted from mobile/pkg/mobile_shiji/skills/quedi.lua (FreeKill community package, GPL-3.0)
local tj052__quedi = fk.CreateSkill {
  name = "tj052__quedi",
}

Fk:loadTranslationTable{
  ["tj052__quedi"] = "却敌",
  [":tj052__quedi"] = "每回合限一次，当你使用【杀】或【决斗】指定唯一目标后，你可以选择一项：1.获得其一张手牌；2.弃置一张基本牌，令此【杀】或【决斗】伤害+1；背水：你减少1点体力上限。",

  ["#tj052__quedi-choice"] = "却敌：你可以是否对 %dest 发动“却敌”？（已用：%arg/%arg2）",
  ["tj052__quedi_prey"] = "获得%dest一张手牌",
  ["tj052__quedi_damage"] = "弃一张基本牌，令此【%arg】伤害+1",
  ["tj052__quedi_beishui"] = "背水：减1点体力上限",
  ["#tj052__quedi-discard"] = "却敌：你可以弃置一张基本牌，令此【%arg】伤害+1",

}

tj052__quedi:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj052__quedi.name) and
      player:usedSkillTimes(tj052__quedi.name, Player.HistoryTurn) < (1 + player:getMark("tj052__choujue_buff-turn")) and
      table.contains({ "slash", "duel" }, data.card.trueName) and
      data:isOnlyTarget(data.to) and not (data.to:isKongcheng() and player:isKongcheng())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "tj052__quedi_prey::"..data.to.id, "tj052__quedi_damage:::"..data.card.trueName, "tj052__quedi_beishui", "Cancel" }
    local choices = table.simpleClone(all_choices)
    if player:isKongcheng() then
      table.remove(choices, 2)
    end
    if data.to:isKongcheng() then
      table.remove(choices, 1)
    end
    local prompt = "#tj052__quedi-choice::"..data.to.id..":"..player:usedSkillTimes(tj052__quedi.name, Player.HistoryTurn)..":"
    ..(1 + player:getMark("tj052__choujue_buff-turn"))
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj052__quedi.name,
      prompt = prompt,
      all_choices = all_choices,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {tos = {data.to}, choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if not choice:startsWith("tj052__quedi_damage") and data.to:isAlive() and not data.to:isKongcheng() then
      local id = room:askToChooseCard(player, {
        target = data.to,
        flag = "h",
        skill_name = tj052__quedi.name,
      })
      room:obtainCard(player, id, false, fk.ReasonPrey, player, tj052__quedi.name)
      if player.dead then return end
    end
    if not choice:startsWith("tj052__quedi_prey") then
      if #room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj052__quedi.name,
        pattern = ".|.|.|.|.|basic",
        cancelable = true,
        prompt = "#tj052__quedi-discard:::" .. data.card.trueName,
      }) > 0 then
        data.additionalDamage = (data.additionalDamage or 0) + 1
        if player.dead then return end
      end
    end
    if choice == "tj052__quedi_beishui" then
      room:changeMaxHp(player, -1)
    end
  end,
})

-- AI：只对敌人发动。有多余的基本牌（闪桃以外，或基本牌≥2）就加伤；已掉体力（上限>体力+1）且两项都能做时背水；否则拿手牌。
local function quediSpare(ai)
  local basics = table.filter(ai.player:getCardIds("h"), function(id)
    return Fk:getCardById(id).type == Card.TypeBasic
  end)
  ai:sortCards(basics, "keep_value")
  if #basics >= 2 or (#basics == 1 and not table.contains({ "jink", "peach" }, Fk:getCardById(basics[1]).trueName)) then
    return basics[1]
  end
end
tj052__quedi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3] or ""))
    if not (to and ai:isEnemy(to)) then return { "Cancel" }, 0 end
    local function find(prefix)
      return table.find(choices, function(c) return c:startsWith(prefix) end)
    end
    local prey, dmg, beishui = find("tj052__quedi_prey"), find("tj052__quedi_damage"), find("tj052__quedi_beishui")
    local spare = quediSpare(ai)
    if beishui and prey and dmg and spare and ai.player.maxHp > ai.player.hp + 1 then return { beishui }, 1 end
    if dmg and spare then return { dmg }, 1 end
    if prey then return { prey }, 1 end
    return { "Cancel" }, 0
  end,
})
tj052__quedi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return tj052__quedi
