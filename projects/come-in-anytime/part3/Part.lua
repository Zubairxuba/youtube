-- Part 3 (lines 34-50): the kitchen reveal, the open door, Juno gone, the morning, the epilogue.
-- 34-37 night (kitchen), 38-45 dusk (42 on Sam's real porch), 46 morning (park), 47-50 sunset (porch, bells, yellow house).
-- Kitchen coords (set at 160,-300): floor y 0.7; Sam by the door (150.5,-300.5) facing +X; Juno on ChairE (165.6,2.7,-300) facing -X.
-- Dutch tilts used here (max 3 in the whole video, this part owns them): 36.1, 37.4 (two).
local V = Vector3.new
local GY = 0.5

-- original poses captured at load, so every line can restore them
local DOOR0, BIKE0
pcall(function() DOOR0 = workspace.Set.Kitchen.FrontDoor.CFrame end)
pcall(function() BIKE0 = workspace.Set.Bike:GetPivot() end)
BIKE0 = BIKE0 or CFrame.new(-38, 2.48, -95)
local HINGE = CFrame.new(148.1, 0, -302)   -- the door's hinge edge (door spans z -302..-298, hangs on the west wall)

local function evT(S, id, fb)
  local ok, t = pcall(S.ev, id)
  if ok and type(t) == "number" then return t end
  return fb
end
local function at(S, t, fn) S.at(t, function() task.spawn(fn) end) end
local function talk(K, S, name, t, dur) at(S, t, function() K.talk(name, dur) end) end

-- kitchen front door: deg 0 = closed, 80 = open INTO the room (positive yaw about the hinge swings the leaf toward +X)
local function door(deg)
  pcall(function()
    local d = workspace.Set.Kitchen.FrontDoor
    DOOR0 = DOOR0 or d.CFrame
    d.CFrame = HINGE * CFrame.Angles(0, math.rad(deg), 0) * HINGE:Inverse() * DOOR0
  end)
end
local function swingDoor(deg, dur)
  local t0 = os.clock()
  while true do
    local a = math.min((os.clock() - t0) / dur, 1)
    door(deg * (a * a * (3 - 2 * a)))
    if a >= 1 then break end
    task.wait()
  end
end

local NAVY = Color3.fromRGB(25, 35, 80)
local function window(col)
  pcall(function() workspace.Set.Kitchen.WindowPane.Color = col end)
end

-- every line stages itself: no FX, bike home, door shut (unless doorDeg), window dark
local function begin(K, doorDeg)
  K.clearFX()
  pcall(function() workspace.Set.Bike:PivotTo(BIKE0) end)
  door(doorDeg or 0)
  window(NAVY)
  K.lights(true)
end

local function beginK(K, d) begin(K, d); K.interior() end   -- kitchen lines: indoor light

-- actor in place with a face (y is raycast by K.place)
local function put(K, name, x, y, z, lx, lz, face)
  K.place(name, V(x, y, z), V(lx, y, lz))
  K.anim(name, "idle")
  K.face(name, face, 0.1)
end

local function samDoor(K, face)       -- lines 34-40: Sam by the locked door, facing the room
  put(K, "Sam", 150.5, 0.7, -300.5, 160, -300.5, face)
end
local function samOpen(K, face)       -- lines 41-45: Sam a step north of the door's swing (the leaf sweeps a 4-stud arc from the hinge)
  put(K, "Sam", 151.5, 0.7, -296, 160, -300, face)
end
local function juno(K, face, hold)    -- Juno on ChairE, facing the door
  K.sit("Juno", V(165.6, 2.7, -300), V(150, 2.7, -300))
  K.face("Juno", face, 0.1)
  if hold then K.hold("Juno", hold) end
end

-- the bitten apple on the kitchen floor beside ChairE (bite toward the camera side: north/east/above)
local APPLE_FLOOR = V(164.7, 1.05, -301.8)
local function floorApple(K)
  K.prop("AppleBitten", CFrame.lookAt(APPLE_FLOOR, APPLE_FLOOR + V(0.5, 0.9, -1)))
end

-- Sam's porch (real house, east side of Birch Street): he faces SamBell (-29.8, 7.4, 5.6)
local PORCH = V(-37.0, 0.5, 13.6)
local function samPorch(K, face)
  K.place("Sam", PORCH, V(-40.4, 0.5, 11.4))
  K.anim("Sam", "idle")
  K.face("Sam", face, 0.1)
end

return {
  -- 34: Then it stopped. And behind me, in the kitchen, someone bit into an apple.  (night; the BITE at ev "bite")
  [34] = {
    look = "night", beat = "scare",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "scared")
      juno(K, "stare", "Apple")        -- whole apple until the bite
    end,
    run = function(K, S)
      at(S, evT(S, "bite", 3.033), function()
        K.drop("Juno"); K.hold("Juno", "AppleBitten")
      end)
    end,
    beats = {
      {frame = "medium", actor = "Sam", angle = "eye_level", move = "hold"},   -- the silence
      {frame = "close", actor = "Sam", angle = "high", move = "push_in"},     -- "behind me in the kitchen"
      {frame = "close", actor = "Juno", angle = "low"},                       -- CUT to Juno at the table; the bite lands (hold, then snap)
    },
  },

  -- 35: Juno was sitting at our table. The door was still locked.
  [35] = {
    look = "night", beat = "twist",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "scared")
      juno(K, "stare", "AppleBitten")
    end,
    beats = {
      {frame = "full", actor = "Juno", angle = "eye_level"},                                                  -- she sits at the table
      {frame = "insert", at = {actor = "Sam", off = V(-1.9, 1.6, 2.9)}, from = V(1, 0.1, 0), span = 1.6, move = "push_in"},   -- the deadbolt, still locked (boom at ev "locked")
    },
  },

  -- 36: "You didn't answer," she said, in my mom's voice. "You didn't have to. You said anytime."
  [36] = {
    look = "night", beat = "twist",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "scared")
      juno(K, "stare", "AppleBitten")
    end,
    run = function(K, S)
      talk(K, S, "Juno", 0.12, 0.75)   -- "You didn't answer,"
      talk(K, S, "Juno", 2.0, 1.95)    -- "You didn't have to. You said anytime."
    end,
    beats = {
      {frame = "close", actor = "Juno", angle = "dutch"},                      -- twist #1 (dutch)
      {frame = "close", actor = "Sam", angle = "high"},                        -- "she said in my mom's voice"
      {frame = "medium", actor = "Juno", angle = "low", move = "push_in"},     -- "you didn't have to"
      {frame = "close", actor = "Juno", angle = "high", move = "push_in"},   -- "you said anytime"
    },
  },

  -- 37: Every voice from the park. Every mom. Every name. It had always been her.
  [37] = {
    look = "night", beat = "twist",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "scared")
      juno(K, "stare", "AppleBitten")
    end,
    beats = {
      {frame = "close", actor = "Juno", angle = "low", move = "push_in"},   -- every voice, every mom
      {frame = "close", actor = "Sam", angle = "high"},                           -- "every mom"
      {frame = "medium", actor = "Juno", angle = "three_quarter"},               -- "every name"
      {frame = "close", actor = "Juno", angle = "dutch", move = "push_in"},      -- "it had always been her" (twist #2, dutch)
    },
  },

  -- 38: "Where's Leo?" I said. She looked out the window. At the park.   (dusk from here)
  [38] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "worried")
      juno(K, "stare", "AppleBitten")
    end,
    run = function(K, S)
      talk(K, S, "Sam", 0.12, 0.8)                                          -- "Where's Leo?"
      at(S, 1.2, function() K.turn("Juno", V(160, 2.7, -311)) end)         -- slow turn to the window
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = "three_quarter"},
      {frame = "medium", actor = "Juno", angle = "three_quarter", move = "push_in"},
    },
  },

  -- 39: "Fifty years ago, nobody called me in," she said. "Not once."   (Juno sad)
  [39] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "sad")
      juno(K, "sad", "AppleBitten")
    end,
    run = function(K, S)
      talk(K, S, "Juno", 0.12, 2.2)    -- "Fifty years ago, nobody called me in,"
      talk(K, S, "Juno", 2.85, 0.75)   -- "Not once."
    end,
    beats = {
      {frame = "close", actor = "Juno", angle = "eye_level"},
      {frame = "wide", actor = "Juno", angle = "eye_level", move = "pull_out"},   -- small and alone at the table
      {frame = "medium", actor = "Juno", angle = "three_quarter", move = "push_in"},
    },
  },

  -- 40: "So now I call everyone. That way, nobody's out there alone."
  [40] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samDoor(K, "sad")
      juno(K, "sad", "AppleBitten")
    end,
    run = function(K, S)
      talk(K, S, "Juno", 0.12, 1.6)    -- "So now I call everyone."
      talk(K, S, "Juno", 1.85, 1.1)    -- "That way, nobody's out there alone."
    end,
    beats = {
      {frame = "close", actor = "Juno", angle = "three_quarter", move = "push_in"},
      {frame = "close", actor = "Sam", angle = "eye_level"},
    },
  },

  -- 41: I should have run. Instead, I opened the front door.   (the door swings open ~80 deg about its hinge, creak at ev "door_open")
  [41] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K); K.only("Sam", "Juno")
      samOpen(K, "scared")
      juno(K, "stare", "AppleBitten")
    end,
    run = function(K, S)
      at(S, 1.3, function() K.turn("Sam", V(148.1, 0.7, -299)) end)   -- he turns to the door
      at(S, evT(S, "door_open", 2.374) - 0.3, function() swingDoor(80, 0.8) end)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = "eye_level", move = "push_in"},
      {frame = "medium", actor = "Sam", angle = "low", move = "static"},   -- the door and its dark porch pane
    },
  },

  -- 42: I rang our bell and yelled, "Juno! Time to come in!"   (Sam's REAL porch, Birch Street, dusk)
  [42] = {
    look = "dusk", clock = 18.05,
    setup = function(K, S)
      begin(K); K.only("Sam")
      samPorch(K, "worried")
    end,
    run = function(K, S)
      at(S, evT(S, "ring_end", 0.693), function() K.ring("SamBell", 1.5) end)
      at(S, 1.7, function()
        K.turn("Sam", V(-32.4, GY, -60))      -- toward the park
        K.anim("Sam", "point")
        K.face("Sam", "worried", 0.1)
      end)
      talk(K, S, "Sam", 1.8, 1.3)              -- "Juno! Time to come in!"
    end,
    beats = {
      {frame = "insert", focus = "SamBell", from = V(-1, 0.05, -0.2), span = 2.6, move = "push_in"},   -- the bell swings
      {frame = "medium", actor = "Sam", angle = "low"},                                                    -- he yells at the park
    },
  },

  -- 43: She dropped the apple. Nobody had ever said it to her before.   (drop at ev "drop_apple"; she cries)
  [43] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K, 80); K.only("Sam", "Juno")      -- the front door stays open after 41
      samOpen(K, "worried")
      juno(K, "stare", "AppleBitten")
    end,
    run = function(K, S)
      at(S, evT(S, "drop_apple", 1.003), function()
        local h = K.actor("Juno"):FindFirstChild("RightHand")
        local p0 = h and h.Position or V(164.5, 3.8, -301)
        K.drop("Juno")
        K.face("Juno", "cry", 0.3)
        local a = K.prop("AppleBitten", CFrame.lookAt(p0, p0 + V(0.5, 0.9, -1)))
        if not a then return end
        local t0, dur = os.clock(), 0.35
        while true do                         -- a straight fall, a little sideways to its resting spot
          local u = math.min((os.clock() - t0) / dur, 1)
          local p = V(p0.X + (APPLE_FLOOR.X - p0.X) * u, p0.Y + (APPLE_FLOOR.Y - p0.Y) * u * u, p0.Z + (APPLE_FLOOR.Z - p0.Z) * u)
          a:PivotTo(CFrame.lookAt(p, p + V(0.5, 0.9, -1)))
          if u >= 1 then break end
          task.wait()
        end
      end)
    end,
    beats = {
      {frame = "insert", at = V(164.6, 2.6, -301.6), from = V(0.3, 0.15, -1), span = 4, move = "static"},   -- the apple falls
      {frame = "close", actor = "Juno", angle = "eye_level", move = "push_in"},                              -- she cries
    },
  },

  -- 44: "Race you home?" she whispered.   (Juno smiles, soft goodbye; the apple lies on the floor)
  [44] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K, 80); K.only("Sam", "Juno")
      samOpen(K, "sad")
      juno(K, "smile")
      floorApple(K)
    end,
    run = function(K, S)
      talk(K, S, "Juno", 0.12, 1.0)    -- "Race you home?"
    end,
    beats = {
      {frame = "close", actor = "Juno", angle = "three_quarter", move = "push_in"},
      {frame = "medium", actor = "Juno", angle = "eye_level", move = "static"},
    },
  },

  -- 45: "Last one's it." And she was gone. Just an apple on the floor. With one bite.
  [45] = {
    look = "dusk",
    setup = function(K, S)
      beginK(K, 80); K.only("Sam", "Juno")
      samOpen(K, "sad")
      juno(K, "smile")
      floorApple(K)
    end,
    run = function(K, S)
      talk(K, S, "Sam", 0.12, 1.2)     -- "Last one's it."
      at(S, evT(S, "gone", 1.923), function() K.offstage("Juno") end)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = "eye_level"},
      {frame = "insert", at = V(165.6, 2.6, -300), from = V(0, 0.12, 1), span = 5.5, move = "static"},   -- her chair; she vanishes
      {frame = "insert", at = APPLE_FLOOR, from = V(0.5, 0.9, -1), span = 1.4, move = "push_in"},          -- the bitten apple on the floor
    },
  },

  -- 46: In the morning, Leo walked out of the park. Muddy. Shaking. Home.
  [46] = {
    look = "day", clock = 10.5,
    setup = function(K, S)
      begin(K); K.only("Leo", "Okafor")
      K.lights(false)
      put(K, "Leo", -28, GY, -112, -28, -80, "worried")
      K.anim("Leo", "walk")
      put(K, "Okafor", -28, GY, -86, -28, -112, "worried")
    end,
    run = function(K, S)
      at(S, 0.05, function() K.anim("Leo", "walk"); K.walk("Leo", V(-28, GY, -99), 4.2) end)
      at(S, 1.9, function() K.anim("Okafor", "run"); K.walk("Okafor", V(-28, GY, -96), 8) end)
      at(S, 3.0, function() K.face("Leo", "smile", 0.3); K.face("Okafor", "smile", 0.3) end)
      at(S, 3.2, function() K.anim("Okafor", "cheer") end)
    end,
    beats = {
      {frame = "wide", actor = "Leo", angle = "eye_level", move = "pull_out"},   -- the park in the morning, a small figure at the trees
      {frame = "full", actor = "Leo", angle = "eye_level", move = "track"},      -- he walks out
      {frame = "medium", actor = "Leo", angle = "three_quarter", move = "static"},   -- muddy, shaking
      {frame = "medium", actors = {"Leo", "Okafor"}, angle = "eye_level"},       -- home: his mom gets to him
    },
  },

  -- 47: The lights still come on in our town. The bells still ring. But nobody calls from the park anymore.   (sunset epilogue)
  [47] = {
    look = "sunset", clock = 17.45,
    setup = function(K, S)
      begin(K); K.only("Sam", "Okafor", "Dad")
      K.place("Sam", PORCH, V(-60, GY, 7.3)); K.anim("Sam", "idle"); K.face("Sam", "neutral", 0.1)
      K.place("Okafor", V(-42.5, GY, 115), V(-40, GY, 115)); K.anim("Okafor", "idle"); K.face("Okafor", "neutral", 0.1)
      K.place("Dad", V(-92.5, GY, -57), V(-95, GY, -57)); K.anim("Dad", "idle"); K.face("Dad", "neutral", 0.1)
    end,
    run = function(K, S)
      at(S, 0.4, function() K.ring("NeighborBell", 1.4) end)
      at(S, 1.6, function() K.ring("OkaforBell", 1.5) end)
      at(S, evT(S, "bells_end", 2.298), function() K.ring("NeighborBell", 1.2) end)
    end,
    beats = {
      {frame = "wide", actor = "Sam", angle = "eye_level", move = "pull_out"},                                      -- the street, lamps on
      {frame = "insert", focus = "OkaforBell", from = V(-1, 0.05, -0.3), span = 2.4, move = "static"},                  -- a bell ringing down the street
      {frame = "insert", at = V(-30, 4, -72), from = V(-0.3, 0.2, 1), span = 14, move = "static"},                  -- the park, quiet
    },
  },

  -- 48: Because every night, I ring our bell one extra time. And I call one extra name.   (the extra ring at ev "extra_name")
  [48] = {
    look = "sunset", clock = 17.55,
    setup = function(K, S)
      begin(K); K.only("Sam")
      samPorch(K, "smile")
    end,
    run = function(K, S)
      at(S, evT(S, "extra_name", 3.965) - 0.3, function() K.ring("SamBell", 1.3) end)
    end,
    beats = {
      {frame = "medium", actor = "Sam", angle = "three_quarter"},
      {frame = "close", actor = "Sam", angle = "low", move = "push_in"},
      {frame = "insert", focus = "SamBell", from = V(-1, 0.05, -0.2), span = 2.6, move = "push_in"},
    },
  },

  -- 49: And sometimes, from the yellow house, a little voice calls back. "Race you home?"   (Juno waves once in the dark doorway)
  [49] = {
    look = "sunset", clock = 17.65,
    setup = function(K, S)
      begin(K); K.only()
    end,
    run = function(K, S)
      at(S, 2.45, function()
        K.place("Juno", V(-101, GY, 37.6), V(-90, GY, 37.6))
        K.anim("Juno", "idle"); K.face("Juno", "smile", 0.2)
      end)
      at(S, 2.7, function() K.anim("Juno", "wave") end)
      at(S, 3.9, function() K.anim("Juno", "idle") end)
    end,
    beats = {
      {frame = "insert", at = V(-102.6, 5, 37), from = V(1, 0.03, -0.3), span = 30, move = "push_in"},    -- the yellow house, the faded sign
      {frame = "close", actor = "Juno", angle = "eye_level", move = "push_in"},   -- the small figure in the dark doorway
      {frame = "full", actor = "Juno", angle = "eye_level", move = "static"},                           -- a small figure waves
    },
  },

  -- 50: "Last one's it."   (final shot: Sam smiles softly on his porch)
  [50] = {
    look = "sunset", clock = 17.75,
    setup = function(K, S)
      begin(K); K.only("Sam")
      K.place("Sam", PORCH, V(-60, GY, 7.3))
      K.anim("Sam", "idle"); K.face("Sam", "smile", 0.3)
    end,
    run = function(K, S)
      talk(K, S, "Sam", 0.12, 0.85)    -- "Last one's it."
    end,
    beats = {
      {frame = "medium", actor = "Sam", angle = "eye_level", move = "pull_out"},
    },
  },
}
