local xuneng = fk.CreateSkill {
  name = "duyu__xuneng",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["duyu__xuneng"] = "蓄能",
  [":duyu__xuneng"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时、有角色弃置或使用装备牌后，你获得1点能量；"..
  "准备阶段，你进行同频并变身。",

  ["#duyu__xuneng-invoke"] = "是否要变身为 未来战士·杜预？",
}

local U = require "packages.offline_new.ofl_util"

xuneng:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuneng.name) and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xuneng.name) and
      data.card.type == Card.TypeEquip and player:getMark("@!mrss_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xuneng.name) and player:getMark("@!mrss_energy") < 5 then
      for _, move in ipairs(data) do
        if move.from and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.type == Card.TypeEquip and
              (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mrss_energy", 1)
  end,
})

xuneng:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuneng.name) and player.phase == Player.Start and
      player:getMark("@!mrss_energy") >= 5 and
      (player.general == "mrss__duyu" or player.deputyGeneral == "mrss__duyu")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xuneng.name,
      data = data,
      prompt = "#duyu__xuneng-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "duyu", "mrss")
  end,
})

return xuneng
