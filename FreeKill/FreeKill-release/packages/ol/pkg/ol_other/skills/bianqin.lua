
local bianqin = fk.CreateSkill {
  name = "bianqin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["bianqin"] = "辨琴",
  [":bianqin"] = "锁定技，游戏开始时，你获得三张乐谱。"..
  "你的回合开始时，你刷新一张乐谱或摸两张牌，本回合所有角色的牌为“笳音”牌，根据点数取余为：1宫、2商、3角、4清、5徵、6羽、7变。",

  ["@[bianqin]"] = "乐谱",
  ["@bianqin-turn"] = "",
  ["bianqin_refresh_skill"] = "刷新技能",
  ["bianqin_refresh_score"] = "刷新乐谱",

  ["$bianqin1"] = "三才者，天地人，今辨琴，知妙音。",
  ["$bianqin2"] = "哒哒，哒哒，哒哒~",
}

Fk:addQmlMark{
  name = bianqin.name,
  qml = function(name, value, p)
    local ret = table.map(value, function (v)
      return {
        general = v.general,
        skill = v.skill,
        score = v.score,
        record = v.record,
      }
    end)
    return {
      url = "packages/ol/qml/BianQinMark.qml",
      prop = {
        name = name,
        value = ret,
      },
    }
  end,
  how_to_show = function(name, value, p)
    return ""
  end,
}

---@param player ServerPlayer
local function setBianqinMark(player)
  local room = player.room
  local mark = player:getTableMark("@[bianqin]")
  --随机三名武将
  if #mark < 3 then
    local generals = room:tableRandomPick(room.general_pile, 3 - #mark)
    for _, g in ipairs(generals) do
      local dat = { general = g }
      --每名武将各一个技能（按理说不会出现重复技能和限定技之类，此处不管）
      --线上为一个100+的技能池且有小概率出现重复技能
      local skills = Fk.generals[g]:getSkillNameList()
      local skill = #skills > 0 and room:tableRandomPick(skills) or "biyue"  --保底闭月技能
      dat.skill = skill
      --随机长度3~5的乐谱
      local score, record = "", ""
      for _ = 1, room:random(3, 5) do
        score = score..room:random(1, 7)
        --如果对应位为0则已点亮
        record = record.."1"
      end
      dat.score, dat.record = score, record
      table.insert(mark, dat)
    end
    room:setPlayerMark(player, "@[bianqin]", mark)
  end
end

bianqin:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bianqin.name)
  end,
  on_use = function(self, event, target, player, data)
    setBianqinMark(player)
  end,
})

bianqin:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bianqin.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    setBianqinMark(player)
    local mark = player:getTableMark("@[bianqin]")
    local result = room:askToCustomDialog(player, {
      skill_name = bianqin.name,
      component = {
        url = "packages/ol/qml/BianQinBox.qml",
        prop = {
          value = mark,
        }
      },
    })
    if result.action == "draw_card" then
      player:drawCards(2, bianqin.name)
    else
      if result.action == "bianqin_refresh_score" then
        local score, record = "", ""
        for _ = 1, room:random(3, 5) do
          score = score..room:random(1, 7)
          record = record.."1"
        end
        mark[result.row].score, mark[result.row].record = score, record
      elseif result.action == "bianqin_refresh_skill" then
        local general = room:tableRandomPick(room.general_pile)
        local skills = Fk.generals[general]:getSkillNameList()
        local skill = #skills > 0 and room:tableRandomPick(skills) or "biyue"
        mark[result.row].general, mark[result.row].skill = general, skill
      end
      room:setPlayerMark(player, "@[bianqin]", mark)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(bianqin.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers(false)) do
      for _, id in ipairs(p:getCardIds("he")) do
        local n = Fk:getCardById(id).number % 7
        if n == 0 then
          n = 7
        end
        room:setCardMark(Fk:getCardById(id), "@bianqin-turn", n)
      end
    end
  end,
})

bianqin:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(bianqin.name, true) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.to then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers(false)) do
      for _, id in ipairs(p:getCardIds("he")) do
        local n = Fk:getCardById(id).number % 7
        if n == 0 then
          n = 7
        end
        room:setCardMark(Fk:getCardById(id), "@bianqin-turn", n)
      end
    end
  end,
})

bianqin:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@[bianqin]", 0)
end)

return bianqin
