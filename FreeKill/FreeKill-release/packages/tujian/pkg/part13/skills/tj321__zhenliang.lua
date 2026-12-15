-- General: 谋卢植 (tj321__mouluzhi) / Skill: 贞良 (tj321__zhenliang)
-- original（转换技的写法参照 mobile 谋卢植〖贞良〗）。读法（见 status.json notes）：
-- * 只有扣置的“任”才能被“明置”；“任”已经明置且没有被替换时，〖贞良〗不能发动。
-- * ①“一名角色弃置”= 弃牌的执行者（被拆的牌算拆牌的人弃置）；每次弃牌只发动一次。
-- * ②“类别”= 基本 / 锦囊 / 装备。
local R = require "packages.tujian.pkg.part13.ren_util"

local zhenliang = fk.CreateSkill{
  name = "tj321__zhenliang",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj321__zhenliang"] = "贞良",
  [":tj321__zhenliang"] = "转换技，①当一名角色弃置与“任”花色相同的牌时，你可明置该“任”并令其摸两张牌；②当一名角色使用或打出的牌结算结束后，若此牌与“任”类别相同，你可明置该“任”对其造成一点伤害。",

  ["#tj321__zhenliang-draw"] = "贞良：%dest 弃置了与“任”花色相同的牌，你可以明置“任”令其摸两张牌",
  ["#tj321__zhenliang-damage"] = "贞良：%dest 使用或打出的%arg与“任”类别相同，你可以明置“任”对其造成1点伤害",
}

local function isYang(player)
  return player:getSwitchSkillState(zhenliang.name, false) == fk.SwitchYang
end

--- 本次弃牌里与扣置的“任”花色相同的：返回 { 弃牌者, “任” }
local function discardMatch(player, data)
  local hidden = R.hidden(player)
  if #hidden == 0 then return end
  for _, move in ipairs(data) do
    if move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
      local who = move.proposer or move.from
      if who and not who.dead then
        for _, info in ipairs(move.moveInfo) do
          local c = Fk:getCardById(info.cardId)
          for _, ren in ipairs(hidden) do
            if c.suit ~= Card.NoSuit and Fk:getCardById(ren).suit == c.suit then
              return who, ren
            end
          end
        end
      end
    end
  end
end

zhenliang:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenliang.name) and isYang(player) and discardMatch(player, data) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local who, ren = discardMatch(player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhenliang.name,
      prompt = "#tj321__zhenliang-draw::" .. who.id,
    }) then
      event:setCostData(self, { tos = { who }, ren = ren })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local cost = event:getCostData(self)
    R.reveal(player, cost.ren)
    local who = cost.tos[1]
    if not who.dead then who:drawCards(2, zhenliang.name) end
  end,
})

local finishSpec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(zhenliang.name) and not isYang(player) and target and not target.dead) then return false end
    return table.find(R.hidden(player), function(id) return Fk:getCardById(id).type == data.card.type end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhenliang.name,
      prompt = "#tj321__zhenliang-damage::" .. target.id .. ":" .. data.card:toLogString(),
    }) then
      local ren = table.find(R.hidden(player), function(id) return Fk:getCardById(id).type == data.card.type end)
      event:setCostData(self, { tos = { target }, ren = ren })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    R.reveal(player, cost.ren)
    if not target.dead then
      room:damage{ from = player, to = target, damage = 1, skillName = zhenliang.name }
    end
  end,
}
zhenliang:addEffect(fk.CardUseFinished, finishSpec)
zhenliang:addEffect(fk.CardRespondFinished, finishSpec)

-- AI：阳——弃牌者是友方（含自己）才令其摸两张；阴——对敌人造成伤害才发动
zhenliang:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or -1)
    if not to then return false end
    if prompt:startsWith("#tj321__zhenliang-draw") then return ai:isFriend(to) end
    return ai:getBenefitOfEvents(function(logic)
      logic:damage { from = ai.player, to = to, damage = 1, skillName = self.skill_name }
    end) > 0
  end,
})

return zhenliang
