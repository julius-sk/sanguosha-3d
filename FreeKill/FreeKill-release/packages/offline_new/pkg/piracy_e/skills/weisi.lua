
local weisi = fk.CreateSkill {
  name = "ofl__weisi",
  tags = { Skill.Quest },
  related_skills = { "ofl__zhaoxiong" },
}

Fk:loadTranslationTable{
  ["ofl__weisi"] = "威肆",
  [":ofl__weisi"] = "使命技，每轮开始时或你获得其他角色牌时，随机将一张<a href='ofl__weisi_jiuci'>“九锡”牌</a>置于武将牌上，拥有对应效果。<br>"..
  "⬤　成功：你获得全部“九锡”牌后，获得〖昭凶〗。<br>"..
  "⬤　失败：你进入濒死状态时，将体力回复至1点，获得其余“九锡”牌。",

  ["ofl__weisi_jiuci"] = "车马：其他角色计算与你的距离+1，你计算与其他角色的距离-1。<br>"..
  "纳陛：每轮限一次，一号位回合结束后，你获得一个额外的回合。<br>"..
  "秬鬯：当你的判定牌生效前，你可以打出一张牌代替之。<br>"..
  "弓矢：你的攻击范围+X（X为你获得的“九锡”牌数）。<br>"..
  "斧钺：你造成的伤害值+X（X为你获得的“九锡”牌数）。<br>"..
  "衣服：当你成为【杀】的目标时，你可以进行判定，若判定结果与此【杀】花色一致，则此【杀】无效。<br>"..
  "虎贲：出牌阶段限一次，你可以将一张牌当【杀】使用或打出，若造成伤害，此【杀】不计次数。<br>"..
  "乐县：当一张多目标牌生效前，你可以令此牌对其中任意名角色无效。<br>"..
  "朱户：摸牌阶段，你将手牌数摸至场上最多。",

  ["@[ofl__weisi]"] = "九锡",

  ["$ofl__weisi1"] = "城破之日，定诛此逆贼三族！",
  ["$ofl__weisi2"] = "平叛淮南，吾司马氏当再立不世之功！",
  ["$ofl__weisi3"] = "众将平乱所获，皆为陛下所赐！",
}

local jiuci = {
  "ofl__weisi_chema&",
  "ofl__weisi_nabi&",
  "ofl__weisi_jvchang&",
  "ofl__weisi_gongshi&",
  "ofl__weisi_fuyue&",
  "ofl__weisi_yifu&",
  "ofl__weisi_huben&",
  "ofl__weisi_lexuan&",
  "ofl__weisi_zhuhu&",
}

local spec = {
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skills = table.filter(jiuci, function (s)
      return not table.contains(player:getTableMark("@[ofl__weisi]"), s)
    end)
    local s = room:tableRandomPick(skills)
    room:addSkill(s)
    room:addTableMark(player, "@[ofl__weisi]", s)
    if s == "ofl__weisi_huben&" then
      room:handleAddLoseSkills(player, s)
    end
    if #player:getTableMark("@[ofl__weisi]") == 9 then
      room:updateQuestSkillState(player, weisi.name, false)
      room:invalidateSkill(player, weisi.name)
      room:handleAddLoseSkills(player, "ofl__zhaoxiong")
    end
  end,
}

weisi:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weisi.name) and not player:getQuestSkillState(weisi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

weisi:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(weisi.name) and not player:getQuestSkillState(weisi.name) then
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.to == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

weisi:addEffect(fk.EnterDying, {
  anim_type = "negative",
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:updateQuestSkillState(player, weisi.name, true)
    room:invalidateSkill(player, weisi.name)
    if player.hp < 1 then
      room:recover {
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = weisi.name,
      }
      if player.dead then return end
    end
    for _, s in ipairs(jiuci) do
      room:addSkill(s)
    end
    room:setPlayerMark(player, "@[ofl__weisi]", jiuci)
    room:handleAddLoseSkills(player, "ofl__weisi_huben&")
  end,
})

Fk:addQmlMark({
  name = weisi.name,
  how_to_show = function(name, value, player)
    if type(value) == "table" then
      return tostring(#value)
    end
    return " "
  end,
  qml = function(name, value, p)
    return {
      url = "packages/utility/qml/DetailBox.qml",
      prop = {
        value = value,
      },
    }
  end,
})

return weisi
