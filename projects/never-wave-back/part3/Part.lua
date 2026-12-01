-- Part 3 (lines 35-59): the climax walk and the ending. look = "day" (golden for the aftermath and the last breath).
-- Assumptions: ground y ~ GY (K.place raycasts anyway); ~ceil(words/4) beats per line; S.dur is the line length in seconds.
local GY = 1
local NEAR = -52 -- near sidewalk x (Sam's side)

local function P(x, z) return Vector3.new(x, GY, z) end

-- the event's time relative to the line start, or a fallback when the timeline has no such event
local function evT(S, id, fb)
  local ok, t = pcall(S.ev, id)
  if ok and type(t) == "number" then return t end
  return fb
end

local function at(S, t, fn) S.at(t, function() task.spawn(fn) end) end

-- mouth flaps for words w0..w1 (of n) of the line's speech
local function say(K, S, name, w0, w1, n)
  local span = S.say1 - S.say0
  at(S, S.say0 + span * w0 / n, function() K.talk(name, span * (w1 - w0) / n) end)
end
local function sayAll(K, S, name) at(S, S.say0, function() K.talk(name, S.say1 - S.say0) end) end

-- one generation per line: loops and tweens started by an earlier line stop themselves when the next setup runs
local gen = 0
local function begin(K) gen += 1; K.clearFX() end

local function tween(sec, fn)
  local my = gen
  task.spawn(function()
    local t0 = os.clock()
    repeat
      local u = math.min((os.clock() - t0) / sec, 1)
      fn(u)
      task.wait()
    until u >= 1 or gen ~= my
  end)
end

local function loop(fn)
  local my = gen
  task.spawn(function()
    while gen == my do fn(); task.wait() end
  end)
end

local function ground(x, z)
  local rp = RaycastParams.new()
  rp.FilterDescendantsInstances = {workspace.Cast, workspace:FindFirstChild("FX")}
  rp.FilterType = Enum.RaycastFilterType.Exclude
  local hit = workspace:Raycast(Vector3.new(x, 30, z), Vector3.new(0, -60, 0), rp)
  return hit and hit.Position.Y or GY
end

-- ---- the wavers on the far sidewalk (x -88), all facing east ----
local WAVERS = {
  {"Dad", -86, -22}, {"Leo", -88, -10}, {"Kid5", -88, -35}, {"Ava", -88, 0}, {"Kid6", -88, 10},
}
local ALLW = {"Dad", "Leo", "Kid5", "Ava", "Kid6"}

-- place the wavers and keep them waving at `speed` (Dad at dadSpeed); look = a point they stare at (default: straight across)
local function wavers(K, speed, look, dadSpeed)
  for _, w in ipairs(WAVERS) do
    local n = w[1]
    K.place(n, P(w[2], w[3]), look or P(NEAR, w[3]))
    K.face(n, "smile", 0.1)
    if speed > 0 then K.wave(n, n == "Dad" and (dadSpeed or speed) or speed) else K.anim(n, "idle", 0.1) end
  end
end

local function waveAll(K, speed) for _, n in ipairs(ALLW) do K.wave(n, speed) end end

-- ---- June and Sam on the near sidewalk, walking south from z0 to z1 over the whole line (Sam 12 studs behind) ----
local SAMGAP = 12
local function walkers(K, S, z0, z1)
  K.place("June", P(NEAR, z0), P(NEAR, z0 - 10))
  K.place("Sam", P(NEAR, z0 + SAMGAP), P(NEAR, z0 - 10))
  K.face("June", "neutral", 0.1); K.face("Sam", "worried", 0.1)
  local speed = math.max(math.abs(z0 - z1) / math.max(S.dur, 0.5), 0.5)
  for i, n in ipairs({"June", "Sam"}) do
    K.walk(n, P(NEAR, z1 + (i - 1) * SAMGAP), speed)
    local t = K.anim(n, "walk", 0)
    if t then t:AdjustSpeed(math.clamp(speed / 4.5, 0.4, 1.4)) end
  end
end

-- ---- the Tall One: a rigid 10-stud figure, so "bending" is a lean about its feet ----
-- anchor = the person's ground point, away = unit vector from the person to the Tall One's feet, lat = sideways shift.
-- Returns pose(anchor, feetDist, leanDeg), the model height h and a lean-for-head-height helper.
local function tallRig(K, anchor, away, lat)
  local m = K.actor("Tall")
  local perp = Vector3.new(-away.Z, 0, away.X)
  local gy = ground(anchor.X, anchor.Z)
  local base = anchor + away * 6 + perp * lat
  K.place("Tall", base, base - away) -- upright, facing the person
  K.anim("Tall", "idle", 0)
  local head = m:FindFirstChild("Head")
  local h = head and math.max(head.Position.Y - gy, 4) or 9.3
  local rot = m:GetPivot().Rotation
  local relY = m:GetPivot().Position.Y - gy
  m.HumanoidRootPart.Anchored = true -- physics would stand a leaning rig back up
  local function pose(a, dist, deg)
    local feet = Vector3.new(a.X, gy, a.Z) + away * dist + perp * lat
    m:PivotTo(CFrame.new(feet) * CFrame.fromAxisAngle(rot.RightVector, -math.rad(deg)) * rot * CFrame.new(0, relY, 0))
  end
  local function leanFor(headY) return math.deg(math.acos(math.clamp(headY / h, 0.15, 1))) end
  return pose, h, leanFor
end

-- Tall keeps its HEAD 'st.r' studs behind June (north of her) leaning st.deg degrees, following her every frame.
-- (Feet at a fixed distance put a leaning head 3-4 studs IN FRONT of her, between her and the camera.)
local function tallFollow(K, st)
  local june = K.actor("June")
  local r0 = june.HumanoidRootPart.Position
  local pose, h = tallRig(K, Vector3.new(r0.X, GY, r0.Z), Vector3.new(0, 0, 1), 0)
  loop(function()
    local r = june.HumanoidRootPart.Position
    pose(Vector3.new(r.X, GY, r.Z), st.r + h * math.sin(math.rad(st.deg)), st.deg)
  end)
end

-- Tall right behind someone standing at `anchor` facing west (so "behind" = east), head at headY, r studs behind his head, lat sideways
local function tallBehindSam(K, anchor, headY, r, lat)
  local pose, h, leanFor = tallRig(K, anchor, Vector3.new(1, 0, 0), lat)
  local deg = leanFor(headY)
  pose(anchor, r + h * math.sin(math.rad(deg)), deg)
  return pose, h, leanFor
end

local SAMEND = P(NEAR, 8) -- where Sam ends up, alone, in the last lines
local ST = {r = 1, deg = 16} -- Tall lean state shared by lines 40-42 (set in each setup; defaults so a failed setup can't leave nil: Part3:232)

return {
  -- 35: the promise. June faces Sam at the top of the street.
  [35] = {
    look = "day", clock = 13.6,
    setup = function(K, S)
      begin(K); K.only("June", "Sam")
      -- side by side facing the street (camera side), turned a little toward each other;
      -- face to face, each blocked the other's front camera (35.1 was the back of June's head)
      K.place("June", P(NEAR, 30), P(-88, 34.5))
      K.place("Sam", P(NEAR, 33.5), P(-88, 29))
      K.face("June", "neutral", 0.1); K.face("Sam", "worried", 0.1)
      K.anim("June", "idle"); K.anim("Sam", "idle")
    end,
    run = function(K, S)
      -- words: She made me promise to stay back / Twenty steps, she said. / Promise.
      say(K, S, "June", 7, 9, 12)
      say(K, S, "June", 11, 12, 12)
    end,
    beats = {
      {frame = "close", actor = "June", angle = 25},             -- camera on Sam's side
      {frame = "close", actor = "Sam", angle = -25},             -- camera on June's side
      {frame = "close", actor = "June", angle = 8, push = 0.1},  -- "Promise."
    },
  },

  -- 36: twenty steps behind her. Sam full frontal walking; wide of both on the street.
  [36] = {
    look = "day", clock = 13.7,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", table.unpack(ALLW))
      wavers(K, 1.5)
      walkers(K, S, 18, 11)   -- clear of Tree2's low canopy (z 24-57)
    end,
    beats = {
      {frame = "full", actor = "Sam", angle = 15, push = 0.03},
      {frame = "wide", actors = {"Sam", "June"}, side = Vector3.new(-1, 0, 0), push = 0.03},
    },
  },

  -- 37: Dad waving faster than ever.
  [37] = {
    look = "day", clock = 13.8,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", table.unpack(ALLW))
      wavers(K, 1.8, nil, 2.2)
      walkers(K, S, 23, 15)
    end,
    beats = {
      {frame = "medium", actor = "Dad", angle = -25},           -- "at the bus stop"
      {frame = "close", actor = "Dad", angle = 15, push = 0.1}, -- "waving faster than I'd ever seen"
    },
  },

  -- 38: every waver frantic, arms would snap.
  [38] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", table.unpack(ALLW))
      wavers(K, 3)
      walkers(K, S, 15, 6)
    end,
    run = function(K, S)
      at(S, evT(S, "snap", S.dur * 0.7), function() waveAll(K, 3.8) end)
    end,
    beats = {
      -- "every waver on the street": from the north end, down the row (Kid6, Ava, Leo, Dad recede)
      {frame = "wide", actor = "Kid6", angle = -70},
      {frame = "close", actor = "Leo", angle = 15},                -- "Leo too"
      {frame = "close", actor = "Ava", angle = 15, shake = 0.004}, -- "like their arms would snap"
    },
  },

  -- 39: they are looking BEHIND her (the Tall One is not visible yet).
  [39] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", table.unpack(ALLW))
      wavers(K, 3, P(NEAR, 14))
      walkers(K, S, 6, -1)
    end,
    beats = {
      {frame = "medium", actor = "June", angle = 20, push = 0.04}, -- "they weren't looking at June"
      {frame = "close", actor = "Leo", angle = -20},               -- "they were looking behind her"
    },
  },

  -- 40: something tall stands right behind June, bending down, then closer.
  [40] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Tall", table.unpack(ALLW))
      wavers(K, 3, P(NEAR, 0))
      walkers(K, S, -1, -10)
      ST.r, ST.deg = 1, 16
      tallFollow(K, ST)
    end,
    run = function(K, S)
      -- "bending down" (beat 2 at 1.91): the head sinks toward hers
      at(S, 1.8, function()
        local g0 = ST.deg
        tween(0.7, function(u) ST.deg = g0 + (32 - g0) * u end)
      end)
      -- "closer" (beat 3 at 2.63): head right above and behind June's
      at(S, evT(S, "closer", 2.67), function()
        local r0, g0 = ST.r, ST.deg
        tween(1.0, function(u) ST.r = r0 + (0.7 - r0) * u; ST.deg = g0 + (50 - g0) * u end)
      end)
    end,
    beats = {
      -- the reveal from the road side: June walking in profile, the Tall One bent over her ("low" + dist put
      -- the lens under the sidewalk: the white frames of take 2)
      {frame = "full", actors = {"June", "Tall"}, side = Vector3.new(-1, 0, 0), shake = 0.003},
      {frame = "medium", actor = "June", angle = 0, height = -0.8, shake = 0.003},
      {frame = "close", actor = "June", angle = 10, push = 0.12, shake = 0.003},
    },
  },

  -- 41: they are waving her away. Run, run, RUN.
  [41] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Tall", table.unpack(ALLW))
      wavers(K, 3.5, P(NEAR, -6))
      walkers(K, S, -10, -19)
      ST.r, ST.deg = 1, 30
      tallFollow(K, ST)
    end,
    beats = {
      {frame = "close", actor = "Leo", angle = 20, shake = 0.003},
      {frame = "close", actor = "Dad", angle = -20, shake = 0.003},
      {frame = "close", actor = "Kid5", angle = 20, shake = 0.003},
    },
  },

  -- 42: "June, run!"
  [42] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Tall", table.unpack(ALLW))
      wavers(K, 3.5, P(NEAR, -10))
      walkers(K, S, -19, -22)
      K.face("Sam", "scared", 0.1)
      ST.r, ST.deg = 1, 25 -- feet ~5 studs behind June, ~7 ahead of Sam: clear of Sam's camera
      tallFollow(K, ST)
    end,
    run = function(K, S) sayAll(K, S, "Sam") end,
    beats = {
      {frame = "close", actor = "Sam", angle = -30, shake = 0.005}, -- -30: +30 put the lamp post across him,
    },
  },

  -- 43: she smiles and waves back. Tall right behind her (east; she faces her dad, west).
  [43] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Tall", table.unpack(ALLW))
      wavers(K, 3.5, P(NEAR, -10))
      K.place("June", P(NEAR, -22), P(-88, -22))
      K.place("Sam", P(NEAR, -10), P(NEAR, -22))
      K.anim("June", "idle"); K.anim("Sam", "idle")
      K.face("June", "smile", 0.2); K.face("Sam", "scared", 0.1)
      -- head 1 stud behind (east of) June: feet = 1 + h*sin(lean); feet at 1.0 had the head 3.6 studs in front of her
      local pose, h = tallRig(K, P(NEAR, -22), Vector3.new(1, 0, 0), 0)
      pose(P(NEAR, -22), 1.0 + h * math.sin(math.rad(45)), 45)
    end,
    run = function(K, S)
      at(S, evT(S, "waved_back", S.dur * 0.55), function() K.wave("June", 1) end)
    end,
    beats = {
      {frame = "close", actor = "June", angle = 0},               -- "smiled"
      {frame = "medium", actor = "June", angle = 20, push = 0.1}, -- "and waved back": the wave and the Tall One above her
    },
  },

  -- 44: a cloud slid over the sun; Tall touching June's back.
  [44] = {
    look = "day", clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Tall", table.unpack(ALLW))
      wavers(K, 3.5, P(NEAR, -10))
      K.place("June", P(NEAR, -22), P(-88, -22))
      K.place("Sam", P(NEAR, -10), P(NEAR, -22))
      K.anim("Sam", "idle"); K.face("Sam", "scared", 0.1)
      K.wave("June", 1); K.face("June", "smile", 0.1)
      local pose, h = tallRig(K, P(NEAR, -22), Vector3.new(1, 0, 0), 0)
      pose(P(NEAR, -22), 0.8 + h * math.sin(math.rad(50)), 50)
    end,
    run = function(K, S) K.cloud(0.6, 1.6, 0.6) end,
    beats = { -- one beat; "low" + dist 1.6 was blocked by the ground
      {frame = "full", actor = "June", angle = -30, dist = 1.3, height = -0.8, push = 0.08},
    },
  },

  -- 45: June was gone. No `look` here so the cloud started in line 44 keeps running; it clears itself.
  [45] = {
    clock = 13.9,
    setup = function(K, S)
      begin(K); K.only("Sam", table.unpack(ALLW))
      K.offstage("June", "Tall")
      wavers(K, 3.5, P(NEAR, -10))
      K.place("Sam", P(NEAR, -10), P(NEAR, -22))
      K.anim("Sam", "idle"); K.face("Sam", "scared", 0.2)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = 20},
      {frame = "insert", at = Vector3.new(NEAR, 2, -22), from = Vector3.new(-0.35, 0.6, -1), push = 0.04}, -- down the empty sidewalk (from the street side it was all tree trunk),
    },
  },

  -- 46: waving back just means you did not run. The wavers all stop.
  [46] = {
    beat = "twist",   -- the reveal line: camera v2 uses its dutch angle here
    look = "golden", clock = 16.8,
    setup = function(K, S)
      begin(K); K.only("Sam", table.unpack(ALLW))
      wavers(K, 0, P(NEAR, -10))
      K.place("Sam", P(NEAR, -12), P(-70, -12))
      K.anim("Sam", "idle"); K.face("Sam", "sad", 0.4)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = 15, push = 0.12},
      {frame = "wide", actor = "Ava", dist = 1.9},
    },
  },

  -- 47: Pell found me on the curb, held my hand.
  [47] = {
    look = "golden", clock = 16.8,
    setup = function(K, S)
      begin(K); K.only("Sam", "Pell", table.unpack(ALLW))
      wavers(K, 0, P(NEAR, -10))
      K.place("Sam", P(NEAR, -12), P(-70, -12))
      K.place("Pell", P(NEAR, -9.5), P(-70, -9.5))
      K.anim("Sam", "idle"); K.anim("Pell", "idle")
      K.face("Sam", "sad", 0.2); K.face("Pell", "sad", 0.2)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = 20},
      {frame = "close", actor = "Pell", angle = -20},
      {frame = "medium", actors = {"Sam", "Pell"}, side = Vector3.new(-1, 0, 0)},
    },
  },

  -- 48: Pell explains.
  [48] = {
    look = "golden", clock = 16.8,
    setup = function(K, S)
      begin(K); K.only("Sam", "Pell", table.unpack(ALLW))
      wavers(K, 0, P(NEAR, -10))
      K.place("Sam", P(NEAR, -12), P(-70, -12))
      K.place("Pell", P(NEAR, -9.5), P(-70, -9.5))
      K.anim("Sam", "idle"); K.anim("Pell", "idle")
      K.face("Sam", "sad", 0.2); K.face("Pell", "sad", 0.2)
    end,
    run = function(K, S) sayAll(K, S, "Pell") end,
    beats = {
      {frame = "close", actor = "Pell", angle = 20},
      {frame = "close", actor = "Sam", angle = -20},
    },
  },

  -- 49: I kept my promise for twenty steps.
  [49] = {
    look = "golden", clock = 16.8,
    setup = function(K, S)
      begin(K); K.only("Sam")
      K.place("Sam", P(NEAR, -12), P(-70, -12))
      K.anim("Sam", "idle"); K.face("Sam", "cry", 0.4)
    end,
    beats = {
      {frame = "medium", actor = "Sam", angle = 20, push = 0.1},
      {frame = "insert", at = Vector3.new(NEAR, 2, -22), from = Vector3.new(-0.35, 0.6, -1), push = 0.04}, -- down the empty sidewalk (from the street side it was all tree trunk),
    },
  },

  -- 50: the next day, June is a waver beside her dad at the bus stop.
  [50] = {
    look = "day", clock = 14.4,
    setup = function(K, S)
      begin(K); K.only("June", table.unpack(ALLW))
      wavers(K, 2.2)
      K.place("June", P(-86, -24.3), P(NEAR, -25.5))
      K.face("June", "smile", 0.1); K.wave("June", 2)
    end,
    beats = {
      {frame = "wide", actors = {"Dad", "June"}, side = Vector3.new(1, 0, 0), dist = 1.2},
      -- angles point each camera away from the bus-stop sign pole (-85, -27) and from the partner
      {frame = "close", actor = "June", angle = -15},
      {frame = "close", actor = "Dad", angle = 15},
    },
  },

  -- 51: waving faster than anyone.
  [51] = {
    look = "day", clock = 14.4,
    setup = function(K, S)
      begin(K); K.only("June", table.unpack(ALLW))
      wavers(K, 2.6)
      K.place("June", P(-86, -24.3), P(NEAR, -25.5))
      K.face("June", "smile", 0.1); K.wave("June", 3)
    end,
    beats = {
      {frame = "close", actor = "June", angle = -10, push = 0.08}, -- away from the sign pole
    },
  },

  -- 52: looking just over my shoulder (June gazes past the lens; Sam glances back).
  [52] = {
    look = "day", clock = 14.4,
    setup = function(K, S)
      begin(K); K.only("June", "Sam", "Dad")
      K.place("Dad", P(-86, -20.4), P(NEAR, -20.4))   -- June 1.2 further from the bus-stop pole (-85.5, -27); K.face("Dad", "smile", 0.1); K.wave("Dad", 3)
      K.place("June", P(-86, -24.3), P(NEAR, -25.5))
      K.face("June", "smile", 0.1); K.wave("June", 3)
      K.place("Sam", P(NEAR, -8), P(NEAR, 30)) -- facing back up the street
      K.anim("Sam", "idle"); K.face("Sam", "worried", 0.2)
    end,
    beats = {
      {frame = "extreme", actor = "June", angle = -15}, -- she looks past the lens; +20 put the sign pole in the way (52.1)
    },
  },

  -- 53: Mrs. Pell is not at the crossing; the stop sign lies on the ground.
  [53] = {
    look = "day", clock = 15.0,
    setup = function(K, S)
      begin(K); K.only()
      local y = ground(-62, -48) + 0.3
      K.prop("StopSign", CFrame.new(-62, y, -48) * CFrame.Angles(math.rad(90), math.rad(25), 0))
    end,
    beats = {
      -- the empty crossing with the sign lying in it (span 3 on the pole's base showed only stripes);
      -- from the south-east so the lamp post at (-55, -45) is not between
      {frame = "insert", at = Vector3.new(-62, 2, -46), from = Vector3.new(1, 0.6, -0.5), span = 10, push = 0.08},
    },
  },

  -- 54: I walked home alone, hands in my pockets.
  [54] = {
    look = "day", clock = 15.0,
    setup = function(K, S)
      begin(K); K.only("Sam")
      K.place("Sam", P(NEAR, 22), P(NEAR, 8))
      K.face("Sam", "worried", 0.2)
      local speed = 14 / math.max(S.dur, 0.5)
      K.walk("Sam", P(NEAR, 8), speed)
      local t = K.anim("Sam", "walk", 0)
      if t then t:AdjustSpeed(math.clamp(speed / 4.5, 0.4, 1.4)) end
    end,
    beats = {
      {frame = "full", actor = "Sam", angle = 10, push = 0.03},
      {frame = "medium", actor = "Sam", angle = 30, push = 0.03},
    },
  },

  -- 55: Leo waving faster than ever.
  [55] = {
    look = "day", clock = 15.2,
    setup = function(K, S)
      begin(K); K.only("Sam", "Leo")
      K.place("Sam", SAMEND, P(-88, 8)); K.anim("Sam", "idle"); K.face("Sam", "worried", 0.2)
      K.place("Leo", P(-88, 8), SAMEND); K.face("Leo", "smile", 0.1); K.wave("Leo", 3.5)
    end,
    beats = {
      {frame = "close", actor = "Leo", angle = 0, push = 0.1, shake = 0.002},  -- mirrors the hook
      {frame = "medium", actor = "Leo", angle = -15, shake = 0.003},          -- "fast, faster than ever": the arm
    },
  },

  -- 56: Leo looks just over my shoulder; Sam freezes.
  [56] = {
    look = "day", clock = 15.2,
    setup = function(K, S)
      begin(K); K.only("Sam", "Leo")
      K.place("Sam", SAMEND, P(-88, 8)); K.anim("Sam", "idle"); K.face("Sam", "scared", 0.3)
      -- Leo faces Sam (the camera side); the camera's angle makes him look past the lens.
      -- Rotating Leo to look past it put the camera beside/behind him (55.1/56.1 on take 2)
      K.place("Leo", P(-88, 8), SAMEND); K.face("Leo", "smile", 0.1); K.wave("Leo", 3.5)
    end,
    beats = {
      {frame = "close", actor = "Leo", angle = 20, shake = 0.003},
    },
  },

  -- 57: something warm breathed on my neck: the black head just behind Sam's shoulder.
  [57] = {
    look = "golden", clock = 16.9,
    setup = function(K, S)
      begin(K); K.only("Sam", "Tall")
      K.place("Sam", SAMEND, P(-88, 8)); K.anim("Sam", "idle"); K.face("Sam", "scared", 0.2)
      tallBehindSam(K, SAMEND, 4.6, 1.3, 0.85)
    end,
    beats = {
      {frame = "extreme", actor = "Sam", dist = 1.3, push = 0.08},
    },
  },

  -- 58: in June's voice, it whispered: the Tall One leans in while the camera looks up at Sam.
  [58] = {
    look = "golden", clock = 16.9,
    setup = function(K, S)
      begin(K); K.only("Sam", "Tall")
      K.place("Sam", SAMEND, P(-88, 8)); K.anim("Sam", "idle"); K.face("Sam", "scared", 0.2)
      local pose, h, leanFor = tallBehindSam(K, SAMEND, 6.2, 1.2, 0.9)
      tween(math.max(S.dur * 0.8, 0.8), function(u)
        local deg = leanFor(6.2 + (4.7 - 6.2) * u)
        pose(SAMEND, 1.2 + h * math.sin(math.rad(deg)), deg)
      end)
    end,
    beats = {
      {frame = "medium", actor = "Sam", dist = 1.2, height = -0.8, push = 0.1},   -- numeric: "low" + dist went under the ground
      {frame = "close", actor = "Sam", dist = 1.15, angle = 20, height = -1.0},
    },
  },

  -- 59: "Pockets?" about half a second, then a hard cut. Close on Sam with the black head right beside his ear.
  [59] = {
    look = "golden", clock = 16.9,
    setup = function(K, S)
      begin(K); K.only("Sam", "Tall")
      K.place("Sam", SAMEND, P(-88, 8)); K.anim("Sam", "idle"); K.face("Sam", "scared", 0.1)
      tallBehindSam(K, SAMEND, 4.5, 0.9, 1.0)
    end,
    beats = {
      {frame = "extreme", actor = "Sam", dist = 1.15, push = 0.03},
    },
  },
}
