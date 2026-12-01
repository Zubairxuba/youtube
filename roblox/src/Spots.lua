-- BACKLOT SPOT REGISTRY (WORKFLOW.md 3i). Tested 2026-11-22 with Framer.plan in Play (Sam, close/medium/full/wide x eye_level/three_quarter).
-- pos = where the actor stands (ground is found by K.place), look = what the actor faces (the camera ends up in FRONT of the actor).
-- bad = shot codes that had to shift/were blocked: size letter (c/m/f/w) + angle (E = eye_level, 3 = three_quarter). Avoid them.
-- "legs" (only the legs hidden, e.g. by the picket fence) counts as OK.
-- Usage in a Part file: local s = Spots.PARK.swings; K.place("Sam", s.pos, s.look)
local V = Vector3.new
return {
	STREET = {     -- Birch St: road x=-70, Sam's sidewalk x=-52, houses across the road
		sidewalk_a = {pos = V(-52, 0, -10), look = V(-70, 0, -10), bad = {}},
		sidewalk_b = {pos = V(-52, 0, 30), look = V(-70, 0, 30), bad = {}},
		road_a     = {pos = V(-70, 0, -25), look = V(-70, 0, -60), bad = {}},
		crosswalk  = {pos = V(-70, 0, -45), look = V(-70, 0, -20), bad = {}},
		-- near curb by the crosswalk signal: the pole is at (-53.5, -45) and every signal face points to the street (-X); never stage within 4 studs of it
		curb_sam   = {pos = V(-55, 0, -37.5), look = V(-70, 0, -45), bad = {}},   -- used by The Crosswalk Button take 3, clean in QA
		curb_leo   = {pos = V(-56.5, 0, -41.5), look = V(-70, 0, -45), bad = {}},
		busstop    = {pos = V(-82, 0, -22), look = V(-70, 0, -22), bad = {}},
		watertower = {pos = V(-150, 0, 15), look = V(-135, 0, 15), bad = {"c3", "m3", "f3", "w3"}},
	},
	SAM_HOUSE = {  -- front yard + porch (door, bell post), living room inside
		yard     = {pos = V(-44, 0, 0), look = V(-60, 0, 0), bad = {}},
		porch    = {pos = V(-37, 0, 13.6), look = V(-50, 0, 13.6), bad = {"wE"}},
		path     = {pos = V(-45, 0, 8), look = V(-60, 0, 8), bad = {"c3", "m3", "f3", "w3"}},
		living   = {pos = V(-14, 0, 0), look = V(-30, 0, 0), bad = {"cE", "mE", "fE", "wE", "w3"}},
	},
	KITCHEN = {    -- interior x 148..172, z -311..-289 (door on the west wall at z -300, window north, counters east, bookcase west)
		-- no ceiling: call K.interior() in the line setup. Re-tested 2026-11-22 after the kitchen was rebuilt. No wide shots.
		table_e = {pos = V(166, 0, -296), look = V(150, 0, -296), bad = {"wE", "w3"}},
		stove   = {pos = V(166, 0, -306), look = V(150, 0, -306), bad = {"wE"}},
		window  = {pos = V(158, 0, -293), look = V(158, 0, -308), bad = {"wE", "w3"}},
	},
	CLASSROOM = {  -- (160, 0, -220), whiteboard on the north wall (z ~ -207); HAS a ceiling: no wide shots
		front      = {pos = V(160, 0, -210), look = V(160, 0, -225), bad = {"w3"}},
		aisle      = {pos = V(160, 0, -224), look = V(160, 0, -208), bad = {"wE", "w3"}},
		aisle_back = {pos = V(160, 0, -230), look = V(160, 0, -208), bad = {"w3"}},
	},
	SCHOOLYARD = { -- school building x 214..328, fence x=176, gate z 20..49
		path   = {pos = V(200, 0, 35), look = V(185, 0, 35), bad = {}},
		lunch  = {pos = V(205, 0, -5), look = V(190, 0, -5), bad = {}},
		swings = {pos = V(198, 0, 77), look = V(185, 0, 77), bad = {}},
		trunk  = {pos = V(186, 0, 17), look = V(200, 0, 17), bad = {}},
	},
	PARK = {       -- swings (-25, -75), bench (-42, -55), slide
		swings = {pos = V(-25, 0, -52), look = V(-25, 0, -40), bad = {}},
		bench  = {pos = V(-42, 0, -49), look = V(-42, 0, -35), bad = {"wE"}},
		slide  = {pos = V(-10, 0, -60), look = V(5, 0, -60), bad = {}},
	},
	STORE = {      -- HardwareStore (-132, -15): storefront faces the street (+X); interior floor y=3
		front    = {pos = V(-100, 0, -15), look = V(-80, 0, -15), bad = {"w3"}},
		sign     = {pos = V(-98, 0, -10), look = V(-80, 0, -10), bad = {}},
		inside   = {pos = V(-132, 3, -15), look = V(-115, 3, -15), bad = {}},
		inside_b = {pos = V(-125, 3, -25), look = V(-140, 3, -25), bad = {}},
	},
	OAK = {        -- "Ready or Not" (set_ron.lua): old oak (215,-128) north, lawn z -126..-75, tube slide (192,-108) mouth faces east,
	               -- fence+gate z=-70 (gap x 212..222), poster board (232,-68), bench (243,-95). UNTESTED: check QA.
		lawn       = {pos = V(215, 0, -100), look = V(215, 0, -78), bad = {}},   -- camera toward the gate
		lawn_oak   = {pos = V(215, 0, -104), look = V(215, 0, -128), bad = {}},  -- camera toward the oak (oak behind the actor's face)
		oak_front  = {pos = V(215, 0, -121), look = V(215, 0, -100), bad = {}},  -- actor at the trunk, camera on the lawn (the shade door is behind)
		tunnel     = {pos = V(203, 0, -108), look = V(225, 0, -108), bad = {}},  -- at the tunnel mouth, camera east
		tunnel_in  = {pos = V(192, 0, -108), look = V(225, 0, -108), bad = {}},  -- INSIDE the arch (Juno hides)
		gate_in    = {pos = V(217, 0, -75), look = V(217, 0, -100), bad = {}},   -- inside the gate, camera on the lawn
		gate_out   = {pos = V(217, 0, -62), look = V(217, 0, -80), bad = {}},    -- outside the gate, camera inside the park
		board_in   = {pos = V(228, 0, -76), look = V(228, 0, -100), bad = {}},   -- beside the poster board, camera on the lawn
		bench      = {pos = V(238, 0, -95), look = V(222, 0, -95), bad = {}},
	},
	PICTURE = {    -- "Picture Day" (set_pd.lua). School front wall x=256, steps face WEST (the camera tripod stands at x=224, z=35).
	               -- Tier tops: front x~234.5 (y 2.1), middle x~239 (y 3.5), back x~244.5 (y 4.9); the school pillars stand at x>=247.7 (keep clear). UNTESTED: check QA.
		tripod  = {pos = V(222, 0, 40), look = V(250, 0, 40), bad = {}},     -- the photographer stands BESIDE the camera (tripod at 224, 35), on the far side from the crowd-facing shots
		teacher = {pos = V(229, 0, 23), look = V(240, 0, 33), bad = {}},     -- Mrs. Okafor at the side of the steps
		sign    = {pos = V(209, 0, 21), look = V(214, 0, 21), bad = {}},     -- reading the gym-door sign
		path    = {pos = V(190, 0, 35), look = V(222, 0, 35), bad = {}},     -- walking in along the path toward the steps
		f1 = {pos = V(234.5, 0, 26.5), look = V(224, 0, 35), bad = {}}, f2 = {pos = V(234.5, 0, 31), look = V(224, 0, 35), bad = {}},
		f3 = {pos = V(234.5, 0, 35.5), look = V(224, 0, 35), bad = {}}, f4 = {pos = V(234.5, 0, 40), look = V(224, 0, 35), bad = {}},
		f5 = {pos = V(234.5, 0, 44.5), look = V(224, 0, 35), bad = {}},
		m1 = {pos = V(239, 0, 28.7), look = V(224, 0, 35), bad = {}}, m2 = {pos = V(239, 0, 33.2), look = V(224, 0, 35), bad = {}},
		m3 = {pos = V(239, 0, 37.7), look = V(224, 0, 35), bad = {}}, m4 = {pos = V(239, 0, 42.2), look = V(224, 0, 35), bad = {}},
		b1 = {pos = V(244.5, 0, 26.5), look = V(224, 0, 35), bad = {}}, b2 = {pos = V(244.5, 0, 31), look = V(224, 0, 35), bad = {}},
		b3 = {pos = V(244.5, 0, 35.5), look = V(224, 0, 35), bad = {}}, b4 = {pos = V(244.5, 0, 40), look = V(224, 0, 35), bad = {}},
		b5 = {pos = V(244.5, 0, 44.5), look = V(224, 0, 35), bad = {}},
	},
	HALL = {       -- hallway photo wall (set_pd.lua): back wall z=246 (photos face +Z), floor to z=272, x 78..122. NO ceiling.
		c = {pos = V(100, 0, 257), look = V(100, 0, 246), bad = {}},
		l = {pos = V(93, 0, 257), look = V(100, 0, 246), bad = {}},
		r = {pos = V(107, 0, 257), look = V(100, 0, 246), bad = {}},
		far = {pos = V(100, 0, 266), look = V(100, 0, 246), bad = {}},
	},
}
