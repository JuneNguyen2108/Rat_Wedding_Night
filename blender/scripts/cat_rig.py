# Rigged, animated cat for M3 (requirements ENM-1..3, ART-3). Real size: 0.46 m body, 0.25 m at the shoulder.
# The body is grown from a skeleton line with a Skin modifier (organic shape), then subdivided. One armature, weights
# computed from bone distance, ten actions. Front = -Y, origin on the ground under the body.
# The fur colour is set in Godot per cat (ginger / black / grey), so one .glb serves every cat.
import sys, importlib, math
sys.path.insert(0, "C:/Users/LucyS/Rat_Wedding_Night_3D/blender/scripts")
import common
importlib.reload(common)
from common import *
from mathutils import Quaternion

FPS = 30
# joint name: (x, y, z, skin radius)
J = {
    "root": (0, 0.0, 0.0, 0),
    "pelvis": (0, 0.15, 0.245, 0.072), "spine": (0, 0.02, 0.25, 0.068), "chest": (0, -0.11, 0.255, 0.074),
    "neck": (0, -0.18, 0.29, 0.046), "head": (0, -0.235, 0.335, 0.056), "snout": (0, -0.305, 0.318, 0.026),
    "tail1": (0, 0.215, 0.255, 0.02), "tail2": (0, 0.28, 0.27, 0.018), "tail3": (0, 0.34, 0.3, 0.016),
    "tail4": (0, 0.38, 0.35, 0.015), "tail5": (0, 0.4, 0.42, 0.014), "tail6": (0, 0.405, 0.49, 0.012),
    "tail7": (0, 0.4, 0.55, 0.009),
}
for s, x in (("L", -1), ("R", 1)):
    J.update({
        f"shoulder{s}": (x * 0.05, -0.12, 0.2, 0.034), f"elbow{s}": (x * 0.05, -0.135, 0.12, 0.022),
        f"wrist{s}": (x * 0.05, -0.14, 0.04, 0.015), f"fpaw{s}": (x * 0.05, -0.165, 0.014, 0.017),
        f"hip{s}": (x * 0.06, 0.14, 0.2, 0.046), f"knee{s}": (x * 0.06, 0.09, 0.12, 0.028),
        f"hock{s}": (x * 0.06, 0.16, 0.055, 0.016), f"hpaw{s}": (x * 0.06, 0.13, 0.014, 0.018),
    })
# skin edges (graph of the body)
EDGES = [("pelvis", "spine"), ("spine", "chest"), ("chest", "neck"), ("neck", "head"), ("head", "snout"),
         ("pelvis", "tail1"), ("tail1", "tail2"), ("tail2", "tail3"), ("tail3", "tail4"), ("tail4", "tail5"),
         ("tail5", "tail6"), ("tail6", "tail7")]
for s in "LR":
    EDGES += [("chest", f"shoulder{s}"), (f"shoulder{s}", f"elbow{s}"), (f"elbow{s}", f"wrist{s}"), (f"wrist{s}", f"fpaw{s}"),
              ("pelvis", f"hip{s}"), (f"hip{s}", f"knee{s}"), (f"knee{s}", f"hock{s}"), (f"hock{s}", f"hpaw{s}")]
# bones: name, head joint, tail joint, parent
BONES = [("root", "root", None, None), ("hips", "pelvis", "spine", "root"), ("spine", "spine", "chest", "hips"),
         ("chest", "chest", "neck", "spine"), ("neck", "neck", "head", "chest"), ("head", "head", "snout", "neck")]
BONES += [(f"tail{i}", f"tail{i}", f"tail{i + 1}", "hips" if i == 1 else f"tail{i - 1}") for i in range(1, 7)]
for s in "LR":
    BONES += [(f"upperarm{s}", f"shoulder{s}", f"elbow{s}", "chest"), (f"forearm{s}", f"elbow{s}", f"wrist{s}", f"upperarm{s}"),
              (f"fpaw{s}", f"wrist{s}", f"fpaw{s}", f"forearm{s}"),
              (f"thigh{s}", f"hip{s}", f"knee{s}", "hips"), (f"shin{s}", f"knee{s}", f"hock{s}", f"thigh{s}"),
              (f"hpaw{s}", f"hock{s}", f"hpaw{s}", f"shin{s}")]


def _v(name):
    x, y, z, _ = J[name]
    return Vector((x, y, z))


# ------------------------------------------------------------------ mesh
def build_mesh():
    names = [n for n in J if n != "root"]
    me = bpy.data.meshes.new("cat_skin_src")
    me.from_pydata([_v(n) for n in names], [(names.index(a), names.index(b)) for a, b in EDGES], [])
    ob = bpy.data.objects.new("cat_skin_src", me)
    bpy.context.scene.collection.objects.link(ob)
    ob.modifiers.new("skin", "SKIN")
    sub = ob.modifiers.new("sub", "SUBSURF")
    sub.levels = 2
    sv = me.skin_vertices[0].data
    for i, n in enumerate(names):
        r = J[n][3]
        sv[i].radius = (r, r * (1.12 if n in ("pelvis", "spine", "chest") else 1.0))
        sv[i].use_root = n == "spine"
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    body = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    bpy.data.objects.remove(ob, do_unlink=True)
    bpy.data.meshes.remove(me)
    bm = bmesh.new()
    bm.from_mesh(body)
    for f in bm.faces:
        f.material_index = 0
    # ears (triangular cones), eyes, nose
    head = _v("head")
    for sx in (-1, 1):
        mx = (Matrix.Translation(head + Vector((sx * 0.032, 0.008, 0.045))) @ Matrix.Rotation(sx * -0.25, 4, "Y")
              @ Matrix.Rotation(-0.15, 4, "X"))
        r = bmesh.ops.create_cone(bm, cap_ends=True, segments=4, radius1=0.022, radius2=0.002, depth=0.05, matrix=mx)
        for f in {f for v in r["verts"] for f in v.link_faces}:
            f.material_index = 0
        mx = Matrix.Translation(head + Vector((sx * 0.024, -0.048, 0.012))) @ Matrix.Diagonal((1.0, 0.55, 1.15, 1))
        r = bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=7, radius=0.0135, matrix=mx)
        for f in {f for v in r["verts"] for f in v.link_faces}:
            f.material_index = 1
    r = bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=5, radius=0.007, matrix=Matrix.Translation(_v("snout") + Vector((0, -0.024, 0.006))))
    for f in {f for v in r["verts"] for f in v.link_faces}:
        f.material_index = 2
    for f in bm.faces:
        f.smooth = True
    # box-projected UVs in metres (fur texture repeats every 0.5 m)
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:
        n = f.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for l in f.loops:
            c = l.vert.co
            a, b = ((c.y, c.z), (c.x, c.z), (c.x, c.y))[ax]
            l[uv].uv = (a / 0.5, b / 0.5)
    final = bpy.data.meshes.new("cat_body")
    bm.to_mesh(final)
    bm.free()
    final.materials.append(tex_mat("cat_fur", "fur.png", (0.5, 0.5), rough=0.95))
    final.materials.append(mat("cat_eye", (1.0, 0.7, 0.1), rough=0.2, emit=(1.0, 0.65, 0.05), emit_strength=4.0))
    final.materials.append(mat("cat_nose", (0.45, 0.14, 0.14), rough=0.6))
    ob = bpy.data.objects.new("cat_body", final)
    bpy.context.scene.collection.objects.link(ob)
    return ob


# ------------------------------------------------------------------ armature
def build_armature():
    arm_data = bpy.data.armatures.new("cat_rig")
    arm = bpy.data.objects.new("cat_rig", arm_data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for name, a, b, parent in BONES:
        eb = arm_data.edit_bones.new(name)
        eb.head = _v(a)
        eb.tail = _v(b) if b else _v(a) + Vector((0, 0, 0.08))
        eb.align_roll(Vector((0, -1, 0)) if abs((eb.tail - eb.head).normalized().z) > 0.7 else Vector((0, 0, 1)))
        if parent:
            eb.parent = arm_data.edit_bones[parent]
            eb.use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm


def skin_weights(body, arm):
    """Each vertex follows its two nearest bones (inverse distance^4); eyes, nose and ears follow the head only."""
    segs = []
    for b in arm.data.bones:
        if b.name == "root":
            continue
        segs.append((b.name, b.head_local.copy(), b.tail_local.copy()))
        body.vertex_groups.new(name=b.name)
    head_only = set()
    me = body.data
    for p in me.polygons:
        if p.material_index in (1, 2):
            head_only.update(p.vertices)
    ear_zone = _v("head") + Vector((0, 0.008, 0.045))
    for v in me.vertices:
        if v.index in head_only or (v.co - ear_zone).length < 0.05 and v.co.z > _v("head").z + 0.02:
            body.vertex_groups["head"].add([v.index], 1.0, "REPLACE")
            continue
        ds = []
        for name, a, b in segs:
            ab = b - a
            t = max(0.0, min(1.0, (v.co - a).dot(ab) / ab.length_squared))
            ds.append(((v.co - (a + ab * t)).length, name))
        ds.sort()
        (d1, n1), (d2, n2) = ds[0], ds[1]
        w1, w2 = 1.0 / max(d1, 1e-4) ** 4, 1.0 / max(d2, 1e-4) ** 4
        body.vertex_groups[n1].add([v.index], w1 / (w1 + w2), "REPLACE")
        body.vertex_groups[n2].add([v.index], w2 / (w1 + w2), "ADD")
    body.parent = arm
    mod = body.modifiers.new("rig", "ARMATURE")
    mod.object = arm


# ------------------------------------------------------------------ animation
AXES = {"pitch": Vector((1, 0, 0)), "yaw": Vector((0, 0, 1)), "roll": Vector((0, 1, 0))}


def local_q(arm, bone, rots):
    """World-axis rotations (pitch = about X: + swings a downward leg BACKWARDS / tips a forward bone DOWN,
    yaw = about Z, roll = about Y) -> the pose-bone quaternion."""
    R = arm.data.bones[bone].matrix_local.to_3x3()
    q = Quaternion()
    for axis, deg in rots:
        q = Quaternion(AXES[axis], math.radians(deg)) @ q
    return (R.inverted() @ q.to_matrix() @ R).to_quaternion()


def key(arm, frame, spec, root_off=(0, 0, 0)):
    """spec: {bone: [(axis, degrees), ...]}; every bone is keyed (unlisted = rest)."""
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = local_q(arm, pb.name, spec.get(pb.name, []))
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        if pb.name == "root":
            R = arm.data.bones["root"].matrix_local.to_3x3()
            pb.location = R.inverted() @ Vector(root_off)
            pb.keyframe_insert("location", frame=frame)


def tail_wave(t, amp, base_pitch=0.0, axis="yaw", speed=1.0):
    return {f"tail{i}": [("pitch", base_pitch * (1 if i < 3 else 0.4)), (axis, amp * math.sin((t * speed - i * 0.12) * math.tau))]
            for i in range(1, 7)}


def legs_walk(t, swing, lift, phase_fr=0.0):
    """Diagonal walk: front-left with hind-right."""
    spec = {}
    for s, ph_f, ph_h in (("L", 0.0, 0.5), ("R", 0.5, 0.0)):
        f = math.sin((t + ph_f + phase_fr) * math.tau)
        h = math.sin((t + ph_h + phase_fr) * math.tau)
        fl = max(0.0, math.cos((t + ph_f + phase_fr) * math.tau))       # lifting while swinging forward
        hl = max(0.0, math.cos((t + ph_h + phase_fr) * math.tau))
        spec[f"upperarm{s}"] = [("pitch", swing * f)]
        spec[f"forearm{s}"] = [("pitch", lift * fl)]
        spec[f"fpaw{s}"] = [("pitch", -lift * fl * 0.6)]
        spec[f"thigh{s}"] = [("pitch", swing * h)]
        spec[f"shin{s}"] = [("pitch", -lift * hl * 0.8)]
        spec[f"hpaw{s}"] = [("pitch", lift * hl * 0.6)]
    return spec


def merge(*specs):
    out = {}
    for s in specs:
        for k, v in s.items():
            out.setdefault(k, []).extend(v)
    return out


def action(arm, name, frames, fn, loop=True):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    for f in range(0, frames + 1, 2 if frames > 20 else 1):
        spec, off = fn(f / frames)
        key(arm, f + 1, spec, off)
    if loop:                                       # make the last key equal the first for seamless loops
        spec, off = fn(0.0)
        key(arm, frames + 1, spec, off)
    act.frame_range = (1, frames + 1)
    return act


def build_actions(arm):
    arm.animation_data_create()
    acts = []
    acts.append(action(arm, "idle", 90, lambda t: (merge(
        {"chest": [("pitch", 1.5 * math.sin(t * math.tau))], "head": [("yaw", 8 * math.sin(t * math.tau)), ("pitch", -4)]},
        tail_wave(t, 10, -15)), (0, 0, 0.003 * math.sin(t * math.tau)))))
    acts.append(action(arm, "walk", 30, lambda t: (merge(
        legs_walk(t, 22, 35), {"head": [("pitch", 2 * math.sin(t * 2 * math.tau))]}, tail_wave(t, 8, -25, speed=1)),
        (0, 0, 0.006 * math.sin(t * 2 * math.tau)))))
    acts.append(action(arm, "stalk", 40, lambda t: (merge(
        legs_walk(t, 16, 30), {"upperarmL": [("pitch", -20)], "upperarmR": [("pitch", -20)], "forearmL": [("pitch", 35)],
                               "forearmR": [("pitch", 35)], "thighL": [("pitch", -25)], "thighR": [("pitch", -25)],
                               "shinL": [("pitch", -35)], "shinR": [("pitch", -35)], "neck": [("pitch", 18)],
                               "head": [("pitch", -22)]}, tail_wave(t, 5, 15)), (0, 0, -0.06))))

    def run(t):
        f = math.sin(t * math.tau)
        h = math.sin((t + 0.45) * math.tau)
        spec = {"hips": [("pitch", 10 * f)], "spine": [("pitch", -8 * f)], "chest": [("pitch", 6 * f)],
                "neck": [("pitch", -6 * f)], "head": [("pitch", 6 * f)]}
        for s, o in (("L", 0.0), ("R", 0.06)):
            ff = math.sin((t + o) * math.tau)
            hh = math.sin((t + 0.45 + o) * math.tau)
            spec[f"upperarm{s}"] = [("pitch", 45 * ff)]
            spec[f"forearm{s}"] = [("pitch", 40 * max(0, -ff))]
            spec[f"thigh{s}"] = [("pitch", 48 * hh)]
            spec[f"shin{s}"] = [("pitch", -40 * max(0, hh))]
        return merge(spec, tail_wave(t, 4, 30, axis="pitch", speed=2)), (0, 0, 0.02 * abs(f))
    acts.append(action(arm, "run", 16, run))
    acts.append(action(arm, "sniff", 40, lambda t: (merge(
        {"neck": [("pitch", 30)], "head": [("pitch", 20 + 6 * math.sin(t * 4 * math.tau)), ("yaw", 10 * math.sin(t * math.tau))],
         "upperarmL": [("pitch", -8)], "upperarmR": [("pitch", -8)]}, tail_wave(t, 6, -10)), (0, 0, -0.01))))
    acts.append(action(arm, "alert", 40, lambda t: (merge(
        {"neck": [("pitch", -14)], "head": [("pitch", -6), ("yaw", 4 * math.sin(t * math.tau))]},
        {f"tail{i}": [("pitch", -35 if i < 3 else -8), ("yaw", 3 * math.sin(t * math.tau))] for i in range(1, 7)}),
        (0, 0, 0.01))))

    def sit(t):
        b = math.sin(t * math.tau)
        spec = {"hips": [("pitch", -48)], "spine": [("pitch", -12)], "chest": [("pitch", -6 + 1.2 * b)],
                "neck": [("pitch", 20)], "head": [("pitch", 22), ("yaw", 10 * math.sin(t * math.tau * 0.5))]}
        for s in "LR":
            spec[f"thigh{s}"] = [("pitch", -40)]
            spec[f"shin{s}"] = [("pitch", 95)]
            spec[f"hpaw{s}"] = [("pitch", -55)]
            spec[f"upperarm{s}"] = [("pitch", 40)]
            spec[f"forearm{s}"] = [("pitch", 8)]
            spec[f"fpaw{s}"] = [("pitch", -48)]
        return merge(spec, tail_wave(t, 6, 55)), (0, 0.06, -0.08)
    acts.append(action(arm, "sit", 120, sit))

    def sleep(t):
        b = math.sin(t * math.tau)
        spec = {"spine": [("yaw", 12), ("pitch", 1.5 * b)], "chest": [("yaw", 14)], "neck": [("yaw", 25), ("pitch", 25)],
                "head": [("yaw", 25), ("pitch", 30), ("roll", 15)]}
        for s in "LR":
            spec[f"upperarm{s}"] = [("pitch", -80)]
            spec[f"forearm{s}"] = [("pitch", 150)]
            spec[f"thigh{s}"] = [("pitch", -70)]
            spec[f"shin{s}"] = [("pitch", 130)]
            spec[f"hpaw{s}"] = [("pitch", -40)]
        for i in range(1, 7):
            spec[f"tail{i}"] = [("pitch", 70 if i == 1 else 0), ("yaw", -28)]
        return spec, (0, 0, -0.15)
    acts.append(action(arm, "sleep", 120, sleep))

    def pounce(t):
        if t < 0.35:                      # crouch, wiggle
            k = t / 0.35
            spec = {"thighL": [("pitch", -30 * k)], "thighR": [("pitch", -30 * k)], "shinL": [("pitch", -45 * k)],
                    "shinR": [("pitch", -45 * k)], "upperarmL": [("pitch", -25 * k)], "upperarmR": [("pitch", -25 * k)],
                    "forearmL": [("pitch", 45 * k)], "forearmR": [("pitch", 45 * k)], "hips": [("roll", 6 * math.sin(k * 12))]}
            return merge(spec, tail_wave(t, 15, 10, speed=3)), (0, 0, -0.07 * k)
        if t < 0.65:                      # leap: everything stretched
            k = (t - 0.35) / 0.3
            spec = {"upperarmL": [("pitch", -60)], "upperarmR": [("pitch", -60)], "forearmL": [("pitch", -10)],
                    "forearmR": [("pitch", -10)], "thighL": [("pitch", 55)], "thighR": [("pitch", 55)],
                    "spine": [("pitch", -6)], "head": [("pitch", -8)]}
            return merge(spec, tail_wave(0, 0, 20, axis="pitch")), (0, -0.25 * k, 0.12 * math.sin(k * math.pi))
        k = (t - 0.65) / 0.35             # land, recover
        spec = {"upperarmL": [("pitch", -20 * (1 - k))], "upperarmR": [("pitch", -20 * (1 - k))],
                "forearmL": [("pitch", 30 * (1 - k))], "forearmR": [("pitch", 30 * (1 - k))]}
        return spec, (0, -0.25, -0.04 * (1 - k))
    acts.append(action(arm, "pounce", 30, pounce, loop=False))

    def swipe(t):
        k = math.sin(min(t / 0.45, 1.0) * math.pi * 0.5) if t < 0.45 else 1.0 - (t - 0.45) / 0.55
        strike = max(0.0, math.sin(min(1.0, max(0.0, (t - 0.3) / 0.3)) * math.pi))
        spec = {"upperarmR": [("pitch", -95 * k + 40 * strike)], "forearmR": [("pitch", -30 * k)], "fpawR": [("pitch", -40 * k)],
                "chest": [("pitch", -10 * k), ("roll", 6 * k)], "head": [("pitch", 8 * k)], "spine": [("pitch", -6 * k)],
                "thighL": [("pitch", -10 * k)], "thighR": [("pitch", -10 * k)]}
        return merge(spec, tail_wave(t, 20, -10, speed=2)), (0, 0, 0.02 * k)
    acts.append(action(arm, "swipe", 18, swipe, loop=False))
    for a in acts:                                   # each action on its own NLA track so the exporter keeps all of them
        tr = arm.animation_data.nla_tracks.new()
        tr.name = a.name
        tr.strips.new(a.name, 1, a)
    arm.animation_data.action = None
    return acts


def build_cat():
    body = build_mesh()
    arm = build_armature()
    skin_weights(body, arm)
    acts = build_actions(arm)
    return arm, body, acts


def export_cat():
    clear_all()
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    arm, body, acts = build_cat()
    bpy.context.view_layer.update()
    for o in list(bpy.context.view_layer.objects):
        o.select_set(False)
    arm.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = arm
    import logging
    logging.disable(logging.INFO)
    bpy.ops.export_scene.gltf(filepath=f"{MODEL_DIR}/cat.glb", export_format="GLB", use_selection=True, export_yup=True,
                              export_materials="EXPORT", export_animations=True, export_animation_mode="NLA_TRACKS",
                              export_skins=True, export_apply=False)
    logging.disable(logging.NOTSET)
    return len(body.data.polygons), [a.name for a in acts]
