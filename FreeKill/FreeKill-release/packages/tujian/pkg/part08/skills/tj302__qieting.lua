-- General: 谋蔡夫人 (tj302__moucaifuren)
-- Skill: 窃听 (tj302__qieting)
-- adapted from mini/pkg/mini_yj/skills/qieting.lua

local qieting = fk.CreateSkill {
  name = "tj302__qieting",
}

Fk:loadTranslationTable{
  ["tj302__qieting"] = "窃听",
  [":tj302__qieting"] = "其他角色的回合结束时，若其手牌数大于你，则你摸一张牌; 若其未于此回合内对你造成过伤害，你可以选择一项：1.观看其两张手牌并获得其中一张牌；2.将其装备区里的一张牌置入你的装备区；3.摸一张牌。若其本回合对你造成的伤害大于1，你可以令你与其翻面。",

  ["#tj302__qieting-choice"] = "窃听：你可以选择一项",
  ["tj302__qieting_prey"] = "观看%dest两张手牌并获得其中一张",
  ["tj302__qieting_move"] = "将%dest装备区里的一张牌置入你的装备区",
  ["#tj302__qieting-turnover"] = "窃听：是否令你与 %dest 翻面？",
}

---@param room Room
---@param player ServerPlayer
---@param target ServerPlayer
---@return integer @ total damage target dealt to player this turn
local function damageToMe(room, player, target)
  local n = 0
  room.logic:getActualDamageEvents(999, function(e)
    if e.data.from == target and e.data.to == player then
      n = n + e.data.damage
    end
  end, Player.HistoryTurn)
  return n
end

qieting:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qieting.name) and player ~= target
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- part 1: draw if the turn owner has more hand cards
    if not target.dead and target:getHandcardNum() > player:getHandcardNum() then
      player:drawCards(1, qieting.name)
      if player.dead then return end
    end
    local n = damageToMe(room, player, target)
    -- part 2: no damage to you this turn
    if n == 0 then
      local all_choices = { "tj302__qieting_prey::" .. target.id, "tj302__qieting_move::" .. target.id, "draw1", "Cancel" }
      local choices = { "draw1", "Cancel" }
      if not target.dead then
        if target:canMoveCardsInBoardTo(player, "e") then
          table.insert(choices, 1, all_choices[2])
        end
        if not target:isKongcheng() then
          table.insert(choices, 1, all_choices[1])
        end
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        all_choices = all_choices,
        skill_name = qieting.name,
        prompt = "#tj302__qieting-choice",
      })
      if choice == "draw1" then
        player:drawCards(1, qieting.name)
      elseif choice:startsWith("tj302__qieting_prey") then
        local handcards = target:getCardIds("h")
        if #handcards > 0 then
          local id = handcards[1]
          if #handcards > 1 then
            local two = room:tableRandomPick(handcards, 2)
            local chosen = room:askToChooseCardsAndChoice(player, {
              cards = two,
              choices = { "OK" },
              min_num = 1,
              max_num = 1,
              skill_name = qieting.name,
            })
            id = (type(chosen) == "table" and chosen[1]) or two[1]
          end
          room:obtainCard(player, id, false, fk.ReasonPrey, player, qieting.name)
        end
      elseif choice:startsWith("tj302__qieting_move") then
        room:askToMoveCardInBoard(player, {
          target_one = target,
          target_two = player,
          skill_name = qieting.name,
          flag = "e",
          move_from = target,
        })
      end
    end
    -- part 3: more than 1 damage to you this turn
    if n > 1 and not player.dead and not target.dead and
      room:askToSkillInvoke(player, {
        skill_name = qieting.name,
        prompt = "#tj302__qieting-turnover::" .. target.id,
      }) then
      player:turnOver()
      if not target.dead then
        target:turnOver()
      end
    end
  end,
})

-- 选项：对敌方优先夺装备、其次拿手牌；对友方只摸牌
qieting:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local target = ai.room.current
    if target and ai:isEnemy(target) then
      for _, key in ipairs({ "tj302__qieting_move", "tj302__qieting_prey" }) do
        local c = table.find(choices, function(s) return s:startsWith(key) end)
        if c then return { c }, 1 end
      end
    end
    return { "draw1" }, 1
  end,
})
-- 双方翻面：按收益算（自己背面朝上时翻回来、敌人被翻都算收益）
qieting:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local target = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]))
    if not target then return false end
    return ai:getBenefitOfEvents(function(logic)
      logic:turnOver(ai.player)
      logic:turnOver(target)
    end) > 0
  end,
})

return qieting
