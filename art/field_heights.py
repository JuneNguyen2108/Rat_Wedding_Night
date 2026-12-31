"""Saves the height map of the valley for Blender (which has no scipy).   python art/field_heights.py -> art/field_heights.npz
Source: docs/reference/terrain/terrain_plan.py. Metres, x east, y north, origin = middle of the stone bridge."""
import os, sys; H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H + "/../docs/reference/terrain"); sys.dont_write_bytecode = True
import numpy as np, terrain_plan as t
np.savez_compressed(H + "/field_heights.npz", z=t.Z.astype("f2"), lime=t.LAYER["lime"][::4, ::4].astype("f2"), out=t.LAYER["out"][::4, ::4].astype("f2"), ter=t.LAYER["ter"][::4, ::4], x0=t.X[0], y0=t.Y[0], step=t.STEP)
print("HEIGHTS", t.Z.shape, "along the way", [round(t.z_at(x, y), 1) for x, y in ((446, -32), (424, -44), (404, -22), (392, -8), (365, 0), (188, 56), (130, 56), (76, 50), (73, 30), (66, 12), (50, 2), (43, 27), (34, -1), (18, 0), (5, 0), (-10, 0), (-22, 0))])
