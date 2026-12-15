-- General: 界袁绍 (tj274__jieyuanshao) / Skill: 名门
-- 原创实现。判断：
--   * 「每名群势力角色」按字面包括你自己（你自己展示的牌获得后不变，但也能拿技能）；展示的牌可以是手牌或装备区的牌；
--   * 技能池按网站界袁绍卡片列出的衍生技能，文字与以下官方版本一致，直接用官方实现：
--     伤害牌：双雄 m_ex__shuangxiong、伏骑 ty__fuji、袭阵 xizhen、战意 ty__zhanyi；
--     非伤害牌：成略 chenglue、急攻 ty_ex__jigong、渐营 jianying、锋略 ty__fenglue、死谏 m_shi__sijian、备战 beizhan；
--     牌面正文的「强攻」是衍生列表里「急攻」的错字；
--   * 已拥有的技能不会再给；获得的技能在其回合结束时失去。
local mingmen = fk.CreateSkill {
  name = "tj274__mingmen",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj274__mingmen"] = "名门",
  [":tj274__mingmen"] = "主公技，每名群势力角色的回合开始时，其可展示一张牌并令你获得之，然后你可以令其根据此牌的种类随机从下面获得一个技能直至其回合结束： 1.伤害牌 “双雄”“伏骑”“袭阵”“战意”; 2.非伤害牌 “成略” “强攻”“渐营”“锋略”“死谏”“备战”。",

  ["#tj274__mingmen-show"] = "名门：你可以展示一张牌并令 %src 获得之（然后其可以令你随机获得一个技能直到回合结束）",
  ["#tj274__mingmen-skill"] = "名门：是否令 %dest 随机获得一个技能直到其回合结束？",
}

local DAMAGE = { { "m_ex__shuangxiong" }, { "ty__fuji" }, { "xizhen" }, { "ty__zhanyi" } }
local OTHER = { { "chenglue" }, { "ty_ex__jigong" }, { "jianying" }, { "ty__fenglue" }, { "m_shi__sijian" }, { "beizhan" } }

local function pool(list, to)
  local ret = {}
  for _, alts in ipairs(list) do
    local name = table.find(alts, function(n) return Fk.skills[n] ~= nil end)
    if name and not to:hasSkill(name, true) then table.insert(ret, name) end
  end
  return ret
end

mingmen:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingmen.name) and target.kingdom == "qun" and
      not target.dead and not target:isNude()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = mingmen.name,
      prompt = "#tj274__mingmen-show:" .. player.id,
      cancelable = true,
    })
    if #ids == 0 then return end
    local card = Fk:getCardById(ids[1])
    target:showCards(ids)
    if player.dead then return end
    room:obtainCard(player, ids, true, fk.ReasonGive, target, mingmen.name)
    if player.dead or target.dead then return end
    local list = pool(card.is_damage_card and DAMAGE or OTHER, target)
    if #list == 0 then return end
    if not room:askToSkillInvoke(player, { skill_name = mingmen.name, prompt = "#tj274__mingmen-skill::" .. target.id }) then
      return
    end
    local name = table.random(list)
    room:handleAddLoseSkills(target, name)
    room:addTableMark(target, "tj274__mingmen_skills", name)
  end,
})

mingmen:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj274__mingmen_skills") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local names = player:getTableMark("tj274__mingmen_skills")
    player.room:setPlayerMark(player, "tj274__mingmen_skills", 0)
    player.room:handleAddLoseSkills(player, table.map(names, function(n) return "-" .. n end))
  end,
})

-- AI：群势力角色只在拥有名门的角色是队友时才交牌（交最不值钱的手牌，自己就是主公时随便给一张）；
-- 主公只给队友技能。
mingmen:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local lord = table.find(ai.room.alive_players, function(p) return p:hasSkill(mingmen.name) end)
    if not lord or not ai:isFriend(lord) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(ai.player:getCardIds("h"), id) and Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

mingmen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local id = tonumber(prompt:split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isFriend(to)
  end,
})

return mingmen
