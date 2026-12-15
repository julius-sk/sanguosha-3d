
local yishe = fk.CreateSkill{
  name = "wzzz__yishe",
  derived_piles = "zhanglu_mi",
}

Fk:loadTranslationTable{
  ["wzzz__yishe"] = "义舍",
  [":wzzz__yishe"] = "游戏开始时或结束阶段，若“米”数量小于3，你可以摸两张牌，然后将两张牌置于武将牌上，称为“米”；"..
  "当你移去最后一张“米”时，你可以回复1点体力。",

  ["#wzzz__yishe-recover"] = "义舍：你可以回复1点体力",

  ["$wzzz__yishe1"] = "哈哈哈哈，汉中永享乐土，市民皆可果腹。",
  ["$wzzz__yishe2"] = "义济万民，恩舍四方。",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, yishe.name)
    if player:isNude() or player.dead then return end
    local cards = room:askToCards(player, {
      min_num = 2,
      max_num = 2,
      include_equip = true,
      skill_name = yishe.name,
      prompt = "#yishe-ask",
      cancelable = false,
    })
    player:addToPile("zhanglu_mi", cards, true, yishe.name)
  end,
}

yishe:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yishe.name) and #player:getPile("zhanglu_mi") < 3
  end,
  on_use = spec.on_use,
})

yishe:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yishe.name) and player.phase == Player.Finish and
      #player:getPile("zhanglu_mi") < 3
  end,
  on_use = spec.on_use,
})

yishe:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yishe.name) and #player:getPile("zhanglu_mi") == 0 and player:isWounded() then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromSpecialName == "zhanglu_mi" then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yishe.name,
      prompt = "#wzzz__yishe-recover",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = yishe.name,
    }
  end,
})

return yishe
