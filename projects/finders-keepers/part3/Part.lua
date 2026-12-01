-- Part 3 (lines 37-52): Friday. Wren cries at the gate, the dig, the twist (the mitten was in Sam's pocket), the ending.
-- Look: golden to line 42, sunset from 43 to the end (never night). Only Sam, Wren and the trunk from line 40 on.
-- Layout in front of the trunk (front faces +X, lid back x 179.7..182.7): Sam z 12.8 / Wren z 17.2 at x 186, camera on the +X side.
local GY = 0.5
local function P(x, z) return Vector3.new(x, GY, z) end

local function evT(S, id, fb)
  local ok, t = pcall(S.ev, id)
  if ok and type(t) == "number" then return t end
  return fb
end

local function at(S, t, fn) S.at(t, function() task.spawn(fn) end) end
local function talk(K, S, name, t, dur) at(S, t, function() K.talk(name, dur) end) end

local function begin(K) K.clearFX() end

-- actor in place, idle, with a face
local function put(K, name, x, z, lx, lz, face)
  K.place(name, P(x, z), P(lx, lz))
  K.anim(name, "idle")
  K.face(name, face, 0.1)
end

-- the padlock is a part or a model: show/hide every part of it
local function padlock(show)
  pcall(function()
    local p = workspace.Set.SchoolYard.Trunk.Padlock
    local function set(o) if o:IsA("BasePart") then o.Transparency = show and 0 or 1 end end
    set(p)
    for _, d in ipairs(p:GetDescendants()) do set(d) end
  end)
end

-- every line that shows the trunk: names, lid state (0 shut / 70 open, instant), padlock
local function trunk(K, lid, lock)
  K.trunkNames({"BRODY K."})
  K.lid(lid)
  padlock(lock)
end

local function prop(K, name, x, y, z, yaw)
  return K.prop(name, CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end

-- lost things dug out of the trunk, lying on the grass beside it (gloves + yo-yo south, shoe + yo-yos north)
local function litter(K)
  prop(K, "Glove", 184.2, 1.0, 10.4, 30)
  prop(K, "Glove", 185.2, 1.0, 9.4, -50)
  prop(K, "Yoyo", 184.0, 1.0, 8.4, 0)
  prop(K, "Sneaker", 184.4, 1.0, 21.0, 80)
  prop(K, "Yoyo", 185.4, 1.0, 22.0, 0)
  prop(K, "Yoyo", 183.9, 1.0, 22.6, 0)
end

-- People shots from line 42 on are inserts pinned to the actor ({actor, off} + a WORLD `from`): the camera side
-- never depends on the actor's facing, so the client's stale facing at a cut (Sam turned in place 41 -> 42)
-- can't poison the 180-degree memory and put the lens behind them again (dry run: 42-46 were all filmed from behind).
-- Sizes (pinned inserts: frame height ~1.28 x span): close ~4.2, medium ~5.5, face ~2.4.
local V = Vector3.new
local function on(name, off, from, span, extra)
  local c = {frame = "insert", at = {actor = name, off = off}, from = from, span = span}
  for k, v in pairs(extra or {}) do c[k] = v end
  return c
end
local CHEST = V(0.2, 0.3, 0)   -- close: head to knees
local FACE = V(0.25, 1.2, 0)   -- head and shoulders

-- the red mitten held in front of Sam's chest (Sam facing +X); its broad side faces the lens
local MOFF = V(1.15, 0.4, 0.1)
local function mitten(K)
  local p = K.actor("Sam"):GetPivot().Position + MOFF
  K.prop("Mitten", CFrame.new(p) * CFrame.Angles(0, math.rad(90), 0))
end
local MIT = {actor = "Sam", off = MOFF}

-- Sam and Wren standing side by side facing the lens (+X), the trunk right behind them: lines 43-48
local function pair(K, samFace, wrenFace)
  put(K, "Sam", 186, 12.8, 195, 12.8, samFace)
  put(K, "Wren", 186, 17.2, 195, 17.2, wrenFace)
end

-- lines 49-52: Wren dead centre in front of the trunk (it is right behind her), facing the lens;
-- Sam a step in front of her, to the side, facing her. The pale hand reaches out from her right side.
local function reach(K, samFace)
  put(K, "Wren", 185.4, 15.0, 195, 15.0, "stare")
  put(K, "Sam", 189.0, 12.2, 185.4, 15.0, samFace)
end
local HAND = V(186.8, 3.9, 15.6)
local function paleHand(K)
  local h = K.prop("PaleHand", CFrame.lookAt(HAND, HAND + V(1, -0.05, -0.35)))
  if h then h:ScaleTo(1.2) end
end

return {
  -- 37: On Friday, Wren was crying at the gate. Mr. Dunn leaves in the background, not looking at her.
  [37] = {
    look = "golden", clock = 16.8,
    setup = function(K, S)
      begin(K); K.only("Wren", "Dunn")
      trunk(K, 0, true)
      put(K, "Wren", 184, 33, 195, 33, "cry")
      K.place("Dunn", P(171, 38.5), P(140, 38.5))
      K.face("Dunn", "neutral", 0.1)
      task.spawn(function() K.walk("Dunn", P(140, 38.5), 3) end)
      K.anim("Dunn", "walk")
    end,
    beats = {
      {frame = "wide", actor = "Wren", angle = "eye_level"},   -- "on Friday": the gate, Dunn small behind her
      {frame = "close", actor = "Wren", angle = 15},           -- "Wren was crying at the gate"
    },
  },

  -- 38: "I lost my other mitten," she said. "I have to find it before I get picked up."
  [38] = {
    look = "golden", clock = 16.85,
    setup = function(K, S)
      begin(K); K.only("Wren", "Sam")
      trunk(K, 0, true)
      put(K, "Wren", 184, 33, 195, 33, "cry")
      -- looks just past her (not dead on the Sam-Wren line) so the 180 side is unambiguous and the -30 lens clears her
      put(K, "Sam", 186.5, 28, 183, 32.5, "worried")
    end,
    run = function(K, S)
      talk(K, S, "Wren", 0.12, 1.55)  -- "I lost my other mitten"
      talk(K, S, "Wren", 2.5, 1.95)   -- "I have to find it before I get picked up"
    end,
    beats = {
      {frame = "medium", actor = "Wren", angle = -30},   -- (37.2 was her close: a different size)
      {frame = "close", actor = "Sam", angle = -30},     -- dry run: +30 put Wren's back over a fifth of the frame
      {frame = "medium", actors = {"Wren", "Sam"}, side = Vector3.new(1, 0, 0)},
    },
  },

  -- 39: "It might be in the trunk," I said. I knew how to open it now. Paperclip.
  [39] = {
    look = "golden", clock = 16.9,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, true)
      put(K, "Sam", 185.5, 18.5, 185.5, 9, "worried")
      put(K, "Wren", 186.5, 22.5, 186, 16, "cry")
      prop(K, "Paperclip", 183.2, 2.3, 15.0, 0)
    end,
    run = function(K, S)
      talk(K, S, "Sam", 0.12, 0.95)   -- "It might be in the trunk"
      at(S, evT(S, "paperclip", 2.872), function()
        padlock(false)
        K.lid(70, 0.8)
      end)
    end,
    beats = {
      {frame = "close", actor = "Sam", angle = 20},
      {frame = "insert", at = Vector3.new(182.8, 2.3, 15), from = Vector3.new(1, 0.15, 0), span = 1.8},   -- the padlock + paperclip
      {frame = "insert", at = Vector3.new(182.5, 2.8, 15), from = Vector3.new(1, 0.45, 0), span = 4.5},   -- the lock drops, the lid lifts
    },
  },

  -- 40: We dug through thirty years of lost things. Gloves. Yo-yos. Shoes.
  [40] = {
    look = "golden", clock = 17.0,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 70, false)
      put(K, "Sam", 185.5, 12.8, 180, 12.8, "sad")
      put(K, "Wren", 185.5, 17.5, 180, 17.5, "cry")
      litter(K)
    end,
    beats = {
      {frame = "medium", actors = {"Sam", "Wren"}, side = Vector3.new(1, 0, 0), angle = "high"},           -- both at the open trunk (high: over them into it)
      {frame = "insert", at = Vector3.new(184.7, 1.0, 9.9), from = Vector3.new(0.5, 0.9, -0.6), span = 2.5},   -- gloves
      {frame = "insert", at = Vector3.new(184.6, 1.0, 21.6), from = Vector3.new(0.5, 0.9, 0.6), span = 3},     -- yo-yos, a shoe
    },
  },

  -- 41: No red mitten. (into the open trunk)
  [41] = {
    look = "golden", clock = 17.1,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 70, false)
      put(K, "Sam", 185.5, 12.8, 180, 12.8, "worried")
      put(K, "Wren", 185.5, 17.5, 180, 17.5, "cry")
      litter(K)
    end,
    beats = {
      {frame = "insert", at = Vector3.new(181.2, 2.2, 15), from = Vector3.new(0.7, 1.2, 0), span = 4},
    },
  },

  -- 42: "It's not here," I said. Sam turns to the lens.
  [42] = {
    look = "golden", clock = 17.15,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 70, false)
      put(K, "Sam", 185.5, 12.8, 195, 12.8, "sad")
      put(K, "Wren", 185.5, 17.5, 180, 17.5, "cry")
      litter(K)
    end,
    run = function(K, S) talk(K, S, "Sam", 0.12, 0.85) end,
    beats = {
      on("Sam", CHEST, V(1, 0.08, -0.35), 4.1),   -- pinned: Sam turned in place, a preset would use his old facing
    },
  },

  -- 43: Wren stopped crying. All at once. Like turning off a tap. (the turn; lid shut again)
  [43] = {
    beat = "twist",
    look = "sunset", clock = 17.3,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "worried", "cry")
    end,
    run = function(K, S)
      at(S, evT(S, "tap", 2.788), function()
        K.face("Wren", "stare", 0.05)   -- the tap: crying stops instantly
        K.face("Sam", "scared", 0.3)
      end)
    end,
    beats = {
      {frame = "medium", actors = {"Sam", "Wren"}, side = Vector3.new(1, 0, 0)},   -- "Wren stopped crying" (dutch: the twist)
      on("Sam", CHEST, V(1, 0.3, -0.35), 4.0),                                     -- "all at once": Sam's reaction, a touch high
      on("Wren", FACE, V(1, 0.02, 0.3), 2.6, {move = "snap_zoom"}),                -- "tap": her face goes dead, punch-in on the stinger
    },
  },

  -- 44: "I know," she said. "It was never in there." Wren still, lens at her chest (looking up at her).
  [44] = {
    look = "sunset", clock = 17.35,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "scared", "stare")
    end,
    run = function(K, S)
      talk(K, S, "Wren", 0.12, 1.05)   -- "I know"
      talk(K, S, "Wren", 2.9, 1.85)    -- "It was never in there"
    end,
    beats = {
      on("Wren", CHEST, V(1, 0, 0.4), 4.2, {move = "static"}),
      on("Sam", CHEST, V(1, 0.32, -0.2), 4.2, {move = "static"}),
      on("Wren", V(0.25, 0.9, 0), V(1, 0, 0.15), 3.0, {move = "snap_zoom"}),   -- "never IN there" (boom)
    },
  },

  -- 45: My hand got cold. So I put it in my hoodie pocket.
  [45] = {
    look = "sunset", clock = 17.4,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "worried", "stare")
    end,
    beats = {
      on("Sam", FACE, V(1, 0.05, -0.4), 2.8),               -- "my hand got cold"
      on("Sam", V(0.6, -0.2, 0), V(1, 0.55, -0.3), 2.2),    -- "so I put it in my hoodie pocket": down at the pocket
    },
  },

  -- 46: Something soft. Tiny. Warm. The red mitten comes out of the pocket on the "tiny warm" cut.
  [46] = {
    look = "sunset", clock = 17.45,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "scared", "stare")
    end,
    run = function(K, S)
      at(S, 1.36, function() mitten(K) end)   -- just before the beat-2 cut (1.386)
    end,
    beats = {
      on("Sam", CHEST, V(1, 0.08, 0.25), 4.4),             -- "something soft"
      {frame = "insert", at = MIT, from = V(1, 0.4, 0.15), span = 1.6},   -- "tiny. warm.": the mitten, big, in his hand
    },
  },

  -- 47: A red mitten. Still warm. Like someone had just taken it off. (off = boom)
  [47] = {
    look = "sunset", clock = 17.5,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "scared", "stare")
      mitten(K)
    end,
    beats = {
      {frame = "insert", at = MIT, from = V(0.8, 0.55, -0.55), span = 1.8},   -- "a red mitten"
      on("Sam", CHEST, V(1, 0.1, -0.15), 4.2),                                -- "still warm" (the mitten at his chest)
      {frame = "medium", actors = {"Sam", "Wren"}, side = Vector3.new(1, 0, 0)},   -- "taken it off": Wren, still, next to him
    },
  },

  -- 48: Wren never lost it. She left it. For me.
  [48] = {
    look = "sunset", clock = 17.55,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      pair(K, "scared", "stare")
      mitten(K)
    end,
    beats = {
      on("Wren", CHEST, V(1, 0.03, 0.2), 4.3),                                 -- "Wren never lost it"
      {frame = "insert", at = MIT, from = V(1, 0.2, -0.3), span = 1.6},        -- "she left it"
      on("Wren", V(0.25, 1.0, 0), V(1, 0, 0.3), 2.8, {move = "push_in", move_strength = 0.08}),   -- "for me"
    },
  },

  -- 49: She held out her bare, freezing hand. (Wren in front of the trunk facing the lens; the pale hand reaches out)
  [49] = {
    look = "sunset", clock = 17.6,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      reach(K, "scared")
    end,
    run = function(K, S)
      at(S, evT(S, "hand", 0.0) + 0.05, function() paleHand(K) end)
    end,
    beats = {
      on("Wren", V(0.5, 0.2, 0.2), V(1, 0.06, 0.45), 4.6),                     -- "she held out her bare": Wren, the hand coming out
      {frame = "insert", at = {actor = "PaleHand", off = V(0, 0, 0)}, from = V(0.7, 0.45, 0.7), span = 1.6},   -- "freezing hand"
    },
  },

  -- 50: Behind her, the trunk lid creaked open. (from shut, lid_open event)
  [50] = {
    look = "sunset", clock = 17.65,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 0, false)
      reach(K, "scared")
      paleHand(K)
    end,
    run = function(K, S)
      at(S, evT(S, "lid_open", 1.962), function() K.lid(70, 0.9) end)
    end,
    beats = {
      on("Wren", V(-0.3, -0.2, 0), V(1, 0.04, 0.15), 5.2, {move = "hold"}),       -- "behind her": the shut trunk right behind
      on("Wren", V(-2.2, 0.9, 0), V(0.75, 0.3, 1), 7.5, {move = "snap_zoom"}),   -- the lid creaks open beside/over her (boom): 3/4 so the lid clears her body
    },
  },

  -- 51: "Finders keepers?" she whispered. Wren extreme close.
  [51] = {
    look = "sunset", clock = 17.7,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 70, false)
      reach(K, "scared")
      paleHand(K)
    end,
    run = function(K, S) talk(K, S, "Wren", 0.12, 1.55) end,
    beats = {
      on("Wren", V(0.25, 1.3, 0.05), V(1, 0.05, 0.25), 2.2, {move = "hold"}),   -- "finders keepers": extreme close, open lid behind
      {frame = "insert", at = {actor = "PaleHand", off = V(-0.4, 0.3, 0)}, from = V(1, 0.12, 0.35), span = 3.2},   -- "she whispered": the hand
    },
  },

  -- 52: "Losers wee-" Sam frozen, staring at the lens; Wren and the open trunk over his shoulder. Hard cut mid-word.
  [52] = {
    look = "sunset", clock = 17.7,
    setup = function(K, S)
      begin(K); K.only("Sam", "Wren")
      trunk(K, 70, false)
      put(K, "Wren", 185.4, 15.0, 195, 15.0, "stare")
      put(K, "Sam", 189.0, 12.2, 195, 12.2, "scared")
      paleHand(K)
    end,
    run = function(K, S) talk(K, S, "Sam", 0.12, 1.0) end,
    beats = {
      on("Sam", V(0, 0.4, 0), V(1, 0.08, -0.25), 3.9, {move = "hold"}),
    },
  },
}
