
local tianqiz = fk.CreateSkill {
  name = "ol__tianqiz",
  related_skills = { "zhenhuan" },
}

Fk:loadTranslationTable{
  ["ol__tianqiz"] = "天启",
  [":ol__tianqiz"] = "出牌阶段，你可以重铸一张能造成属性伤害的牌，并获得<a href='ol__tianqiz_skills'>对应技能</a>。"..
  "若你因此技能全场最多，你<a href='#RuMoDesc'><font color='red'>入魔</font></a>，获得〖震寰〗。",

  ["ol__tianqiz_skills"] = "火【杀】-<a href=':ol_ex__lihuo'>疠火</a><br>"..
  "雷【杀】-<a href=':zuolian'>佐练</a><br>"..
  "冰【杀】-<a href=':qingleng'>清冷</a><br>"..
  "【闪电】-<a href=':ol_ex__leiji'>雷击</a><br>"..
  "【火攻】-<a href=':ol_ex__huoji'>火计</a>",

  ["#ol__tianqiz"] = "天启：你可以重铸一张能造成属性伤害的牌",

  ["$ol__tianqiz1"] = "众怒成雷，必荡四海之不平。",
  ["$ol__tianqiz2"] = "教化方兴，即燃九州之星火。",
}

tianqiz:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ol__tianqiz",
  card_num = 1,
  target_num = 0,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).damage_type and
      Fk:getCardById(to_select).damage_type ~= fk.NormalDamage
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local name = Fk:getCardById(effect.cards[1]).name
    room:recastCard(effect.cards, player, tianqiz.name)
    if player.dead then return end
    local skill
    if name == "fire__slash" then
      skill = "ol_ex__lihuo"
    elseif name == "thunder__slash" then
      skill = "zuolian"
    elseif name == "ice__slash" then
      skill = "qingleng"
    elseif name == "lightning" then
      skill = "ol_ex__leiji"
    elseif name == "fire_attack" then
      skill = "ol_ex__huoji"
    end
    if skill and not player:hasSkill(skill, true) then
      room:handleAddLoseSkills(player, skill)
      if player.dead then return end
      if not player:hasSkill("#rumo", true) and
        table.every(room:getAlivePlayers(false), function (p)
          return #player:getSkillNameList() >= #p:getSkillNameList()
        end) then
        room:notifySkillInvoked(player, tianqiz.name, "big")
        room:handleAddLoseSkills(player, "#rumo", nil, false, true)
        room:handleAddLoseSkills(player, "zhenhuan")
      end
    end
  end,
})

return tianqiz
