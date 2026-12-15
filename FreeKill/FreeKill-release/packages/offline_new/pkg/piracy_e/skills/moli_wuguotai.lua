local moli = fk.CreateSkill {
  name = "wuguotai__moli",
  tags = { "HenshinSkill" },
}

Fk:loadTranslationTable{
  ["wuguotai__moli"] = "魔力",
  [":wuguotai__moli"] = "<a href='henshin_skill'>变身技</a>（0/5），游戏开始时或当牌移入/移出你的场上时，你获得1点魔力；"..
  "当你失去牌后，你进行吟唱并变身。",

  ["#wuguotai__moli-invoke"] = "是否要变身为 闪耀战姬·吴国太？",
}

local U = require "packages.offline_new.ofl_util"

moli:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(moli.name) and player:getMark("@!mhsj_energy") < 5
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(moli.name) and player:getMark("@!mhsj_energy") < 5 then
      for _, move in ipairs(data) do
        if move.to == player and (move.toArea == Card.PlayerEquip or move.toArea == Card.PlayerJudge) then
          return true
        end
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerJudge then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

moli:addEffect(fk.AfterCardsMove, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(moli.name) and player:getMark("@!mhsj_energy") >= 5 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerHand then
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
      prompt = "#wuguotai__moli-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    U.henshin(player, "wuguotai", "mhsj")
  end,
})

return moli
