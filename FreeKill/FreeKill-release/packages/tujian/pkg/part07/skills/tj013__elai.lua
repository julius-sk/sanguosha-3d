-- General: 界典韦 (tj013__jiedianwei) / Skill: 恶来
-- original
local elai = fk.CreateSkill {
  name = "tj013__elai",
}

Fk:loadTranslationTable{
  ["tj013__elai"] = "恶来",
  [":tj013__elai"] = "出牌阶段开始时/当你受到伤害后，你令一名角色摸X张牌，然后你可与你选择的一名角色/伤害来源拼点，若你赢，你弃置其X张牌。（X为你已失去的体力值）",
  ["#tj013__elai-draw"] = "恶来：令一名角色摸%arg张牌",
  ["#tj013__elai-pindian"] = "恶来：你可以与一名角色拼点，若你赢，你弃置其%arg张牌",
  ["#tj013__elai-pindian-from"] = "恶来：你可以与 %dest 拼点，若你赢，你弃置其%arg张牌",
}

---@param player ServerPlayer
---@param to ServerPlayer
---@param x integer
local function elaiPindian(player, to, x)
  local room = player.room
  local pindian = player:pindian({ to }, elai.name)
  if pindian.results[to] and pindian.results[to].winner == player and x > 0 and
    not player.dead and not to.dead and not to:isNude() then
    local n = math.min(x, #to:getCardIds("he"))
    local ids = room:askToChooseCards(player, {
      target = to,
      min = n,
      max = n,
      flag = "he",
      skill_name = elai.name,
    })
    if #ids > 0 then
      room:throwCard(ids, elai.name, to, player)
    end
  end
end

---@param player ServerPlayer
local function elaiDraw(player, event, self)
  local room = player.room
  local x = player:getLostHp()
  local tos = room:askToChoosePlayers(player, {
    targets = room.alive_players,
    min_num = 1,
    max_num = 1,
    skill_name = elai.name,
    prompt = "#tj013__elai-draw:::" .. x,
    cancelable = false,
  })
  local to = tos[1] or player
  if x > 0 then
    to:drawCards(x, elai.name)
  end
  return x
end

elai:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(elai.name) and player.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = elaiDraw(player, event, self)
    if player.dead then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = elai.name,
      prompt = "#tj013__elai-pindian:::" .. x,
      cancelable = true,
    })
    if #tos > 0 then
      elaiPindian(player, tos[1], x)
    end
  end,
})

elai:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(elai.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = elaiDraw(player, event, self)
    if player.dead then return end
    local from = data.from
    if from and not from.dead and from ~= player and player:canPindian(from) and
      room:askToSkillInvoke(player, {
        skill_name = elai.name,
        prompt = "#tj013__elai-pindian-from::" .. from.id .. ":" .. x,
      }) then
      elaiPindian(player, from, x)
    end
  end,
})

-- 拼点值得打：手里有大点（或武器牌，配合「戟魂」），且对方是有牌的敌人
local function elaiWorth(ai, to)
  if not (to and ai:isEnemy(to)) or ai.player:getLostHp() == 0 or to:isNude() then return false end
  return table.find(ai.player:getCardIds("h"), function(id)
    local c = Fk:getCardById(id)
    return c.number >= 10 or c.sub_type == Card.SubtypeWeapon
  end) ~= nil
end
elai:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):find("pindian") then
      local best
      for _, p in ipairs(targets) do
        if elaiWorth(ai, p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
      end
      return best and { best } or {}, 1
    end
    -- 摸牌：给自己（手牌少的友方优先）
    local best = ai.player
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and p:getHandcardNum() + 1 < best:getHandcardNum() then best = p end
    end
    return { best }, 1
  end,
})
elai:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    return elaiWorth(ai, ai.room:getPlayerById(tonumber(parts[3]) or 0))
  end,
})

return elai
