-- General: tj063__heguozhao (合郭照)  Skill: 尊位
-- adapted from jsrg/pkg/conclusion/skills/zunwei.lua

local zunwei = fk.CreateSkill {
  name = "tj063__zunwei",
  dynamic_desc = function (self, player)
    if #player:getTableMark(self.name) == 3 then
      return "dummyskill"
    else
      local choices = {}
      for i = 1, 3, 1 do
        if not table.contains(player:getTableMark(self.name), "tj063__zunwei"..i) then
          table.insert(choices, Fk:translate("tj063__zunwei"..i))
        else
          table.insert(choices, "<font color=\'gray\'>"..Fk:translate("tj063__zunwei"..i).."</font>")
        end
      end
      return "tj063__zunwei_inner:"..table.concat(choices, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["tj063__zunwei"] = "尊位",
  [":tj063__zunwei"] = "出牌阶段限一次，你可以选择一名其他角色并选择一项（每个选项限一次）：1.将手牌数摸至与该角色相同（至多摸五张）；2.将该角色装备区里的牌移至你的装备区，直到你装备区里的牌数不少于其；3.将体力值回复至与该角色相同。",

  [":tj063__zunwei_inner"] = "出牌阶段限一次，你可以选择一名其他角色，选择执行以下一项，然后移除该选项：{1}。",

  ["#tj063__zunwei"] = "尊位：选择一名其他角色并执行一项效果",
  ["tj063__zunwei1"] = "将手牌摸至与其相同（最多摸五张）",
  ["tj063__zunwei2"] = "将其装备移动给你直到不少于其",
  ["tj063__zunwei3"] = "回复体力至与其相同",
}

zunwei:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, zunwei.name, 0)
end)

zunwei:addEffect("active", {
  anim_type = "control",
  prompt = "#tj063__zunwei",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local choices, all_choices = {}, {}
    for i = 1, 3 do
      local choice = "tj063__zunwei"..i
      table.insert(all_choices, choice)
      if not table.contains(player:getTableMark(zunwei.name), choice) then
        table.insert(choices, choice)
      end
    end
    return UI.ComboBox {choices = choices, all_choices = all_choices}
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(zunwei.name, Player.HistoryPhase) == 0 and
      table.find({1, 2, 3}, function (i)
        return not table.contains(player:getTableMark(zunwei.name), "tj063__zunwei"..i)
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return self.interaction.data and #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice = self.interaction.data
    room:addTableMark(player, zunwei.name, choice)
    if choice == "tj063__zunwei1" then
      local x = math.min(target:getHandcardNum() - player:getHandcardNum(), 5)
      if x > 0 then
        player:drawCards(x, zunwei.name)
      end
    elseif choice == "tj063__zunwei2" then
      while not (player.dead or target.dead) and
        #player:getCardIds("e") < #target:getCardIds("e") and
        target:canMoveCardsInBoardTo(player, "e") do
        room:askToMoveCardInBoard(player, {
          target_one = target,
          target_two = player,
          skill_name = zunwei.name,
          flag = "e",
          move_from = target,
        })
      end
    elseif choice == "tj063__zunwei3" and player:isWounded() then
      local x = target.hp - player.hp
      if x > 0 then
        room:recover{
          who = player,
          num = math.min(player.maxHp - player.hp, x),
          recoverBy = player,
          skillName = zunwei.name,
        }
      end
    end
  end,
})

-- AI：每项只能用一次，只在划算时用：摸至少3张；抢敌人的装备；回复至少2点或体力≤2时回复。
zunwei:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local used = player:getTableMark(zunwei.name)
    local best, best_val = nil, 0
    for _, to in ipairs(ai.room:getOtherPlayers(player, false)) do
      local opts = {}
      local x = math.min(to:getHandcardNum() - player:getHandcardNum(), 5)
      if x >= 3 then opts.tj063__zunwei1 = 60 * x end
      if ai:isEnemy(to) and #player:getCardIds("e") < #to:getCardIds("e") and to:canMoveCardsInBoardTo(player, "e") then
        opts.tj063__zunwei2 = 150
      end
      local r = math.min(player.maxHp - player.hp, to.hp - player.hp)
      if r >= 2 or (r >= 1 and player.hp <= 2) then opts.tj063__zunwei3 = 200 * r end
      for choice, v in pairs(opts) do
        if not table.contains(used, choice) and v > best_val then
          best, best_val = { {}, { to }, choice }, v
        end
      end
    end
    return best, best_val
  end,
})

return zunwei
