-- 连招技的进度提示标记（同十周年连招技：上一张牌满足第一段时，武将牌上亮 "技能名 +第二段" 的 @@ 标记）
--   SGS4V4_TEST_EXTRA=tujian timeout 290 python -u packages/sgs4v4/test/luarun.py packages/tujian/test/test_combo_marks.lua
-- 每个连招技：先用第一段的牌 -> 标记亮(1)；再用一张两段都不满足的牌 -> 标记灭(0)；亮着时失去技能 -> 标记清掉。
local H = dofile "packages/sgs4v4/test/harness.lua"
local check, printf = H.check, H.printf
local U = dofile "packages/tujian/test/helpers.lua"

local room = H.newRoom{ scripted = true, seed = 5 }
local h = U.new(room, H)
local a, b = room.players[1], room.players[2]

--- 印一张指定花色点数的牌交给 p 并使用（装备/【无中生有】/【桃】目标是自己）
local function use(p, name, suit, number, tos)
  local cd = room:printCard(name, suit or Card.Heart, number or 5)
  room:obtainCard(p, cd.id, true, fk.ReasonJustMove)
  if not tos then
    if cd.type == Card.TypeEquip or name == "ex_nihilo" or name == "peach" then tos = { p } else tos = { b } end
  end
  if name == "savage_assault" then tos = room:getOtherPlayers(p, false) end
  room:useCard{ from = p, tos = tos, card = cd }
end

local S, H5 = Card.Spade, Card.Heart
-- { 技能, 标记显示, 第一段, 两段都不满足的牌 }
local cases = {
  { "tj271__baguan",     "霸关 +武器牌",   { "slash", H5, 5 },        { "savage_assault", H5, 5 } },
  { "tj106__qiaojiang",  "巧匠 +非即时牌", { "slash", H5, 5 },        nil }, -- 每张牌都属于某一段，只测亮/失去技能
  { "tj281__xiaoxi",     "骁袭 +伤害牌",   { "eight_diagram", H5, 5 },{ "ex_nihilo", H5, 5 } },
  { "tj286__xiaoben",    "骁贲 +非基本牌", { "slash", H5, 5 },        { "peach", H5, 5 } },
  { "tj278__juchui",     "据陲 +锦囊牌",   { "eight_diagram", H5, 5 },{ "peach", H5, 5 } },
  { "tj184__jinling",    "锦铃 +黑色牌",   { "eight_diagram", H5, 5 },{ "peach", H5, 5 } },
  { "tj296__zhuitao",    "追讨 +伤害牌",   { "ex_nihilo", S, 5 },     { "peach", H5, 5 } },
  { "tj338__porong",     "破戎 +【杀】",   { "duel", H5, 5 },         { "peach", H5, 5 } },
  { "tj104__longwei",    "龙威 +基本牌",   { "peach", H5, 5 },        { "ex_nihilo", H5, 5 } },
  { "tj027__jiangchi",   "将驰 +单目标牌", { "savage_assault", H5, 1 },{ "savage_assault", H5, 5 } },
  { "tj308__jizhan",     "极斩 +黑色牌",   { "eight_diagram", H5, 5 },{ "peach", H5, 5 } },
  { "tj119__manwei",     "蛮威 +武器牌",   { "slash", H5, 5 },        { "peach", H5, 5 } },
}

H.run(room, function()
  for _, p in ipairs(room.players) do
    h.strip(p)
    room:setPlayerProperty(p, "maxHp", 20)
    room:setPlayerProperty(p, "hp", 20)
  end
  for _, cs in ipairs(cases) do
    local skill, label, first, other = cs[1], cs[2], cs[3], cs[4]
    local mark = "@@" .. skill
    h.step(skill, function()
      h.reset()
      check(Fk.skills[skill] ~= nil and Fk.skills[skill]:hasTag(Skill.Combo), "%s is a Combo skill", skill)
      check(Fk:translate(mark) == label, "%s: mark reads \"%s\" (got \"%s\")", skill, label, Fk:translate(mark))
      h.give(a, skill)
      h.inTurn(a, function()
        h.auto(function()
          check(a:getMark(mark) == 0, "%s: mark starts off", skill)
          use(a, first[1], first[2], first[3])
          check(a:getMark(mark) == 1, "%s: first part (%s) lights the mark", skill, first[1])
          if other then
            use(a, other[1], other[2], other[3])
            check(a:getMark(mark) == 0, "%s: an unrelated card (%s) clears the mark", skill, other[1])
            use(a, first[1], first[2], first[3])
            check(a:getMark(mark) == 1, "%s: first part lights it again", skill)
          end
        end, { askToSkillInvoke = function() return false end })
      end)
      h.give(a, "-" .. skill)
      check(a:getMark(mark) == 0, "%s: losing the skill clears the mark", skill)
    end)
    for _, p in ipairs(room.players) do h.strip(p) end
  end

  -- 连招第二段成立时仍能发动（标记不影响原有判定）：据陲 装备+锦囊、蛮威 杀+武器、破戎 伤害牌+杀
  h.step("combo still fires", function()
    h.reset()
    h.give(a, "tj278__juchui")
    local asked = false
    h.inTurn(a, function()
      h.auto(function()
        use(a, "eight_diagram", H5, 5)
        use(a, "dismantlement", H5, 5)
      end, { askToChoosePlayers = function(player, params)
        if params.skill_name == "tj278__juchui" then asked = true return {} end
      end })
    end)
    check(asked, "据陲: equip + trick still asks to use the combo")
    check(a:getMark("@@tj278__juchui") == 0, "据陲: mark off after the trick")
    h.give(a, "-tj278__juchui")

    h.reset()
    h.give(a, "tj338__porong")
    local inv = false
    h.inTurn(a, function()
      h.auto(function()
        use(a, "duel", H5, 5)
        check(a:getMark("@@tj338__porong") == 1, "破戎: lit after a damage card")
        use(a, "slash", H5, 5)
      end, { askToSkillInvoke = function(player, params)
        if params.skill_name == "tj338__porong" then inv = true return false end
      end })
    end)
    check(inv, "破戎: damage card + slash still asks to invoke")
    h.give(a, "-tj338__porong")
  end)
end)

H.close(room)
H.finish("test_combo_marks")
