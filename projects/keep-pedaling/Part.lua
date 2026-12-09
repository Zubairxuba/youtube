-- "Keep Pedaling" (15 lines, B3). One set (B3B), all motion and light on the client (B3BM). Plan: PLAN.md.
-- Places are road distances: u along the road, lane x; bike-local +z = forward, +x = left. Sam's u is Uf; every bike keeps its row offset.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local T = require(RS:WaitForChild("Timeline"))
local V3, CF, rad = Vector3.new, CFrame.new, math.rad

local SPEC = {SET_KEEP = {"B3B"}}
if not Run:IsClient() then
	for i = 1, 15 do SPEC[i] = {beats = {}} end
	return SPEC
end

local B = require(RS:WaitForChild("B3BM"))
local P = require(RS:WaitForChild("B3B"))
local function L(n, d) return T.shots[n].start + (d or 0) end -- line start
local function E(id, d) return T.ev[id] + (d or 0) end         -- synced word
local function BT(line, k) -- start of a beat
	for _, b in ipairs(T.beats) do if b.line == line and b.k == k then return b.start end end
	error("no beat " .. line .. "." .. k)
end
local END = T.END + 9
-- a key list from rows; a row marked jump = true cuts (old values are held up to that moment)
local function keys(list) -- (jump rows are not used: two rows at one time are a jump)
	for n = #list, 2, -1 do
		if list[n].jump then list[n].jump = nil; table.insert(list, n, {list[n][1]}) end
	end
	return list
end

---------------------------------------------------------------- Sam's road distance: constant speed inside a shot, jumps at cuts
-- rows {t, u, v}: from t the formation rides at v from u; a row without u carries on from the last one
local function run(rows)
	local out, u, v = {}, nil, 22
	for i, r in ipairs(rows) do
		local nxt = rows[i + 1] and rows[i + 1][1] or END
		if r[2] then u = r[2]; out[#out + 1] = {r[1], u = u} end
		if r[3] then v = r[3] end
		u = u + v * (nxt - r[1])
		out[#out + 1] = {nxt, u = u}
	end
	return out
end
local U = run({
	{0, 28}, {L(2), 40}, {L(3), 40}, {L(4), 60}, {L(5), 40}, {L(6), 40}, {L(7), 40}, {L(8), 40}, {L(9), 40}, {L(10), 40},
	{L(11), 215}, {L(12), 250}, {BT(12, 3), 200}, {L(13), 150}, {L(14), 150}, {L(15), 28},
})

---------------------------------------------------------------- the Mouth
local function chomps(t0, t1, period, lo, hi)
	local rows = {}
	local t = t0
	while t + period < t1 do
		rows[#rows + 1] = {t, shut = hi}
		rows[#rows + 1] = {t + period / 2, shut = lo}
		t += period
	end
	return rows
end
local mouth = {{0, s = 1, shut = 0, lick = 0, gulp = 0, gone = 0, yaw = 0, sway = 0, curl = 0, eat = 0, bulge = 0, flick = 0}}
local function add(rows) for _, r in ipairs(rows) do mouth[#mouth + 1] = r end end
add(chomps(0.3, 3.9, 0.7, 0.05, 0.4))                                       -- eating the road edge
add({{4.1, shut = 0}, {E("dinner1", -0.18), shut = -0.15}, {E("dinner1"), shut = 1}, {E("dinner1", 0.35), shut = 0.2}, {E("dinner1", 0.9), shut = 0.1}})
add({{L(2), sway = 0}, {L(2, 0.5), sway = 16}, {L(3) - 0.2, sway = 16}, {L(3), sway = 3}})  -- blind searching
for _, d in ipairs({0.55, 1.45, 2.4, 3.3}) do add({{L(2, d), shut = -0.2}, {L(2, d + 0.12), shut = 0.9}, {L(2, d + 0.4), shut = 0.05}}) end
add({{E("tail2", -0.5), flick = 0}, {E("tail2"), flick = 1}, {L(3), flick = 0.2}})
add({{E("ding4", -0.1), yaw = 0}, {E("ding4", 0.5), yaw = 12}, {E("snap4", -0.35), shut = -0.3}, {E("snap4"), shut = 1}, {E("snap4", 0.35), shut = 0.2}, {L(5), yaw = 0, shut = 0.05}})
add({{L(6, 0.4), shut = 0.05}, {E("threw6", -0.2), shut = -0.45}, {E("throat6", 0.3), shut = -0.45}, {E("gulp7", -0.25), shut = 0.15}})
add({{E("gulp7", -0.2), gulp = 0}, {E("gulp7"), gulp = 1}, {E("gulp7", 0.35), gulp = 0}})
add({{E("lick7", -0.1), lick = 0}, {E("lick7", 0.3), lick = 1}, {E("lick7", 0.7), lick = 0}})
add({{E("grew7", -0.2), s = 1}, {E("grew7", 0.9), s = 2}})
add({{E("burp8", -0.25), shut = 0.1}, {E("burp8"), shut = -0.55, gulp = 0.6}, {E("burp8", 0.5), shut = -0.1, gulp = 0}, {E("fast8"), shut = 0.1}})
add({{E("open10", -0.2), shut = 0.05}, {E("open10", 0.2), shut = -0.6}, {L(11), shut = -0.15}})
add({{L(11), flick = 0.3}, {BT(12, 3) - 0.1, flick = 0.3}})
add(chomps(BT(12, 3), BT(12, 4), 0.55, 0.05, 0.85))                        -- teeth busy at Dad's and Juno's wheels
add({{BT(12, 4), shut = 0.1}, {E("ring12"), flick = 0.3}, {E("ring12", 0.35), flick = 1}, {BT(13, 1), shut = 0.0}})
add({{E("whip13", -0.25), yaw = 0, curl = 0}, {E("whip13"), yaw = 0}, {E("bit13", -0.1), yaw = 62, curl = 1, shut = -0.4}, {E("bit13"), shut = 1, flick = 0}})
add(chomps(E("bit13"), E("lips14", -0.3), 0.5, 0.35, 1))
add({{E("swallow14", -0.1), bulge = 0.95}, {E("swallow14", 0.7), bulge = 0.25}, {E("swallow14", 0.71), bulge = 0}})
add({{E("swallow14", 0.1), eat = 0}, {E("lips14", -0.3), eat = 1}})
add({{L(14, 2.7), gone = 0}, {E("lips14"), gone = 1}, {L(14, 2.7), s = 2}, {E("lips14"), s = 1.0}})
add({{E("lips14"), shut = -0.3, yaw = 0}, {END, shut = -0.3}})
table.sort(mouth, function(a, b) return a[1] < b[1] end)
-- gap = the Mouth's origin behind Sam's u; x = its sideways shift
local gap = {
	{0, g = -36, x = 0}, {E("dinner1", -0.6), g = -36}, {E("dinner1"), g = -33}, {L(2), g = -36},
	{L(4), g = -34}, {E("snap4", -0.3), g = -12, x = 4}, {E("snap4", 0.5), g = -16}, {L(5), g = -30, x = 0},
	{L(6), g = -26}, {E("grew7"), g = -26}, {E("grew7", 0.9), g = -44}, {E("burp8", 0.7), g = -44}, {L(8, 1.6), g = -30}, {L(9), g = -34},
	{L(10), g = -34}, {L(11), g = -26}, {BT(12, 3), g = -26}, {BT(12, 3), g = -10}, {BT(12, 4), g = -10}, {BT(12, 4), g = -26},
	{L(13), g = -26}, {L(15), g = -26}, {L(15), g = -36, x = 0},
}

---------------------------------------------------------------- riders
local BASE = {mood = "neutral", du = 0, dx = 0, roll = 0, drop = 0, lean = -28, lookY = 0, lookP = 0, twist = 0, armL = "bar", armR = "bar", gone = 0}
local function actor(mood, list)
	local first = {0, mood = mood}
	for k, v in pairs(BASE) do if first[k] == nil then first[k] = v end end
	table.insert(list, 1, first)
	return list
end
local sam = actor("scared", {
	{BT(3, 1), armR = "hush", mood = "neutral"}, {BT(3, 2) - 0.1, armR = "hush"}, {BT(3, 2), armR = "bar", mood = "worried"}, {BT(3, 2) + 0.2, lookY = 35}, {BT(3, 3), lookY = 0},
	{L(4), mood = "scared"}, {L(5), mood = "determined"}, {BT(5, 2) - 0.1, lookY = -40, mood = "suspicious"}, {BT(5, 2) + 0.4, lookY = 40},
	{L(6), mood = "determined", lookY = 0, armL = "box"}, {E("threw6", -0.3), armR = "throwBack"}, {E("threw6"), armR = "throwOut"}, {E("threw6", 0.5), armR = "bar", armL = "bar"},
	{E("gulp7"), mood = "shocked"}, {L(8), mood = "scared", armL = "duck", armR = "duck", lean = -42}, {E("burp8", 0.9), armL = "bar", armR = "bar", lean = -28},
	{L(9), mood = "worried"}, {L(11), mood = "determined"}, {BT(11, 4), lookY = 40}, {BT(11, 4) + 0.6, lookY = -45},
	{L(12) - 0.001, armL = "bar"}, {L(12), dx = 3, armL = "bell"}, {E("snatch12"), armL = "bell"}, {E("snatch12", 0.15), armL = "bellHold", mood = "sly", lookY = 0},
	{BT(12, 2), du = 0}, {BT(12, 3), du = 90}, {BT(12, 3), du = 640, dx = 2.7}, {BT(12, 4), du = 662, mood = "grin", armR = "bellHold"}, {BT(12, 5), armR = "bar", mood = "determined"},
	{L(14), mood = "shocked", armL = "bar"}, {L(15), du = 0, dx = 0, mood = "grin"},
})
local dad = actor("determined", {
	{BT(3, 4), du = 0}, {BT(3, 4), du = 0.5, dx = 13}, {BT(3, 4) + 0.2, armR = "bell"}, {BT(3, 4) + 0.9, armR = "bar"}, {L(4), du = 0.5, dx = 13}, {L(4), du = 0, dx = 0},
	{L(5), mood = "sly", armR = "hush"}, {BT(5, 2), armR = "boxUp", mood = "determined"}, {L(6), armR = "box"}, {E("threw6", -0.1), armR = "throwBack"}, {E("threw6", 0.3), armR = "throwOut"}, {E("threw6", 0.7), armR = "bar"},
	{E("gulp7"), mood = "shocked"}, {L(8), armL = "duck", armR = "duck", lean = -42}, {E("burp8", 0.9), armL = "bar", armR = "bar", lean = -28, mood = "worried"},
	{L(10), du = 0, dx = 0}, {L(10), du = -4, dx = 12.8, mood = "angry", armR = "junoGrip"}, {BT(10, 2), du = 0}, {BT(10, 3), du = 3},
	{L(11), du = 3, armR = "junoGrip"}, {L(11), du = 0, dx = 0, armR = "bar"}, {L(13), mood = "worried"}, {L(15), mood = "grin"},
})
local juno = actor("worried", {
	{BT(3, 3), mood = "determined"}, {BT(3, 4) + 0.5, dx = 0}, {E("ding4", -0.4), armR = "bell"}, {BT(3, 4) + 0.9, dx = -1}, {L(4), dx = -1}, {L(4), dx = 0, mood = "grin"},
	{E("ding4", 0.5), armR = "bar"},
	{L(5), mood = "worried"}, {E("gulp7"), mood = "shocked"}, {L(8), mood = "scared"},
	{L(9), dx = 0}, {L(9), dx = 22.6, du = 0, mood = "scared"}, {E("hit9"), roll = 0, drop = 0}, {E("hit9", 0.9), roll = 12}, {E("slide9", 0.2), roll = 38, dx = 33, du = -22, drop = -4},
	{L(10), roll = 38}, {L(10), roll = 0, dx = 0, du = -4, drop = 0, mood = "scared"}, {BT(10, 2), du = 0}, {BT(10, 3), du = 3},
	{L(11), du = 3}, {L(11), du = 0, mood = "worried"}, {L(12), mood = "shocked"}, {L(15), mood = "grin"},
})
local baker = actor("neutral", {
	{E("stops1", -0.15), du = 0}, {E("stops1"), mood = "scared", du = 0}, {E("dinner1", 0.02), du = -22},
	{E("dinner1", 0.03), gone = 1}, {END, gone = 1},
})
-- every key list must run forward in time
for name, list in pairs({sam = sam, dad = dad, juno = juno, baker = baker, mouth = mouth, gap = gap}) do
	for i = 2, #list do assert(list[i][1] >= list[i - 1][1] - 1e-6, name .. " key " .. i .. " is out of order") end
end

---------------------------------------------------------------- everyone else on the road: arms and lean (near riders only)
local mass = keys({
	{0, armL = "bar", armR = "bar", lean = -28},
	{BT(3, 1), armR = "hush"}, {BT(3, 2) - 0.1, armR = "hush"}, {BT(3, 2), armR = "bar"},
	{E("threw6", -0.3), armR = "throwBack"}, {E("threw6"), armR = "throwOut"}, {E("threw6", 0.5), armR = "bar"},
	{L(8), armL = "duck", armR = "duck", lean = -42}, {E("burp8", 0.9), armL = "bar", armR = "bar", lean = -28},
})

local story = {
	U = U, gap = gap, mouth = mouth, mass = mass,
	spd = {{0, v = 22}, {BT(12, 2), v = 22}, {BT(12, 2) + 0.1, v = 45}, {BT(12, 3), v = 45}, {BT(12, 3) + 0.1, v = 22}},
	actors = {Sam = sam, Dad = dad, Juno = juno, Baker = baker},
	freeze = {Baker = E("stops1")}, holdFrom = {Sam = L(6), Dad = BT(5, 2), Juno = L(6)},
	near = 130, lean = -28, fill = 0.55,
	throwAt = E("threw6", 0.0), throwGap = 0.075, throwFly = 0.55,
	chunksUntil = L(14), edgeAt = E("hit9", 0.2), burpAt = E("burp8"),
	bellSam = E("snatch12", 0.15), rings = {E("ding4"), E("ring12")},
	signFrom = L(3), signBack = L(15, 1.0),
	shakes = {{0, 0.06, 0.6}, {E("dinner1"), 0.5, 0.5}, {E("snap4"), 0.45, 0.4}, {E("gulp7"), 0.3, 0.5}, {E("grew7", 0.9), 0.5, 0.6},
		{E("burp8"), 0.6, 0.6}, {E("fast8"), 0.4, 0.8}, {E("hit9"), 0.3, 0.5}, {E("open10"), 0.5, 0.8}, {E("teeth12"), 0.3, 0.5},
		{E("bit13"), 0.6, 0.6}, {E("lips14"), 0.3, 0.6}},
}
task.spawn(B.start, story)

---------------------------------------------------------------- camera: every key follows the live set
local function bk(n, x, y, z) return function() return B.bike(n) * V3(x, y, z) end end              -- bike-local: +z ahead, +x left
local function mo(x, y, z) return function() return B.mouth() * V3(x, y, z) end end                  -- Mouth-local: +z toward the bikes
local function fm(du, x, y) return function() return P.frame(B.uf() + du, x) * V3(0, y, 0) end end   -- on the road, du from Sam's u
local function wd(x, y, z) return function() return P.at(x, y, z) end end
local function who(n, x, h, z) return function() return B.head(n) + V3(x or 0, h or 0, z or 0) end end
local function tip(x, y, z) return function() return B.tailTip() + V3(x or 0, y or 0, z or 0) end end
local function bell(x, y, z) return function() return B.bell() + V3(x or 0, y or 0, z or 0) end end
-- look at `to`, from `from`, creeping to `k` of the distance by the cut
local function shot(from, to, fov, k, shake)
	k = k or 0.93
	local function look() return to() end
	local function a() return from() + (B.shake or V3()) * (shake or 1) end
	local function z() local l = to(); return l + (from() - l) * k + (B.shake or V3()) * (shake or 1) end
	return {{0, a, look, fov}, {1, z, look, fov}, hold = true}
end
-- in front of a rider's face: `side` degrees round it, `up` studs above; aims `drop` studs below the head
local function front(n, dist, side, up, fov, drop, k)
	local function look() return B.head(n) - V3(0, drop or 0.15, 0) end
	local function from()
		local d = CFrame.Angles(0, rad(side or 0), 0) * B.bike(n).ZVector
		d = V3(d.X, 0, d.Z).Unit
		return B.head(n) + d * dist + V3(0, up or 0, 0)
	end
	return shot(from, look, fov, k, 0.5)
end

local OPENCAM, OPENLOOK = bk("Sam", 0.8, 4.6, 13), bk("Sam", 0, 8.6, -30)
story.warm = function() return OPENCAM(), OPENLOOK(), 56 end
local shots = {
	[1] = {
		shot(OPENCAM, OPENLOOK, 56, 0.93),
		shot(mo(-95, 45, 22), mo(0, 10, 42), 66, 0.94),
		shot(bk("Sam", -2, 10, 9), bk("Sam", 0, 4, 0), 48, 0.93),
		shot(mo(-60, 14, 55), mo(-5, 4, 22), 56, 0.93),
		shot(mo(-90, 16, 80), mo(-6, 10, 10), 54, 0.94),
	},
	[2] = {
		shot(mo(0, 72, 62), mo(0, 46, -16), 56, 0.93),
		shot(mo(-70, 26, 70), mo(0, 22, 0), 60, 0.94),
		shot(mo(-220, 160, 40), mo(20, 0, -90), 70, 0.96),
		shot(tip(-70, 30, 90), tip(0, 0, 0), 55, 0.93),
	},
	[3] = {
		front("Sam", 11.5, -10, 1.0, 44, 0.3, 0.93),
		front("Sam", 12, 20, 0.8, 44, 0.2, 0.93),
		front("Juno", 12, -15, 0.6, 44, 0.2, 0.93),
		shot(bk("Juno", -6.5, 5.5, 9.5), bell(0, 0, 0), 42, 0.93),
	},
	[4] = {
		shot(bk("Juno", -1.5, 5.6, 9), bk("Juno", -0.5, 5, -12), 46, 0.95),
		shot(bk("Juno", 6, 12, 11), bk("Juno", 0, 2.8, -2), 50, 0.93),
		front("Juno", 12, 10, 0.8, 42, 0.2, 0.93),
	},
	[5] = {
		front("Dad", 12, -20, 0.7, 42, 0.2, 0.93),
		shot(bk("Sam", -5, 6.5, 8), fm(0, -2.7, 5.5), 50, 0.93),
	},
	[6] = {
		shot(bk("Sam", -6.5, 6.2, 9), function() return B.hand("Sam", "Right") end, 50, 0.93),
		shot(mo(-60, 60, 75), mo(0, 22, 30), 62, 0.95),
		shot(mo(40, 14, 110), mo(0, 22, 0), 58, 0.93),
	},
	[7] = {
		shot(mo(30, 30, 70), mo(0, 22, 0), 60, 0.93),
		shot(mo(-35, 14, 95), mo(0, 16, 10), 56, 0.93),
		shot(bk("Sam", 3, 6.5, 17), mo(0, 30, -25), 62, 0.94),
	},
	[8] = {
		shot(bk("Sam", 6, 11, 15), bk("Sam", 0, 4, 0), 54, 0.93),
		shot(mo(-230, 150, 20), mo(0, 14, 60), 66, 0.95),
	},
	[9] = {
		shot(bk("Juno", -12, 3.8, -9), bk("Juno", 0, 2.5, -2), 58, 0.93),
		shot(bk("Juno", -6, 10, 8), bk("Juno", 0, 3.4, 0.8), 48, 0.93),
		shot(fm(8, -8, 14), fm(-8, 32, 0), 62, 0.94),
	},
	[10] = {
		shot(bk("Juno", -10, 6, 12), bk("Juno", 0, 3.5, 0.5), 52, 0.93),
		shot(bk("Juno", 0, 11, 10), bk("Juno", 0, 3, 0), 50, 0.93),
		shot(bk("Juno", 3.7, 3.2, 14), bk("Juno", 3.7, 7, -14), 62, 0.94),
	},
	[11] = {
		shot(fm(2, 0, 24), fm(160, 0, 0), 64, 0.95),
		shot(wd(88, 640, -300), wd(88, -50, 0), 62, 0.95),
		shot(tip(110, 50, 110), tip(0, 0, 0), 55, 0.93),
		shot(bk("Sam", -1.5, 8, -9), bk("Sam", 0, 5, 3), 50, 0.93),
	},
	[12] = {
		shot(mo(-90, 20, 80), bell(0, 0, 0), 55, 0.95),
		shot(bk("Sam", -14, 14, -4), bk("Sam", 0, 4, 26), 62, 0.95),
		shot(wd(75, 420, -30), wd(75, 0, 190), 66, 0.96),
		shot(bk("Sam", 3, 6.5, 9), bk("Sam", 0, 5, 0), 50, 0.93),
		shot(tip(-60, 24, 70), tip(0, 0, 0), 52, 0.93),
	},
	[13] = {
		shot(mo(-80, 40, 130), mo(0, 22, 10), 54, 0.93),
		shot(mo(-130, 110, 70), mo(30, 20, -30), 66, 0.95),
		shot(mo(-210, 90, 190), mo(0, 30, 0), 60, 0.94),
	},
	[14] = {
		shot(mo(-190, 80, 150), mo(0, 40, 0), 60, 0.93),
		shot(mo(330, 90, 40), mo(165, 36, -100), 55, 0.94),
		shot(bk("Sam", -14, 8, 20), mo(0, 40, 0), 58, 0.93),
		front("Sam", 12, -20, 0.8, 42, 0.2, 0.93),
		shot(mo(-60, 30, 230), mo(0, 40, 0), 56, 0.93),
	},
	[15] = {
		shot(mo(-26, 30, 60), mo(0, 22, 0), 56, 0.93),
		shot(bk("Sam", 0.5, 6.2, 22), bk("Sam", 0, 4.8, 0), 55, 0.93),
		shot(OPENCAM, OPENLOOK, 58, 0.93),
		shot(mo(-140, 120, 60), fm(60, 0, 0), 66, 0.96),
		shot(bk("Sam", 0, 11, 9), bk("Sam", 0, 9.4, -0.9), 40, 0.93),
	},
}
for i = 1, 15 do
	local want = 0
	for _, b in ipairs(T.beats) do if b.line == i then want += 1 end end
	assert(#shots[i] == want, "line " .. i .. ": " .. #shots[i] .. " shots for " .. want .. " beats")
	SPEC[i] = {beats = shots[i], nowait = true}
end
return SPEC
