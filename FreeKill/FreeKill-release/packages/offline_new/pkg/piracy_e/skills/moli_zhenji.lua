local moli = fk.CreateSkill {
  name = "zhenji__moli",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["zhenji__moli"] = "魔力",
  [":zhenji__moli"] = "<a href='henshin_skill'>变身技</a>（0/5），当你于摸牌阶段外获得牌后，你可以展示之，若其中有黑色牌，你获得1点魔力；"..
  "结束阶段，你进行吟唱并变身。",

  ["#zhenji__moli-show"] = "魔力：是否展示你获得的牌？若有黑色，则获得1点魔力",
  ["#zhenji__moli-invoke"] = "是否要变身为 闪耀战姬·甄姬？",
}

local U = require "packages.offline_new.ofl_util"

moli:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(moli.name) then
      for _, move in ipairs(data) do
        if move.to and move.to == player and move.toArea == Player.Hand and player.phase ~= Player.Draw then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#zhenji__moli-show",
    })
  end,
  on_use = function (self, event, target, player, data)
    local cards = {}
    for _, move in ipairs(data) do
      if move.to and move.to == player and move.toArea == Player.Hand and player.phase ~= Player.Draw then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    player:showCards(cards)
    if not player.dead and player:getMark("@!mhsj_energy") < 5 then
      player.room:addPlayerMark(player, "@!mhsj_energy", 1)
    end
  end,
})

moli:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moli.name) and player.phase == Player.Finish and
      player:getMark("@!mhsj_energy") >= 5 and
      (player.general == "mhsj__zhenji" or player.deputyGeneral == "mhsj__zhenji")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = moli.name,
      data = data,
      prompt = "#zhenji__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "zhenji", "mhsj")
  end,
})

return moli
