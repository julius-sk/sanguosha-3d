
local huaidi = fk.CreateSkill {
  name = "huaidi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["huaidi"] = "怀笛",
  [":huaidi"] = "锁定技，你的回合内“笳音”牌进入弃牌堆后，点亮三张乐谱中各一个对应音符，若三张乐谱音符均被点亮，你回复1点体力。"..
  "一张乐谱全部点亮后，你获得对应技能并刷新乐谱。",

  ["$huaidi1"] = "咦？这是谁家玉笛？",
  ["$huaidi2"] = "我的谱面，完成啦！",
}

huaidi:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(huaidi.name) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:getMark("@bianqin-turn") ~= 0 then
              for _, v in ipairs(player:getTableMark("@[bianqin]")) do
                for i = 1, #v.score do
                  if v.score:sub(i, i) == tostring(info.beforeCard:getMark("@bianqin-turn")) and v.record:sub(i, i) ~= "0" then
                    return true
                  end
                end
              end
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local indexes = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.beforeCard:getMark("@bianqin-turn") ~= 0 then
            local mark = player:getTableMark("@[bianqin]")
            for k, v in ipairs(mark) do
              for i = 1, #v.score do
                if v.score:sub(i, i) == tostring(info.beforeCard:getMark("@bianqin-turn")) and v.record:sub(i, i) ~= "0" then
                  table.insertIfNeed(indexes, k)
                  mark[k].record = v.record:sub(1, i - 1) .. "0" .. v.record:sub(i + 1)
                  room:setPlayerMark(player, "@[bianqin]", mark)
                  break
                end
              end
            end
          end
        end
      end
    end
    local skills = {}
    for _, index in ipairs(indexes) do
      local mark = player:getTableMark("@[bianqin]")
      for i = 1, #mark[index].record do
        if mark[index].record:sub(i, i) ~= "0" then
          goto continue
        end
      end
      table.insert(skills, mark[index].skill)
      local general = room:tableRandomPick(room.general_pile)
      mark[index].general = general
      local skill_names = Fk.generals[general]:getSkillNameList()
      local skill = #skill_names > 0 and room:tableRandomPick(skill_names) or "biyue"
      mark[index].skill = skill
      local score, record = "", ""
      for _ = 1, room:random(3, 5) do
        score = score..room:random(1, 7)
        record = record.."1"
      end
      mark[index].score, mark[index].record = score, record
      room:setPlayerMark(player, "@[bianqin]", mark)
      ::continue::
    end
    if #skills > 0 then
      room:handleAddLoseSkills(player, skills)
    end
    if #indexes == #player:getTableMark("@[bianqin]") then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = huaidi.name,
      }
      if player.dead then return end
    end
  end,
})

return huaidi
