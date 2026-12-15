
local zhaoxiong = fk.CreateSkill {
  name = "ofl__zhaoxiong",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__zhaoxiong"] = "昭凶",
  [":ofl__zhaoxiong"] = "限定技，出牌阶段，你可以选择一名角色，令所有其他角色展示手牌中的所有【杀】，"..
  "未展示的角色受到你造成的1点伤害，然后展示【杀】的角色依次对你选择的目标使用其所有【杀】。",

  ["#ofl__zhaoxiong"] = "昭凶：指定一名角色，所有其他角色展示手牌中的【杀】并对其使用！",

  ["$ofl__zhaoxiong1"] = "天下名为曹姓，实归吾司马一族！",
  ["$ofl__zhaoxiong2"] = "陛下有罪，吾当治之以对天下！",
}

zhaoxiong:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__zhaoxiong",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhaoxiong.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local tos = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        local cards = table.filter(p:getCardIds("h"), function (id)
          return Fk:getCardById(id).trueName == "slash"
        end)
        if #cards > 0 then
          p:showCards(cards)
          table.insert(tos, p)
        else
          room:damage{
            from = player,
            to = p,
            damage = 1,
            skillName = zhaoxiong.name,
          }
        end
      end
    end
    for _, p in ipairs(tos) do
      if target.dead then return end
      while not p.dead and not target.dead do
        local cards = table.filter(p:getCardIds("h"), function (id)
          return Fk:getCardById(id).trueName == "slash" and not p:isProhibited(target, Fk:getCardById(id))
        end)
        if #cards > 0 then
          local use = {
            from = p,
            tos = { target },
            card = Fk:getCardById(room:tableRandomPick(cards)),
            extraUse = true,
          }
          room:delay(800)
          room:useCard(use)
        else
          break
        end
      end
    end
  end,
})

return zhaoxiong
