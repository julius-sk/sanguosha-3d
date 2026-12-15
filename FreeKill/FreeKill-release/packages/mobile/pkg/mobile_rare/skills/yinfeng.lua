
local yinfeng = fk.CreateSkill {
  name = "mobile__yinfeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__yinfeng"] = "隐锋",
  [":mobile__yinfeng"] = "锁定技，你造成或受到伤害时，选择一项：1.伤害来源与受伤角色本回合无法回复体力；"..
  "2.受伤角色获得此伤害牌，并于伤害结算后减1点体力上限。",

  ["mobile__yinfeng_prohibit1"] = "%dest本回合无法回复体力",
  ["mobile__yinfeng_prohibit2"] = "%src和%dest本回合无法回复体力",
  ["mobile__yinfeng_prey"] = "%dest获得此%arg并减1点体力上限",
  ["mobile__yinfeng_maxhp"] = "%dest减1点体力上限",
  ["@@mobile__yinfeng-turn"] = "禁止回复体力",

  ["$mobile__yinfeng1"] = "只待叔父一令，必除奸贼！",
  ["$mobile__yinfeng2"] = "马门犹在，老贼休想安生！",
  ["$mobile__yinfeng3"] = "伏波忠血未断，国贼自当授首！",
  ["$mobile__yinfeng4"] = "家仇在骨，当速报兄长知悉！",
}

local spec = {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    local targets = {}
    if data.from and not data.from.dead then
      table.insert(targets, data.from)
    end
    if data.to and not data.to.dead then
      table.insertIfNeed(targets, data.to)
      if data.card and room:getCardArea(data.card) == Card.Processing then
        table.insert(choices, "mobile__yinfeng_prey::"..data.to.id..":"..data.card.name)
      else
        table.insert(choices, "mobile__yinfeng_maxhp::"..data.to.id)
      end
    end
    if #targets == 1 then
      table.insert(choices, 1, "mobile__yinfeng_prohibit1::"..targets[1].id)
    elseif #targets == 2 then
      table.insert(choices, 1, "mobile__yinfeng_prohibit2:"..targets[1].id..":"..targets[2].id)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = yinfeng.name,
    })
    if choice:startsWith("mobile__yinfeng_prohibit") then
      for _, p in ipairs(targets) do
        room:setPlayerMark(p, "@@mobile__yinfeng-turn", 1)
      end
    else
      if choice:startsWith("mobile__yinfeng_prey") then
        room:moveCardTo(data.card, Card.PlayerHand, data.to, fk.ReasonJustMove, yinfeng.name, nil, true, data.to)
      end
      local current_event = room.logic:getCurrentEvent()
      while current_event.parent do
        if table.contains({ GameEvent.CardEffect,
          GameEvent.Phase, GameEvent.Turn, GameEvent.Round, GameEvent.Game }, current_event.parent.event) then
          current_event:addCleaner(function()
            if not data.to.dead then
              room:changeMaxHp(data.to, -1)
            end
          end)
          return
        else
          current_event = current_event.parent
        end
      end
    end
  end,
}

yinfeng:addEffect(fk.DamageCaused, spec)
yinfeng:addEffect(fk.DamageInflicted, spec)

yinfeng:addEffect(fk.PreHpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@mobile__yinfeng-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})

return yinfeng
