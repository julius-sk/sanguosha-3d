-- General: 界吕布 (tj270__jielvbu) / Skill: 利驭 (tj270__liyu)
-- adapted from overseas/pkg/overseas_mougong/skills/liyu.lua (FreeKill community package, GPL-3.0)
local liyu = fk.CreateSkill {
  name = "tj270__liyu",
}

Fk:loadTranslationTable{
  ["tj270__liyu"] = "利驭",
  [":tj270__liyu"] = "当你使用【杀】对其他角色造成伤害后，你可以获得其区域里至多等同于伤害数张牌，然后其摸等量张牌，若你本回合因此获得过全部类型的牌，其可以让你视为对其指定的另一名其他角色使用一张【决斗】。",

  ["#tj270__liyu-prey"] = "利驭：选择 %dest 的至多%arg张区域里的牌获得，然后其摸等量张牌（0牌确定则取消）",
  ["#tj270__liyu-duel"] = "利驭：你可以令 %src 视为对你指定的另一名角色使用一张【决斗】",

}

liyu:addEffect(fk.Damage, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return
      target == player and
      player:hasSkill(liyu.name) and
      data.to ~= player and
      data.card and
      data.card.trueName == "slash" and
      not data.to:isAllNude() and
      data.to:isAlive()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToChooseCards(
      player,
      {
        min = 0,
        max = data.damage,
        target = data.to,
        flag = "hej",
        prompt = "#tj270__liyu-prey::" .. data.to.id .. ":" .. data.damage,
        skill_name = liyu.name,
        cancelable = true,
      }
    )

    if #cards > 0 then
      event:setCostData(self, cards)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = liyu.name
    local room = player.room
    room:notifySkillInvoked(player, skillName, "offensive")

    local cards = event:getCostData(self)
    room:obtainCard(player, cards, nil, fk.ReasonPrey, player, skillName)

    local victim = data.to
    if not victim:isAlive() then
      return false
    end

    victim:drawCards(#cards, skillName)
    if not victim:isAlive() then
      return false
    end

    -- 牌面：若你本回合因此获得过全部类型的牌（只算你获得的牌，按回合累计）
    local types = player:getTableMark("tj270__liyu_types-turn")
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
    end
    room:setPlayerMark(player, "tj270__liyu_types-turn", types)

    if #types > 2 then
      local duel = Fk:cloneCard("duel")
      duel.skillName = skillName
      local duelTargets = table.filter(room:getOtherPlayers(victim, false), function(p)
        return p ~= player and player:canUseTo(duel, p)
      end)
      if #duelTargets == 0 then return end
      local tos = room:askToChoosePlayers(victim, {
        min_num = 1,
        max_num = 1,
        targets = duelTargets,
        skill_name = skillName,
        prompt = "#tj270__liyu-duel:" .. player.id,
        cancelable = true,
      })
      if #tos > 0 then
        room:useVirtualCard("duel", nil, player, tos, skillName, true)
      end
    end
  end,
})

-- 获得牌用的是 askToChooseCards（引擎暂不支持按技能挂策略）。这里只管受害者替吕布指定【决斗】目标：
-- 站在受害者一方，挑这张【决斗】收益最大的人
liyu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local user = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2]) or 0)
    if not user then return {}, 0 end
    local duel = Fk:cloneCard("duel")
    duel.skillName = self.skill_name
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 0, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:useCard { from = user, tos = { p }, card = duel }
      end,
    }
  end,
})

return liyu
