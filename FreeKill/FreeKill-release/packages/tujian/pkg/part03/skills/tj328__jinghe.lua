-- General: tj328__nanhualaoxian (南华老仙)  Skill: 经合
-- adapted from jsrg/pkg/beginning/skills/shoushu.lua（太平要术部分）and
-- tenyear/pkg/tenyear_huicui/skills/jinghe.lua（天书技能部分） (FreeKill community package, GPL-3.0)
-- 与官方的差别：每轮开始时发动；选一名角色，你和其各可从整本天书（12个技能，不随机抽4个）里选至多两个，本轮结束失去。

local jinghe = fk.CreateSkill {
  name = "tj328__jinghe",
  tags = { Skill.Compulsory },
}

local BOOK = { "ex__leiji", "yinbingn", "huoqi", "guizhu", "xianshou", "lundao", "guanyue", "yanzhengn",
  "ex__biyue", "ex__tuxi", "ty_ex__mingce", "ty_ex__zhiyan" }

Fk:loadTranslationTable{
  ["tj328__jinghe"] = "经合",
  [":tj328__jinghe"] = "锁定技，每轮开始时，1.若场上没有【太平要术】，你可以将游戏外的【太平要术】置入一名角色的装备区内；当场上的【太平要术】离开装备区时，你令此【太平要术】销毁。2.你选择一名角色，你和其可以从“写满技能的天书”中各获得两个技能，直到本轮结束。",

  ["#tj328__jinghe-spell"] = "经合：你可以将【太平要术】置入一名角色的装备区",
  ["#tj328__jinghe-choose"] = "经合：选择一名角色，你和其可以从“写满技能的天书”中各获得两个技能，直到本轮结束",
  ["#tj328__jinghe-choice"] = "经合：你可以选择至多两个技能获得，直到本轮结束",
}

jinghe:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jinghe.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- 1. 太平要术
    if Fk.all_card_types["js__peace_spell"] then
      local card = room:prepareDeriveCards({ { "js__peace_spell", Card.Heart, 3 } }, "tj328__jinghe_spell")[1]
      local targets = table.filter(room.alive_players, function(p)
        return p:hasEmptyEquipSlot(Card.SubtypeArmor)
      end)
      if room:getCardArea(card) == Card.Void and #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj328__jinghe-spell",
          skill_name = jinghe.name,
          cancelable = true,
        })[1]
        if to then
          room:setCardMark(Fk:getCardById(card), MarkEnum.DestructOutEquip, 1)
          room:moveCardIntoEquip(to, card, jinghe.name, true, player)
        end
      end
    end
    if player.dead then return end
    -- 2. 天书
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj328__jinghe-choose",
      skill_name = jinghe.name,
      cancelable = false,
    })[1]
    if not to then return end
    local who = { player }
    table.insertIfNeed(who, to)
    local mark = room:getBanner("tj328__jinghe_data") or {}
    for _, p in ipairs(who) do
      if not p.dead then
        local choices = table.filter(BOOK, function(s)
          return Fk.skills[s] ~= nil and not p:hasSkill(s, true)
        end)
        if #choices > 0 then
          local chosen = room:askToChoices(p, {
            choices = choices,
            min_num = 0,
            max_num = 2,
            skill_name = jinghe.name,
            prompt = "#tj328__jinghe-choice",
            cancelable = true,
            detailed = true,
          })
          for _, s in ipairs(chosen) do
            room:handleAddLoseSkills(p, s)
            table.insert(mark, { p.id, s })
          end
        end
      end
    end
    room:setBanner("tj328__jinghe_data", mark)
  end,
})

-- 本轮结束时失去（记在房间 banner 上：即使南华老仙中途死亡或失去此技能也照常收回）
jinghe:addEffect(fk.RoundEnd, {
  can_refresh = function(self, event, target, player, data)
    return player.room:getBanner("tj328__jinghe_data") ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = room:getBanner("tj328__jinghe_data")
    room:setBanner("tj328__jinghe_data", nil)
    for _, dat in ipairs(mark) do
      local p = room:getPlayerById(dat[1])
      if p then
        room:handleAddLoseSkills(p, "-" .. dat[2])
      end
    end
  end,
})

-- 太平要术给自己（没防具时）；天书目标选手牌最少的其他友方，没有就自己
jinghe:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):startsWith("#tj328__jinghe-spell") then
      if table.contains(targets, ai.player) then return { ai.player }, 1 end
      for _, p in ipairs(targets) do
        if ai:isFriend(p) then return { p }, 1 end
      end
      return {}, 0
    end
    local best
    for _, p in ipairs(targets) do
      if p ~= ai.player and ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})
-- 天书选技能（南华和被选的友方都会问到）：挑电脑会用、收益稳定的两个
local JINGHE_PREF = { "ex__biyue", "ex__tuxi", "ex__leiji", "ty_ex__zhiyan", "guanyue", "yanzhengn", "lundao",
  "xianshou", "huoqi", "guizhu", "yinbingn", "ty_ex__mingce" }
jinghe:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, ret = ai.data[1], {}
    for _, s in ipairs(JINGHE_PREF) do
      if table.contains(choices, s) and #ret < 2 then table.insert(ret, s) end
    end
    return ret, 1
  end,
})

return jinghe
