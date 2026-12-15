
local haozheng = fk.CreateSkill {
  name = "haozheng",
  tags = { Skill.Compulsory }
}

Fk:loadTranslationTable{
  ["haozheng"] = "豪征",
  [":haozheng"] = "锁定技，无法洗牌时游戏继续。你的任意阶段开始时，你选择是否令一名角色将一张牌移出游戏。",

  ["#haozheng-choose"] = "豪征：你可以令一名角色将一张牌移出游戏",
  ["#haozheng-ask"] = "豪征：请将一张牌移出游戏",
}

haozheng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(haozheng.name) and
      data.phase >= Player.Start and data.phase <= Player.Finish and
      table.find(player.room.alive_players, function(p)
        return not p:isNude()
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = haozheng.name,
      prompt = "#haozheng-choose",
      cancelable = true,
    })
    if #to > 0 then
      to = to[1]
      local card = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = haozheng.name,
        prompt = "#haozheng-ask",
        cancelable = false,
      })
      local banner = room:getBanner(haozheng.name) or {}
      table.insertTableIfNeed(banner, card)
      room:setBanner(haozheng.name, banner)
      room:moveCardTo(card, Card.Void, nil, fk.ReasonJustMove, haozheng.name, nil, false, to)
    end
  end,
})

haozheng:addAcquireEffect(function (self, player, is_start, src)
  player.room:setBanner("SkipNoCardDraw", 1)
end)

haozheng:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if not table.find(room.alive_players, function (p)
    return p:hasSkill(haozheng.name, true)
  end) then
    room:setBanner("SkipNoCardDraw", nil)
  end
end)

return haozheng
