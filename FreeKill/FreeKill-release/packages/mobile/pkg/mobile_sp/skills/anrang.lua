
local anrang = fk.CreateSkill{
  name = "anrang",
  max_branches_use_time = {
    ["slash"] = {
      [Player.HistoryTurn] = 1
    },
    ["trick"] = {
      [Player.HistoryTurn] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["anrang"] = "安攘",
  [":anrang"] = "每回合各限一次，你使用【杀】或普通锦囊牌指定唯一目标时，可以将手牌调整至与目标角色相同（至多摸五张），"..
  "若因此弃牌则此牌额外结算一次。",

  ["#anrang-invoke"] = "安攘：你可以将手牌调整至%arg张，若弃牌则此%arg2额外结算一次",

  ["$anrang1"] = "",
  ["$anrang2"] = "",
}

anrang:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(anrang.name) and
      data:isOnlyTarget(data.to) and
      player:getHandcardNum() ~= data.to:getHandcardNum() then
      if data.card.trueName == "slash" then
        return anrang:withinBranchTimesLimit(player, "slash")
      elseif data.card:isCommonTrick() then
        return anrang:withinBranchTimesLimit(player, "trick")
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = anrang.name,
      prompt = "#anrang-invoke:::"..data.to:getHandcardNum()..":"..data.card:toLogString(),
    }) then
      if data.card.trueName == "slash" then
        event:setCostData(self, { history_branch = "slash" })
      elseif data.card:isCommonTrick() then
        event:setCostData(self, { history_branch = "trick" })
      end
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local n = data.to:getHandcardNum() - player:getHandcardNum()
    if n > 0 then
      player:drawCards(math.min(data.to:getHandcardNum() - player:getHandcardNum(), 5), anrang.name)
    else
      n = -n
      if #player.room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = anrang.name,
        cancelable = false,
      }) > 0 then
        data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
      end
    end
  end,
})

return anrang
