
local yilv = fk.CreateSkill({
  name = "yilv",
})

Fk:loadTranslationTable{
  ["yilv"] = "遗履",
  [":yilv"] = "每回合限一次，你成为【杀】的目标后，可以与使用者谋弈：<br>"..
  "金蝉脱壳，随机弃置其一张手牌，若为基本牌则你获得之；<br>弃履狂奔，此【杀】伤害-1。",

  ["#yilv-invoke"] = "遗履：你可以与 %dest 谋弈",
  ["yilv_jinchantuoqiao"] = "金蝉脱壳",
  ["yilv_qilvkuangben"] = "弃履狂奔",
  ["yilv_dongruoguanhuo"] = "洞若观火",
  ["yilv_kedixianji"] = "克敌先机",
  [":yilv_jinchantuoqiao"] = "谋奕成功后，随机弃置其一张手牌，若为基本牌则你获得之",
  [":yilv_qilvkuangben"] = "谋奕成功后，此【杀】伤害-1",
  [":yilv_dongruoguanhuo"] = "用于防御“金蝉脱壳”(随机弃置你一张手牌，若为基本牌则其获得之)",
  [":yilv_kedixianji"] = "用于防御“弃履狂奔”(此【杀】伤害-1)",

  ["$yilv1"] = "",
  ["$yilv2"] = "",
  ["$yilv3"] = "",
  ["$yilv4"] = "",
}

local U = require "packages.utility.utility"

yilv:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yilv.name) and
      data.card.trueName == "slash" and not data.from.dead and
      player:usedSkillTimes(yilv.name, Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yilv.name,
      prompt = "#yilv-invoke::"..data.from.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:notifySkillInvoked(player, yilv.name, "defensive", { data.from })
    player:broadcastSkillInvoke(yilv.name, 1)
    local choices = U.doStrategy(room, player, data.from,
      { "yilv_jinchantuoqiao", "yilv_qilvkuangben" },
      { "yilv_dongruoguanhuo", "yilv_kedixianji" },
    yilv.name, 1)
    if choices[1] == "yilv_jinchantuoqiao" and choices[2] ~= "yilv_dongruoguanhuo" then
      player:broadcastSkillInvoke(yilv.name, 2)
      if not data.from:isKongcheng() then
        local card = room:tableRandomPick(data.from:getCardIds("h"))
        local yes = Fk:getCardById(card).type == Card.TypeBasic
        room:throwCard(card, yilv.name, data.from, player)
        if yes and not player.dead and table.contains(room.discard_pile, card) then
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, yilv.name, nil, true, player)
        end
      end
    elseif choices[1] == "yilv_qilvkuangben" and choices[2] ~= "yilv_kedixianji" then
      player:broadcastSkillInvoke(yilv.name, 3)
      data.use.additionalDamage = (data.use.additionalDamage or 0) - 1
    else
      player:broadcastSkillInvoke(yilv.name, 4)
    end
  end,
})

return yilv
