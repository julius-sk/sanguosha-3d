local dangfeng = fk.CreateSkill {
  name = "os__dangfeng",
}

Fk:loadTranslationTable{
  ["os__dangfeng"] = "当锋",
  [":os__dangfeng"] = "每回合每名角色限一次，你使用【杀】指定目标后，可观看其中一名目标的手牌并弃置其中一张牌。" ..
    "若此牌为非装备牌，此【杀】不可响应；若此牌为装备牌，此【杀】结算结束后，你视为对相同目标使用一张无次数限制且不计入次数的【杀】。",

  ["#os__dangfeng-ask"] = "当锋：你可观看一名目标的手牌并弃置其中一张牌",
  ["#os__dangfeng-card"] = "当锋：弃置 %src 一张手牌",

  ["$os__dangfeng1"] = "凭吾刀锋阵勇，必能杀出一片天地！",
  ["$os__dangfeng2"] = "吾自悍不畏死，阵前又何惧哉！",
}

dangfeng:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(dangfeng.name) and data.card.trueName == "slash"
      and data.firstTarget and table.find(data:getAllTargets(), function(p)
        return player:usedSkillTimes(dangfeng.name, Player.HistoryTurn, tostring(p.id)) == 0 and not p:isKongcheng()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local tos = table.filter(data:getAllTargets(), function(p)
        return player:usedSkillTimes(dangfeng.name, Player.HistoryTurn, tostring(p.id)) == 0 and not p:isKongcheng()
      end)
    local to = player.room:askToChoosePlayers(player, {
      targets = tos,
      min_num = 1,
      max_num = 1,
      skill_name = dangfeng.name,
      prompt = "#os__dangfeng-ask",
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    player:addSkillBranchUseHistory(dangfeng.name, tostring(to.id), 1)
    if to:isKongcheng() then return end
    local card = room:askToChooseCard(player, {
      target = to,
      flag = { card_data = { { to:toLogString(), to:getCardIds("h") } } },
      skill_name = dangfeng.name,
      prompt = "#os__dangfeng-card:" .. to.id,
    })
    local isEquip = Fk:getCardById(card).type == Card.TypeEquip
    room:throwCard(card, dangfeng.name, to, player)
    if isEquip then
      data.extra_data = data.extra_data or {}
      data.extra_data.os__dangfeng = data.extra_data.os__dangfeng or {}
      data.extra_data.os__dangfeng[player] = to
    else
      data:setDisresponsive()
    end
  end,
})

dangfeng:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not player.dead and data.extra_data and data.extra_data.os__dangfeng then
      local to = data.extra_data.os__dangfeng[player]
      return to and to:isAlive()
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = data.extra_data.os__dangfeng[player]
    player.room:useVirtualCard("slash", nil, player, to, dangfeng.name, true)
  end,
})

return dangfeng
