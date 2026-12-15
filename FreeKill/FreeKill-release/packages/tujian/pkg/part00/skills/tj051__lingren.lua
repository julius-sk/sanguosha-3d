-- General: 曹婴 (tj051__caoying)
-- Skill: 凌人 (tj051__lingren)
-- adapted from ol/pkg/qifu/skills/lingren.lua (GPL-3.0)
local lingren = fk.CreateSkill{
  name = "tj051__lingren",
  related_skills = { "jianxiong", "tj016__xingshang" },
}

Fk:loadTranslationTable{
  ["tj051__lingren"] = "凌人",
  [":tj051__lingren"] = "当你使用伤害牌指定目标后，你可弃置其中一个目标角色2张牌。若这两张牌类别/花色/牌名字数/点数相同，则你获得这两张牌/回复一点体力/摸相当于其中一张牌名字数的牌/令其失去所有体力；若皆不同，你此技能本回合失效，你获得“奸雄”和“行殇”直到你下回合开始。",

  ["#tj051__lingren-choose"] = "凌人：你可以弃置其中一名目标角色的两张牌",
}

local function lingrenTargets(player, data)
  return table.filter(data.use.tos, function(p)
    if p.dead then return false end
    if p == player then
      return #table.filter(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) > 1
    end
    return #p:getCardIds("he") > 1
  end)
end

lingren:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lingren.name) and data.firstTarget and
      data.card.is_damage_card and #lingrenTargets(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = lingrenTargets(player, data),
      min_num = 1,
      max_num = 1,
      prompt = "#tj051__lingren-choose",
      skill_name = lingren.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local ids
    if to == player then
      ids = room:askToDiscard(player, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = lingren.name,
        cancelable = false,
        skip = true,
      })
    else
      ids = room:askToChooseCards(player, {
        target = to,
        min = 2,
        max = 2,
        flag = "he",
        skill_name = lingren.name,
      })
    end
    if not ids or #ids == 0 then return end
    local c1, c2 = Fk:getCardById(ids[1]), ids[2] and Fk:getCardById(ids[2]) or nil
    room:throwCard(ids, lingren.name, to, player)
    if player.dead or not c2 then return end
    local same = false
    -- same type: obtain the two cards
    if c1.type == c2.type then
      same = true
      local get = table.filter(ids, function (id)
        return room:getCardArea(id) == Card.DiscardPile
      end)
      if #get > 0 then
        room:obtainCard(player, get, true, fk.ReasonJustMove, player, lingren.name)
        if player.dead then return end
      end
    end
    -- same suit: recover 1
    if c1.suit == c2.suit and c1.suit ~= Card.NoSuit then
      same = true
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = lingren.name,
        }
        if player.dead then return end
      end
    end
    -- same name length: draw that many cards
    if c1:getNameLength() == c2:getNameLength() then
      same = true
      player:drawCards(c1:getNameLength(), lingren.name)
      if player.dead then return end
    end
    -- same number: the target loses all hp
    if c1.number == c2.number and c1.number > 0 then
      same = true
      if not to.dead and to.hp > 0 then
        room:loseHp(to, to.hp, lingren.name)
        if player.dead then return end
      end
    end
    if not same then
      room:invalidateSkill(player, lingren.name, "-turn")
      local skills = {}
      for _, s in ipairs({ "jianxiong", "tj016__xingshang" }) do
        if Fk.skills[s] and not player:hasSkill(s, true) then
          table.insert(skills, s)
        end
      end
      if #skills > 0 then
        local mark = player:getTableMark(lingren.name)
        table.insertTableIfNeed(mark, skills)
        room:setPlayerMark(player, lingren.name, mark)
        room:handleAddLoseSkills(player, table.concat(skills, "|"))
      end
    end
  end,
})

lingren:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark(lingren.name) ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local skills = player:getTableMark(lingren.name)
    room:setPlayerMark(player, lingren.name, 0)
    if #skills > 0 then
      room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"))
    end
  end,
})

-- AI：只弃敌人的牌，挑牌最多的敌人；不对自己和队友发动
lingren:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p ~= ai.player and ai:isEnemy(p) and #p:getCardIds("he") > n then
        best, n = p, #p:getCardIds("he")
      end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return lingren
