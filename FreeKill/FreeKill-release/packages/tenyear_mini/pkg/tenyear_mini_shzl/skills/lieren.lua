
local lieren = fk.CreateSkill {
  name = "ty_m__lieren",
}

Fk:loadTranslationTable{
  ["ty_m__lieren"] = "烈刃",
  [":ty_m__lieren"] = "当你使用【杀】指定目标后，你可以与其拼点，若你赢，你获得其一张牌。",

  ["#ty_m__lieren-invoke"] = "烈刃：你可以与 %dest 拼点，若赢，你获得其一张牌",

  ["$ty_m__lieren1"] = "",
  ["$ty_m__lieren2"] = ""
}

lieren:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lieren.name) and
      data.card and data.card.trueName == "slash" and
      player:canPindian(data.to)
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = lieren.name,
      prompt = "#ty_m__lieren-invoke::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local pindian = player:pindian({ to }, lieren.name)
    if not player:isAlive() then return end
    if pindian.results[to].winner == player then
      if not to:isNude() then
        local card = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = lieren.name,
        })
        room:obtainCard(player, card, false, fk.ReasonPrey, player, lieren.name)
      end
    end
  end,
})

return lieren
