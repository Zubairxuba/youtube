-- Part 3 (lines 38-56): climax + ending. Assumptions: ground y = GY; K.shadow stretch = length in body heights (~4.6 studs);
-- S.ev(id) returns the event's time relative to the line start (number).
local GY = 1
local HEAD = 4.4 -- head height above the feet (studs)

local function P(x, z, y) return Vector3.new(x, y or GY, z) end

local SAM = P(-46, 4)
local MILO = P(-46, 8)
local SAM_LOOK = P(-60, 0) -- Sam faces WSW (toward the lens side) on the lawn

local function at(S, t, fn) S.at(t, function() task.spawn(fn) end) end
local function evAt(S, id, fn) at(S, S.ev(id) or (S.say0 + 0.3), fn) end

-- mouth flaps for words w0..w1 (of n) of the line's speech
local function say(K, S, name, w0, w1, n)
  local span = S.say1 - S.say0
  at(S, S.say0 + span * w0 / n, function() K.talk(name, span * (w1 - w0) / n) end)
end
local function sayAll(K, S, name) at(S, S.say0, function() K.talk(name, S.say1 - S.say0) end) end

local function fxFolder() return workspace:FindFirstChild("FX") or workspace end

-- soft bounce light in front of a STANDING actor's face (Milo's dark skin went black in these night shots); cleared with FX
local function faceLight(K, name)
  local m = K.actor(name)
  local cf = m:GetPivot()
  local head = m:FindFirstChild("Head")
  local p = Instance.new("Part")
  p.Name = "FaceFill"
  p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow = true, false, false, false
  p.Transparency = 1
  p.Size = Vector3.new(0.2, 0.2, 0.2)
  p.Position = (head and head.Position or cf.Position + Vector3.new(0, 1.5, 0)) + cf.LookVector * 2.5 + Vector3.new(0, 0.4, 0)
  local l = Instance.new("PointLight")
  l.Range, l.Brightness, l.Color, l.Shadows = 7, 1.4, Color3.fromRGB(255, 222, 195), false
  l.Parent = p
  p.Parent = fxFolder()
end

-- head tilt (rad, + = look down) through the neck joint's C0 (same scheme as part 1: C0orig attribute); reset to 0 at line end
local function headTilt(K, name, rad)
  pcall(function()
    local n = K.actor(name):FindFirstChild("Neck", true)
    if not (n and n:IsA("Motor6D")) then return end
    local c0 = n:GetAttribute("C0orig")
    if not c0 then c0 = n.C0; n:SetAttribute("C0orig", c0) end
    n.C0 = c0 * CFrame.Angles(-rad, 0, 0)
  end)
end

-- three Flashlight props in Sam's hands, aimed at Milo's feet
local function handPos(i) return SAM + Vector3.new(-0.7, 2.6 + (i == 2 and 0.15 or 0), (i - 2) * 0.45) end
local function holdLights(K)
  for i = 1, 3 do K.prop("Flashlight", CFrame.lookAt(handPos(i), MILO)) end
end
local function beamsOn()
  for i = 1, 3 do
    local p = Instance.new("Part")
    p.Name = "CysBeam"
    p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
    p.Transparency = 1
    p.Size = Vector3.new(0.2, 0.2, 0.2)
    p.CFrame = CFrame.lookAt(handPos(i), MILO)
    local l = Instance.new("SpotLight")
    l.Brightness, l.Range, l.Angle = 4, 18, 40
    l.Color = Color3.fromRGB(255, 240, 205)
    l.Face = Enum.NormalId.Front
    l.Parent = p
    p.Parent = fxFolder()
  end
end

-- Sam's two fake shadows: A along the sun, B 25 degrees toward the north
local SHLEN = 13.5
local function twoShadows(K, opB)
  K.castShadow("Sam", false)
  local d = K.shadowDir()
  d = Vector3.new(d.X, 0, d.Z).Unit
  local dB = CFrame.Angles(0, math.rad(-25), 0):VectorToWorldSpace(d)
  local a = K.shadow("Sam", 0.9)
  a:lie(d, 3)
  local b = K.shadow("Sam", opB)
  b:lie(dB, 3)
  return a, b, dB
end

local cur = {} -- shadow handles shared by setup and run of one line

-- a risen black Milo-shaped figure standing at Sam + off (Milo himself goes offstage)
local function figureBehind(K, sam, off)
  K.place("Sam", sam, sam + Vector3.new(0, 0, -10))
  K.place("Milo", sam + off, sam + off + Vector3.new(0, 0, -10))
  local sh = K.shadow("Milo", 1)
  local toSam = Vector3.new(-off.X, 0, -off.Z)
  if toSam.Magnitude > 0.1 then sh.dir = toSam.Unit end -- the risen figure faces Sam (its head turned to his ear)
  sh:rise(0.01)
  task.wait(0.1)
  K.offstage("Milo")
  return sh
end

local SAM2 = P(-52, -8) -- Sam on the near sidewalk, tonight

return {
  [38] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.castShadow("Sam", true)
      K.place("Sam", SAM, MILO)
      K.place("Milo", P(-56, 8), MILO)
      K.face("Sam", "worried", 0.1); K.face("Milo", "neutral", 0.1)
      K.anim("Sam", "idle"); K.anim("Milo", "walk")
    end,
    run = function(K, S)
      -- K.walk does not block: turn to Sam only after arriving (9.5 studs at 8/s), before beat 2 (rel 1.433)
      K.walk("Milo", P(-46.5, 8), 8)
      at(S, 1.3, function()
        K.place("Milo", P(-46.5, 8), SAM)
        K.anim("Milo", "idle")
        K.face("Milo", "worried", 0.3)
        headTilt(K, "Milo", 0.45) -- "he kept staring at my feet"
        faceLight(K, "Milo")
      end)
      at(S, S.dur - 0.03, function() headTilt(K, "Milo", 0) end)
    end,
    beats = {
      {frame = "medium", actor = "Milo", angle = -12, dist = 1.3, push = 0.05},
      -- 35 deg keeps the camera clear of Sam, who stands 4 studs in front of Milo
      {frame = "close", actor = "Milo", angle = 35, push = 0.08},
    },
  },

  [39] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.castShadow("Sam", true)
      K.place("Sam", SAM, SAM_LOOK)
      K.place("Milo", MILO, SAM)
      K.face("Sam", "neutral", 0.1); K.face("Milo", "worried", 0.1)
      K.anim("Sam", "idle"); K.anim("Milo", "idle")
      holdLights(K)
    end,
    run = function(K, S)
      evAt(S, "click_on", beamsOn)
    end,
    beats = {
      { {0, Vector3.new(-50, GY + 1.5, 9), Vector3.new(-104, 13, -15), 55},
        {1, Vector3.new(-52, GY + 1.5, 8.5), Vector3.new(-104, 13, -15), 52} },
      {frame = "close", actor = "Sam", angle = 25, push = 0.06},
      {frame = "insert", at = handPos(2), from = Vector3.new(-1, 0.15, -0.2), dist = 1.1},
    },
  },

  [40] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.castShadow("Sam", true)
      K.place("Sam", SAM, SAM_LOOK)
      K.place("Milo", MILO, SAM)
      K.face("Sam", "scared", 0.15); K.face("Milo", "worried", 0.1)
      holdLights(K); beamsOn()
      faceLight(K, "Milo")
    end,
    run = function(K, S) end,
    beats = {
      -- high from the side-front: Milo whole, standing in the three beams, the lit ground around his feet empty
      {frame = "insert", at = MILO, from = Vector3.new(-1, 0, -1), dist = 2.4, height = 6, aim = 1.5, fov = 50, push = 0.05},
      {frame = "close", actor = "Sam", angle = 25, push = 0.1},
      {frame = "insert", at = MILO + Vector3.new(0, 0.3, 0), from = Vector3.new(0.3, 0.35, 1), dist = 0.9},
    },
  },

  [41] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.castShadow("Sam", true)
      K.place("Sam", SAM, SAM_LOOK)
      K.place("Milo", MILO, P(-58, 0))
      K.face("Sam", "scared", 0.1); K.face("Milo", "scared", 0.1)
      holdLights(K); beamsOn()
      faceLight(K, "Milo")
    end,
    run = function(K, S)
      local span = S.say1 - S.say0
      say(K, S, "Milo", 0, 3, 9)
      at(S, S.say0 + span * 0.5, function() K.face("Milo", "worried", 0.4) end)
      say(K, S, "Milo", 5, 9, 9)
    end,
    beats = {
      {frame = "close", actor = "Milo", angle = 20, shake = 0.004},
      {frame = "extreme", actor = "Milo", angle = -18, shake = 0.004},
      {frame = "close", actor = "Milo", angle = 12, height = "low", shake = 0.004},
    },
  },

  [42] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.castShadow("Sam", true)
      K.place("Sam", SAM, SAM_LOOK)
      K.place("Milo", MILO, SAM)
      K.face("Sam", "worried", 0.1); K.face("Milo", "worried", 0.1)
      holdLights(K); beamsOn()
    end,
    run = function(K, S)
      at(S, S.say1 - 0.5, function() K.face("Sam", "scared", 0.3) end)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = -8, push = 0.05},
      { {0, Vector3.new(-50.6, GY + 4.4, 2.7), Vector3.new(-46, GY + 4.4, 4), 38},
        {1, Vector3.new(-49.5, GY + 6.0, 3.2), Vector3.new(-46, GY + 0.3, 4), 42} },
    },
  },

  [43] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", SAM, SAM_LOOK)
      K.place("Milo", P(-46, 9), SAM_LOOK)
      K.face("Sam", "scared", 0.1); K.face("Milo", "sad", 0.2)
      K.anim("Sam", "idle"); K.anim("Milo", "idle")
      cur.a, cur.b = twoShadows(K, 0)
    end,
    run = function(K, S)
      evAt(S, "two_shadows", function()
        for i = 1, 10 do cur.b:opacity(0.9 * i / 10); task.wait(0.06) end
      end)
    end,
    beats = {
      -- high, in front of Sam: his scared face at the top, two shadows forking out behind him on the lawn
      -- (the far aerial made it a dark speck)
      {frame = "insert", at = P(-42, 5.5), from = Vector3.new(-1, 0, -0.25), dist = 3, height = 9, fov = 55, push = 0.06},
      {frame = "full", actor = "Sam", height = "high", angle = 25},
    },
  },

  [44] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", SAM, SAM_LOOK)
      K.face("Sam", "scared", 0.1)
      cur.a, cur.b, cur.dB = twoShadows(K, 0.9)
      cur.head = SAM + cur.dB * SHLEN
      K.place("Milo", cur.head, SAM_LOOK)
      K.face("Milo", "sad", 0.3); K.anim("Milo", "idle")
      faceLight(K, "Milo")
    end,
    run = function(K, S)
      say(K, S, "Milo", 0, 6, 13)
      say(K, S, "Milo", 8, 13, 13)
    end,
    beats = {
      -- "I stood on it": high from above Sam, the second shadow running from Sam's feet to Milo's feet, Milo facing us
      {frame = "insert", at = P(-36, 8.7), from = Vector3.new(-1, 0, -0.2), dist = 2.6, height = 7, aim = 1.5, fov = 50, push = 0.05},
      {frame = "close", actor = "Milo", angle = -20, push = 0.08},
    },
  },

  [45] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", SAM, SAM_LOOK)
      K.face("Sam", "scared", 0.1)
      cur.a, cur.b, cur.dB = twoShadows(K, 0.9)
      K.place("Milo", SAM + cur.dB * SHLEN + Vector3.new(-1.4, 0, 1), SAM_LOOK)
      K.face("Milo", "sad", 0.2)
      faceLight(K, "Milo")
    end,
    run = function(K, S) sayAll(K, S, "Milo") end,
    beats = {
      {frame = "close", actor = "Milo", angle = -15},
      {frame = "close", actor = "Milo", angle = 25, height = "low", push = 0.1},
    },
  },

  [46] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", SAM, SAM_LOOK)
      K.face("Sam", "scared", 0.1)
      cur.a, cur.b, cur.dB = twoShadows(K, 0.9)
      K.place("Milo", SAM + cur.dB * SHLEN + Vector3.new(-1.4, 0, 1), SAM_LOOK)
      K.face("Milo", "cry", 0.3)
      faceLight(K, "Milo")
    end,
    run = function(K, S) sayAll(K, S, "Milo") end,
    beats = {
      {frame = "extreme", actor = "Milo", angle = 10},
      {frame = "close", actor = "Milo", angle = -20, height = "low"},
      {frame = "extreme", actor = "Milo", angle = 15, push = 0.12},
    },
  },

  [47] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", SAM, SAM_LOOK)
      K.face("Sam", "scared", 0.1)
      cur.a, cur.b, cur.dB = twoShadows(K, 0.9)
      K.place("Milo", SAM + cur.dB * SHLEN + Vector3.new(-1.4, 0, 1), SAM_LOOK)
      K.face("Milo", "smile", 0.5)
      faceLight(K, "Milo")
    end,
    run = function(K, S) sayAll(K, S, "Milo") end,
    beats = {
      {frame = "close", actor = "Milo", angle = 10},
      {frame = "medium", actor = "Milo", angle = -25, height = "low", push = 0.06},
    },
  },

  [48] = {
    clock = 17.85,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Sam", P(-46, 3), SAM_LOOK)
      K.place("Milo", P(-46, 9.5), P(-46, 3)) -- facing the shadow / Sam, so the hand goes out toward it
      K.face("Sam", "scared", 0.1); K.face("Milo", "smile", 0.3)
      K.anim("Sam", "idle"); K.anim("Milo", "idle")
      faceLight(K, "Milo")
      cur.a, cur.b = twoShadows(K, 0.9)
    end,
    run = function(K, S)
      -- the second shadow slides between them, then stands up when Milo holds out his hand
      at(S, 0.1, function() cur.b:glide(P(-46, 6.3), 0.8) end)
      evAt(S, "hand_out", function()
        K.anim("Milo", "point")
        cur.b:rise(1.2)
      end)
    end,
    beats = {
      -- the pair sit 6.5 studs apart, too wide for a flat 9:16 two-shot: look down their line from the south-west
      -- so Sam (near), the rising shadow (middle) and Milo (far) stack in depth
      { {0, Vector3.new(-52, GY + 6, -4), Vector3.new(-46, GY + 2.5, 6), 50},
        {1, Vector3.new(-51.5, GY + 5.7, -3), Vector3.new(-46, GY + 2.5, 6), 48} },
      -- "like a friend": Milo and the standing black figure, closer
      { {0, Vector3.new(-52, GY + 4.5, 1.5), Vector3.new(-46, GY + 2.8, 7.8), 48},
        {1, Vector3.new(-51.4, GY + 4.4, 2.3), Vector3.new(-46, GY + 2.8, 7.8), 46} },
    },
  },

  [49] = {
    clock = 17.95,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Milo")
      K.place("Milo", P(-66, -58), P(-66, -70))
      K.face("Milo", "smile", 0.2); K.anim("Milo", "walk")
      -- the black figure: Sam's shadow, risen, beside Milo (Sam himself goes offstage)
      K.place("Sam", P(-62.5, -58), P(-62.5, -70))
      cur.b = K.shadow("Sam", 0.95)
      cur.b:rise(0.01)
      task.wait(0.1)
      K.offstage("Sam")
    end,
    run = function(K, S)
      local d, speed = 64, 24 -- studs, studs/s: done before the line ends
      task.spawn(K.walk, "Milo", P(-66, -122), speed)
      task.spawn(function() cur.b:glide(P(-62.5, -122), d / speed) end)
    end,
    beats = {
      {frame = "medium", actor = "Milo", angle = -12, dist = 1.6},
      { {0, Vector3.new(-64.2, GY + 6, -50), Vector3.new(-64.2, GY + 3.5, -112), 50},
        {1, Vector3.new(-64.2, GY + 6, -50), Vector3.new(-64.2, GY + 3.5, -118), 48} },
      { {0, Vector3.new(-65, GY + 8, -72), Vector3.new(-64.2, GY + 3, -125), 45},
        {1, Vector3.new(-65, GY + 9, -72), Vector3.new(-64.2, GY + 3, -125), 43} },
    },
  },

  [50] = {
    clock = 18.05,
    setup = function(K, S)
      K.clearFX(); K.only("Sam"); K.lights(true)
      K.castShadow("Sam", true)
      K.place("Sam", SAM, SAM_LOOK)
      K.face("Sam", "sad", 0.3); K.anim("Sam", "idle")
    end,
    run = function(K, S) end,
    beats = {
      {frame = "medium", actor = "Sam", angle = 20},
      {frame = "close", actor = "Sam", angle = -15, push = 0.08},
      { {0, SAM + Vector3.new(-4.8, 4.4, -1.3), SAM + Vector3.new(0, 3.2, 0), 50},
        {1, SAM + Vector3.new(-32.6, 14, -8.9), SAM + Vector3.new(0, 3.2, 0), 58} },
    },
  },

  [51] = {
    clock = 16.8,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam")
      K.towerNames({"A. REED"})
      K.castShadow("Sam", true)
      K.place("Sam", P(-58, 8), P(-165, 15))
      K.face("Sam", "sad", 0.3); K.anim("Sam", "idle")
    end,
    run = function(K, S)
      -- the new name appears as beat 3 ("number 33", rel 2.363) starts: num33 (rel 3.32) fell after that beat's frame
      at(S, 2.37, function() K.towerNames({"A. REED", "M. CRUZ"}) end)
    end,
    beats = {
      -- the names panel, camera a little above it so the low sun stays out of frame (the wide was a white sky)
      {frame = "insert", at = Vector3.new(-165, 91, 15), from = Vector3.new(1, 0, 0.1), dist = 9, height = 4, push = 0.06},
      {frame = "insert", at = Vector3.new(-165, 90, 13.5), from = Vector3.new(1, 0, -0.1), dist = 5.5, height = 2.5},
      -- lower-right of the panel, where the red names are appended (A. REED measured at ~y 87.8, z 12.2 -> 10 on take 1)
      {frame = "insert", at = Vector3.new(-165, 88, 10.5), from = Vector3.new(1, 0, 0), dist = 4.5, push = 0.1},
      {frame = "close", actor = "Sam", height = "low", angle = 15},
      {frame = "medium", actor = "Sam", height = "low", angle = -20, push = 0.06},
    },
  },

  [52] = {
    clock = 17.0,
    setup = function(K, S)
      K.clearFX(); K.lights(false); K.only("Sam", "Hale")
      K.towerNames({"A. REED", "M. CRUZ"})
      K.castShadow("Sam", true)
      K.prop("Chair", CFrame.lookAt(P(-100, -7), P(-90, -7)))
      K.place("Hale", P(-97, -13), P(-80, -13))
      K.place("Sam", P(-97, -17), P(-80, -17))
      K.face("Hale", "neutral", 0.2); K.face("Sam", "sad", 0.2)
      K.anim("Hale", "point"); K.anim("Sam", "idle")
      cur.fl = K.prop("Flashlight", CFrame.lookAt(P(-96.4, -14.6, GY + 2.8), P(-96.4, -17, GY + 2.2)))
    end,
    run = function(K, S)
      say(K, S, "Hale", 6, 8, 14)
      say(K, S, "Hale", 10, 14, 14)
      evAt(S, "keep", function()
        local p = cur.fl
        if p then
          local cf = CFrame.lookAt(P(-96.3, -16.4, GY + 2.5), P(-90, -16.4, GY + 2.5))
          if p:IsA("Model") then p:PivotTo(cf) else p.CFrame = cf end
        end
        K.anim("Hale", "idle")
      end)
    end,
    beats = {
      {frame = "medium", actor = "Hale", angle = 20},
      -- "keep it": both of them with the flashlight between them (the insert aimed where the light WAS, into Sam's sleeve)
      {frame = "medium", actors = {"Hale", "Sam"}, side = Vector3.new(1, 0, 0), push = 0.05},
      {frame = "close", actor = "Hale", angle = -15, push = 0.08},
      {frame = "close", actor = "Sam", angle = -25},
    },
  },

  [53] = {
    clock = 17.75,
    setup = function(K, S)
      K.clearFX(); K.lights(false)
      K.only("Sam", "Okafor", "Hale", "Kid1", "Kid2", "Kid3", "Kid4", "Kid5", "Kid6")
      K.castShadow("Sam", true)
      -- one tight crowd in the middle of the road (10 studs wide, 3 rows), Sam front-centre, all facing south (the lens)
      -- (spread over both sidewalks they were specks in an empty-looking street)
      local spots = {
        Sam = P(-70, -8), Kid1 = P(-67, -7), Kid3 = P(-73, -7),
        Okafor = P(-65, -3), Kid2 = P(-68.5, -2.5), Kid4 = P(-71.5, -2.5), Hale = P(-75, -3),
        Kid5 = P(-67, 2.5), Kid6 = P(-73, 2.5),
      }
      S.crowd = {}
      for name, p in pairs(spots) do
        K.place(name, p, p + Vector3.new(0, 0, -6))
        K.face(name, "worried", 0.2); K.anim(name, "idle")
        headTilt(K, name, 0.5) -- looking down at their shadows
        table.insert(S.crowd, name)
      end
    end,
    run = function(K, S)
      at(S, S.dur - 0.03, function() for _, n in ipairs(S.crowd) do headTilt(K, n, 0) end end)
    end,
    beats = {
      -- wide, high, frontal: the whole crowd heads-down, the street and houses behind them
      { {0, Vector3.new(-70, GY + 11, -25), Vector3.new(-70, GY + 2, -3), 50},
        {1, Vector3.new(-70, GY + 10, -22), Vector3.new(-70, GY + 2, -3), 48} },
      {frame = "medium", actor = "Sam", height = "high", angle = 20, dist = 1.3},
    },
  },

  [54] = {
    clock = 18.05,
    setup = function(K, S)
      K.clearFX(); K.only("Sam", "Milo"); K.lights(true)
      K.castShadow("Sam", true)
      cur.fig = figureBehind(K, SAM2, Vector3.new(0.35, 0, 1.9))
      K.face("Sam", "scared", 0.2); K.anim("Sam", "idle")
    end,
    run = function(K, S) end,
    beats = {
      -- head + orange beanie (the extreme with aim 1.2 was just a mouth)
      {frame = "close", actor = "Sam", aim = 1.9, angle = 12, push = 0.08},
      -- "gently": wider, the black figure standing right behind him
      {frame = "medium", actor = "Sam", angle = -25, push = 0.06},
    },
  },

  [55] = {
    clock = 18.05,
    setup = function(K, S)
      K.clearFX(); K.only("Sam", "Milo"); K.lights(true)
      K.castShadow("Sam", true)
      cur.fig = figureBehind(K, SAM2, Vector3.new(1.1, 0, 1.6))
      K.face("Sam", "scared", 0.1); K.anim("Sam", "idle")
    end,
    run = function(K, S) end,
    beats = {
      {frame = "close", actor = "Sam", angle = 15, dist = 1.25, push = 0.06},
      {frame = "medium", actor = "Sam", angle = -30, push = 0.05},
    },
  },

  [56] = {
    clock = 18.05,
    setup = function(K, S)
      K.clearFX(); K.only("Sam", "Milo"); K.lights(true)
      K.castShadow("Sam", true)
      -- the figure at Sam's left shoulder (-X), just behind him: its head right by his ear
      cur.fig = figureBehind(K, SAM2, Vector3.new(-1.4, 0, 1.0))
      K.face("Sam", "scared", 0.1); K.anim("Sam", "idle")
    end,
    run = function(K, S) end,
    beats = {
      -- both heads side by side: camera in front-left of Sam (dir (-0.8, 0, -0.6)), 6.5 studs back so two heads fit 9:16,
      -- aimed between his face and the figure's head (the old insert sat inside the black figure)
      { {0, {actor = "Sam", off = Vector3.new(-5.9, 1.7, -3.4)}, {actor = "Sam", off = Vector3.new(-0.7, 1.3, 0.5)}, 50},
        {1, {actor = "Sam", off = Vector3.new(-5.34, 1.65, -2.98)}, {actor = "Sam", off = Vector3.new(-0.7, 1.3, 0.5)}, 48} },
    },
  },
}
