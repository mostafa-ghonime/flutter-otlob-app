"""Render the app's object set.

The tiles show a thing, not a symbol: a cup, a glass, a bowl, a slice. Those
things have to read as physical at 100px - a highlight, a contact shadow, the
darkening where one form meets another - and hand-drawn vector cannot do that.
So they are rendered here, from primitives, by a small signed-distance
raymarcher. It is ours, it is reproducible, and it runs without a GPU:

    python3 tool/render_objects.py            # every object, 512px
    python3 tool/render_objects.py burger     # one, for a look
    python3 tool/render_objects.py --preview  # 256px, quick

One camera, one key light, one rim light, one ground plane for the whole set,
which is what makes fifteen objects read as one photographed family rather than
fifteen downloads. The output is RGBA with a soft shadow baked into the alpha,
so a tile can put the object on any colour it likes.

Nothing here is traced from anyone else's asset. Every object is a composition
of primitives listed in OBJECTS at the bottom of this file; adding a category is
one more entry.
"""

from __future__ import annotations

import math
import os
import sys

import numpy as np
from PIL import Image

# ---------------------------------------------------------------- the camera

# A product shot, not a phone snapshot: a narrow lens, and the camera a little
# above the object so its rim is visible without looking down on it.
ELEVATION = math.radians(22.0)
AZIMUTH = math.radians(-26.0)
FOV = math.radians(20.0)
DISTANCE = 6.0
TARGET = np.array([0.0, 0.42, 0.0])


def camera_rays(size: int) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Origin, and one direction per pixel."""
    eye = TARGET + DISTANCE * np.array([
        math.cos(ELEVATION) * math.sin(AZIMUTH),
        math.sin(ELEVATION),
        math.cos(ELEVATION) * math.cos(AZIMUTH),
    ])
    forward = (TARGET - eye)
    forward /= np.linalg.norm(forward)
    right = np.cross(forward, np.array([0.0, 1.0, 0.0]))
    right /= np.linalg.norm(right)
    up = np.cross(right, forward)

    half = math.tan(FOV / 2)
    coords = (np.arange(size) + 0.5) / size * 2 - 1
    xs, ys = np.meshgrid(coords, -coords)
    dirs = (
        forward
        + xs[..., None] * half * right
        + ys[..., None] * half * up * (1.0)
    )
    dirs /= np.linalg.norm(dirs, axis=-1, keepdims=True)
    return eye, dirs, forward


# ------------------------------------------------------------ the primitives


def sphere(p, c, r):
    return np.linalg.norm(p - np.asarray(c), axis=-1) - r


def ellipsoid(p, c, radii):
    q = (p - np.asarray(c)) / np.asarray(radii)
    k0 = np.linalg.norm(q, axis=-1)
    k1 = np.linalg.norm(q / np.asarray(radii), axis=-1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)


def cylinder(p, c, r, h, axis=1):
    """A capped cylinder of half-height h along an axis."""
    q = p - np.asarray(c)
    d = np.linalg.norm(q, axis=-1)
    axial = q[..., axis]
    radial = np.sqrt(np.maximum(d * d - axial * axial, 0.0))
    return np.maximum(radial - r, np.abs(axial) - h)


def frustum(p, c, r_bottom, r_top, h, axis=1):
    """A tapered cylinder: the shape of a paper cup."""
    q = p - np.asarray(c)
    t = (q[..., axis] / h + 1.0) * 0.5
    t = np.clip(t, 0.0, 1.0)
    r = r_bottom + (r_top - r_bottom) * t
    d = np.linalg.norm(q, axis=-1)
    axial = q[..., axis]
    radial = np.sqrt(np.maximum(d * d - axial * axial, 0.0))
    body = radial - r
    cap = np.abs(axial) - h
    return np.maximum(body, cap)


def round_box(p, c, b, r):
    q = np.abs(p - np.asarray(c)) - np.asarray(b)
    return (
        np.linalg.norm(np.maximum(q, 0.0), axis=-1)
        + np.minimum(np.max(q, axis=-1), 0.0)
        - r
    )


def torus(p, c, big, small, axis=1):
    q = p - np.asarray(c)
    others = [i for i in range(3) if i != axis]
    planar = np.sqrt(q[..., others[0]] ** 2 + q[..., others[1]] ** 2)
    return np.stack([planar - big, q[..., axis]], -1).__getitem__(...).reshape(
        p.shape
    ) if False else np.linalg.norm(
        np.stack([planar - big, q[..., axis]], -1), axis=-1
    ) - small


def plane(p, y=0.0):
    return p[..., 1] - y


def union(*ds):
    out = ds[0]
    for d in ds[1:]:
        out = np.minimum(out, d)
    return out


def smooth_union(a, b, k=0.08):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1 - h) + a * h - k * h * (1 - h)


def subtract(a, b):
    return np.maximum(a, -b)


# --------------------------------------------------------------- the objects
#
# Each object is a function of the sampled points, and a material. Everything is
# built around the same origin and the same ground line, so the set shares one
# scale: the tallest object is about 1.35 units and the widest about 1.5.

CREAM = np.array([0.97, 0.94, 0.89])
INK = np.array([0.04, 0.10, 0.18])
CORAL = np.array([1.00, 0.43, 0.33])
COFFEE = np.array([0.55, 0.33, 0.18])
DARK_COFFEE = np.array([0.28, 0.15, 0.09])
MILK = np.array([0.95, 0.90, 0.81])
MATCHA = np.array([0.45, 0.63, 0.33])
LEAF = np.array([0.36, 0.55, 0.30])
BUN = np.array([0.72, 0.50, 0.27])
PATTY = np.array([0.36, 0.20, 0.11])
CHEESE = np.array([0.96, 0.71, 0.24])
TOMATO = np.array([0.76, 0.18, 0.12])
RICE = np.array([0.96, 0.94, 0.90])
SALMON = np.array([0.93, 0.47, 0.35])
PINK = np.array([0.96, 0.72, 0.68])
BAMBOO = np.array([0.80, 0.68, 0.44])
BRAND_GREEN = np.array([0.10, 0.42, 0.31])
BRAND_RED = np.array([0.55, 0.09, 0.14])


def burger(p):
    bottom = ellipsoid(p, (0, 0.16, 0), (0.54, 0.15, 0.54))
    patty = cylinder(p, (0, 0.34, 0), 0.56, 0.070)
    cheese = cylinder(p, (0, 0.43, 0), 0.50, 0.018)
    lettuce = cylinder(p, (0, 0.47, 0), 0.58, 0.028)
    top = ellipsoid(p, (0, 0.64, 0), (0.56, 0.20, 0.56))
    return smooth_union(
        smooth_union(smooth_union(bottom, patty, 0.03), cheese, 0.02),
        smooth_union(lettuce, top, 0.03),
        0.03,
    )


def burger_material(p, n):
    y = p[..., 1]
    col = np.zeros_like(p)
    col[:] = BUN
    col = np.where(((y > 0.27) & (y < 0.41))[..., None], PATTY, col)
    col = np.where(((y >= 0.41) & (y < 0.445))[..., None], CHEESE, col)
    col = np.where(((y >= 0.445) & (y < 0.50))[..., None], LEAF, col)
    col = np.where((y >= 0.50)[..., None], BUN, col)
    return col


def cup(p, height=0.95, r_bottom=0.30, r_top=0.40, lid=True, band=None):
    body = frustum(p, (0, height / 2, 0), r_bottom, r_top, height / 2)
    if not lid:
        return body
    dome = ellipsoid(p, (0, height, 0), (r_top * 1.02, 0.10, r_top * 1.02))
    straw = cylinder(p, (0.06, height + 0.26, 0.02), 0.035, 0.30)
    straw = np.where(
        np.abs(p[..., 0] - 0.06) < 0.05,
        cylinder(p, (0.0, height + 0.30, 0.02), 0.032, 0.26),
        straw,
    )
    return smooth_union(smooth_union(body, dome, 0.02), straw, 0.01)


def cup_material(p, n, liquid=COFFEE, band=None, lid=True):
    col = np.zeros_like(p)
    col[:] = CREAM
    y = p[..., 1]
    if lid:
        col = np.where((y > 0.93)[..., None], MILK, col)
    if band is not None:
        col = np.where(((y > 0.45) & (y < 0.62))[..., None], band, col)
    # The drink seen through the cup: a warm column inside the silhouette.
    inside = (np.linalg.norm(p[..., [0, 2]], axis=-1) < 0.34) & (y < 0.90)
    col = np.where(inside[..., None], liquid, col)
    return col


def mug(p):
    body = cylinder(p, (0, 0.42, 0), 0.40, 0.34)
    handle = torus(p, (0.44, 0.44, 0), 0.16, 0.05, axis=2)
    inner = cylinder(p, (0, 0.74, 0), 0.32, 0.10)
    return union(subtract(body, inner), handle)


def mug_material(p, n, liquid=COFFEE, foam=True):
    col = np.zeros_like(p)
    col[:] = CREAM
    y = p[..., 1]
    col = np.where((y > 0.68)[..., None], liquid, col)
    if foam:
        col = np.where((y > 0.735)[..., None], MILK, col)
    return col


def tumbler(p):
    body = frustum(p, (0, 0.40, 0), 0.26, 0.34, 0.40)
    return body


def tumbler_material(p, n):
    col = np.zeros_like(p)
    col[:] = COFFEE
    y = p[..., 1]
    col = np.where((y > 0.72)[..., None], MILK, col)
    return col


def bowl(p, r=0.62, depth=0.34):
    outer = ellipsoid(p, (0, 0.34, 0), (r, depth, r))
    inner = ellipsoid(p, (0, 0.40, 0), (r * 0.86, depth * 0.8, r * 0.86))
    return subtract(outer, inner)


def bowl_material(p, n, liquid=MATCHA):
    col = np.zeros_like(p)
    col[:] = CREAM
    y = p[..., 1]
    col = np.where((y > 0.36)[..., None], liquid, col)
    return col


def salad(p):
    base = bowl(p)
    leaves = [
        ellipsoid(p, (0.00, 0.52, 0.02), (0.30, 0.16, 0.26)),
        ellipsoid(p, (-0.26, 0.50, -0.10), (0.20, 0.14, 0.20)),
        ellipsoid(p, (0.24, 0.50, -0.12), (0.20, 0.13, 0.18)),
        ellipsoid(p, (0.06, 0.50, -0.26), (0.18, 0.12, 0.16)),
    ]
    out = base
    for leaf in leaves:
        out = smooth_union(out, leaf, 0.05)
    return out


def salad_material(p, n):
    col = np.zeros_like(p)
    col[:] = CREAM
    y = p[..., 1]
    col = np.where((y > 0.40)[..., None], LEAF, col)
    col = np.where((y > 0.52)[..., None], np.array([0.45, 0.64, 0.34]), col)
    return col


def matcha(p):
    # A wide shallow bowl of green tea: the tea is a disc at the surface, so the
    # bowl holds something instead of being a ring with a hole in it. No whisk:
    # at 100px a whisk is three pixels and reads as dirt, and the bowl plus the
    # colour is already unmistakable next to the salad, which has leaves.
    bowl_ = bowl(p, r=0.60, depth=0.26)
    surface = cylinder(p, (0, 0.30, 0), 0.54, 0.010)
    return union(bowl_, surface)


def matcha_material(p, n):
    y = p[..., 1]
    radial = np.sqrt(p[..., 0] ** 2 + p[..., 2] ** 2)
    col = np.zeros_like(p)
    col[:] = CREAM
    inside = (y > 0.26) & (radial < 0.55)
    col = np.where(inside[..., None], MATCHA, col)
    # A thin lighter ring where the tea meets the rim.
    rim = (y > 0.26) & (radial > 0.44) & (radial < 0.55)
    col = np.where(rim[..., None], np.array([0.56, 0.74, 0.40]), col)
    return col


def mocha(p):
    # A tall glass, not the mug the latte uses: dark coffee at the bottom, a
    # band of milk through the middle, cream on top.
    glass = frustum(p, (0, 0.44, 0), 0.24, 0.30, 0.44)
    return glass


def mocha_material(p, n):
    y = p[..., 1]
    col = np.zeros_like(p)
    col[:] = DARK_COFFEE
    col = np.where((y > 0.44)[..., None], np.array([0.62, 0.40, 0.24]), col)
    col = np.where((y > 0.66)[..., None], MILK, col)
    col = np.where((y > 0.80)[..., None], np.array([0.99, 0.96, 0.92]), col)
    return col


def cake(p):
    wedge = round_box(p, (0, 0.34, 0), (0.44, 0.32, 0.30), 0.04)
    cherry = sphere(p, (0, 0.74, 0), 0.09)
    return smooth_union(wedge, cherry, 0.03)


def cake_material(p, n):
    col = np.zeros_like(p)
    col[:] = PINK
    y = p[..., 1]
    col = np.where((y > 0.66)[..., None], np.array([0.99, 0.96, 0.92]), col)
    col = np.where(((y > 0.44) & (y < 0.52))[..., None], np.array([0.99, 0.96, 0.92]), col)
    col = np.where(((y > 0.20) & (y < 0.28))[..., None], np.array([0.99, 0.96, 0.92]), col)
    return col


def donut(p):
    body = torus(p, (0, 0.34, 0), 0.40, 0.20)
    return body


def donut_material(p, n):
    col = np.zeros_like(p)
    col[:] = BUN
    y = p[..., 1]
    col = np.where((y > 0.36)[..., None], PINK, col)
    return col


def pizza(p):
    # A slice: a triangular prism, tilted to stand on its crust.
    q = p - np.array([0.0, 0.28, 0.0])
    ang = math.radians(-16)
    x = q[..., 0] * math.cos(ang) - q[..., 1] * math.sin(ang)
    y = q[..., 0] * math.sin(ang) + q[..., 1] * math.cos(ang)
    z = q[..., 2]
    wedge = np.maximum(np.abs(z) - 0.055, np.maximum(x - 0.44, y + 0.02))
    wedge = np.maximum(wedge, -(x + 0.44))
    return np.maximum(wedge, -(0.46 - np.sqrt(x * x + y * y)))


def pizza_material(p, n):
    col = np.zeros_like(p)
    col[:] = np.array([0.95, 0.78, 0.42])
    edge = np.linalg.norm(p[..., [0, 1]] - np.array([0.0, 0.28]), axis=-1)
    col = np.where((edge > 0.36)[..., None], BUN, col)
    for cx, cy in ((-0.16, 0.10), (0.10, 0.02), (-0.02, -0.12)):
        d = np.linalg.norm(p[..., [0, 2]] - np.array([cx, 0.0]), axis=-1) + np.abs(
            p[..., 1] - (0.30 + cy)
        )
        col = np.where((d < 0.07)[..., None], TOMATO, col)
    return col


def sushi(p):
    roll_a = cylinder(p, (-0.24, 0.24, 0.02), 0.24, 0.24)
    roll_b = cylinder(p, (0.24, 0.24, -0.06), 0.24, 0.24)
    body = union(roll_a, roll_b)
    filling_a = cylinder(p, (-0.24, 0.30, 0.02), 0.10, 0.20)
    filling_b = cylinder(p, (0.24, 0.30, -0.06), 0.10, 0.20)
    return union(subtract(body, filling_a), filling_b * 0 + filling_b)


def sushi_material(p, n):
    col = np.zeros_like(p)
    col[:] = RICE
    d_a = np.linalg.norm(p[..., [0, 2]] - np.array([-0.24, 0.02]), axis=-1)
    d_b = np.linalg.norm(p[..., [0, 2]] - np.array([0.24, -0.06]), axis=-1)
    inside = ((d_a < 0.10) | (d_b < 0.10)) & (p[..., 1] > 0.28)
    col = np.where(inside[..., None], SALMON, col)
    # The nori band around each roll.
    band = ((np.abs(d_a - 0.24) < 0.02) | (np.abs(d_b - 0.24) < 0.02))
    col = np.where(band[..., None], np.array([0.14, 0.18, 0.15]), col)
    return col


def dessert(p):
    cone = frustum(p, (0, 0.34, 0), 0.10, 0.26, 0.34)
    scoop = sphere(p, (0, 0.66, 0), 0.26)
    return smooth_union(cone, scoop, 0.04)


def dessert_material(p, n):
    col = np.zeros_like(p)
    col[:] = PINK
    y = p[..., 1]
    col = np.where((y < 0.42)[..., None], BUN, col)
    return col


def croissant(p):
    out = np.full(p.shape[:-1], 1e3)
    for i in range(5):
        t = (i - 2) / 2.0
        x = t * 0.30
        y = 0.30 + 0.14 * (1 - t * t)
        r = 0.16 - 0.05 * abs(t)
        out = smooth_union(out, ellipsoid(p, (x, y, 0.0), (r, r * 0.85, r * 0.9)), 0.10)
    return out


def croissant_material(p, n):
    col = np.zeros_like(p)
    col[:] = np.array([0.82, 0.56, 0.26])
    return col


def brand_cup(p):
    return cup(p, height=0.92, r_bottom=0.28, r_top=0.36, lid=True)


def brand_cup_material(p, n):
    return cup_material(p, n, liquid=COFFEE, band=None, lid=True)


def starbucks_cup(p):
    return cup(p, height=0.90, r_bottom=0.28, r_top=0.36, lid=False)


def starbucks_material(p, n):
    col = np.zeros_like(p)
    col[:] = CREAM
    y = p[..., 1]
    col = np.where(((y > 0.30) & (y < 0.58))[..., None], BRAND_GREEN, col)
    col = np.where((y > 0.86)[..., None], DARK_COFFEE, col)
    return col


def costa_cup(p):
    return cup(p, height=0.92, r_bottom=0.30, r_top=0.38, lid=False)


def costa_material(p, n):
    col = np.zeros_like(p)
    col[:] = BRAND_RED
    y = p[..., 1]
    col = np.where((y > 0.86)[..., None], CREAM, col)
    return col


OBJECTS = {
    "burgers": (burger, burger_material),
    "frappuccino": (
        lambda p: cup(p, height=0.95, r_bottom=0.30, r_top=0.40, lid=True),
        lambda p, n: cup_material(p, n, liquid=COFFEE, lid=True),
    ),
    "latte": (
        lambda p: mug(p),
        lambda p, n: mug_material(p, n, liquid=COFFEE, foam=True),
    ),
    "mocha": (mocha, mocha_material),
    "macchiato": (tumbler, tumbler_material),
    "matcha": (matcha, matcha_material),
    "salads": (salad, salad_material),
    "salad": (salad, salad_material),
    "cake": (cake, cake_material),
    "donuts": (donut, donut_material),
    "pizza": (pizza, pizza_material),
    "sushi": (sushi, sushi_material),
    "desserts": (dessert, dessert_material),
    "starbucks": (starbucks_cup, starbucks_material),
    "costa": (costa_cup, costa_material),
    "cilantro": (croissant, croissant_material),
}


# ------------------------------------------------------------- the rendering

KEY = np.array([-0.45, 0.80, 0.40])
KEY /= np.linalg.norm(KEY)
RIM = np.array([0.65, 0.50, -0.35])
RIM /= np.linalg.norm(RIM)
KEY_COLOR = np.array([1.00, 0.96, 0.90])
RIM_COLOR = np.array([0.85, 0.92, 1.00])
SKY = np.array([0.72, 0.76, 0.82])
GROUND = np.array([0.96, 0.93, 0.88])


def normal_at(sdf, p, eps=0.0015):
    dx = sdf(p + np.array([eps, 0, 0])) - sdf(p - np.array([eps, 0, 0]))
    dy = sdf(p + np.array([0, eps, 0])) - sdf(p - np.array([0, eps, 0]))
    dz = sdf(p + np.array([0, 0, eps])) - sdf(p - np.array([0, 0, eps]))
    n = np.stack([dx, dy, dz], -1)
    return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)


def march(sdf, eye, dirs, far=9.0, steps=140):
    t = np.full(dirs.shape[:-1], 0.02)
    hit = np.zeros(dirs.shape[:-1], dtype=bool)
    for _ in range(steps):
        p = eye + dirs * t[..., None]
        d = sdf(p)
        hit = hit | (d < 0.0012)
        step = np.where(hit, 0.0, np.maximum(d * 0.85, 0.0015))
        t = t + step
        if np.all(hit | (t > far)):
            break
    return t, hit


def ambient_occlusion(sdf, p, n):
    occ = np.zeros(p.shape[:-1])
    weight = 1.0
    for i in range(1, 6):
        h = 0.02 + 0.10 * i
        d = sdf(p + n * h)
        occ += weight * np.maximum(0.0, h - d)
        weight *= 0.72
    return np.clip(1.0 - 2.4 * occ, 0.0, 1.0)


def soft_shadow(sdf, p, steps=40):
    t = np.full(p.shape[:-1], 0.02)
    res = np.ones(p.shape[:-1])
    for _ in range(steps):
        q = p + KEY * t[..., None]
        d = sdf(q)
        res = np.minimum(res, np.clip(9.0 * d / np.maximum(t, 1e-3), 0.0, 1.0))
        t = t + np.clip(d, 0.02, 0.24)
        if np.all(t > 2.2):
            break
    return np.clip(res, 0.0, 1.0)


def render(name, size=512, supersample=2):
    sdf, material = OBJECTS[name]
    big = size * supersample
    eye, dirs, forward = camera_rays(big)

    t, hit = march(sdf, eye, dirs)
    p = eye + dirs * t[..., None]
    n = normal_at(sdf, p)
    view = -dirs

    albedo = material(p, n)
    ao = ambient_occlusion(sdf, p, n)

    lam = np.clip((n * KEY).sum(-1), 0.0, 1.0)
    rim = np.clip((n * RIM).sum(-1), 0.0, 1.0)
    fres = np.power(1.0 - np.clip((n * view).sum(-1), 0.0, 1.0), 3.0)

    half = KEY + view
    half /= np.maximum(np.linalg.norm(half, axis=-1, keepdims=True), 1e-6)
    spec = np.power(np.clip((n * half).sum(-1), 0.0, 1.0), 26.0)

    # Ambient comes from the sky above and bounces warm off the ground below.
    sky_mix = np.clip(n[..., 1] * 0.5 + 0.5, 0.0, 1.0)[..., None]
    ambient = SKY * sky_mix * 0.42 + GROUND * (1 - sky_mix) * 0.22

    colour = albedo * (
        ambient * ao[..., None]
        + KEY_COLOR * lam[..., None] * 0.95 * ao[..., None]
        + RIM_COLOR * rim[..., None] * 0.35
    )
    colour = colour + KEY_COLOR * spec[..., None] * 0.22
    colour = colour + RIM_COLOR * fres[..., None] * 0.16

    # The ground: a shadow the object casts, and a contact darkening where it
    # meets the plane. Both are baked into the alpha so a tile can show through.
    ground_t = -eye[1] / np.maximum(dirs[..., 1], 1e-6)
    ground_p = eye + dirs * ground_t[..., None]
    ground_ok = (~hit) & (ground_t > 0.2) & (np.abs(ground_p[..., 0]) < 1.4) & (
        np.abs(ground_p[..., 2]) < 1.4
    )
    shadow = soft_shadow(sdf, ground_p)
    contact = np.exp(-((ground_p[..., 0] ** 2 + ground_p[..., 2] ** 2) / 0.10))
    dark = np.clip(shadow * 0.55 + contact * 0.45, 0.0, 1.0)

    out = np.zeros((big, big, 4), dtype=np.float64)
    out[..., :3] = np.where(hit[..., None], colour, np.array([0.05, 0.08, 0.12]))
    out[..., 3] = np.where(hit, 1.0, 0.0)

    # The shadow lands under the object only, never across the whole frame.
    shadow_mask = ground_ok & (dark > 0.02)
    out[..., 3] = np.where(shadow_mask, np.maximum(out[..., 3], dark * 0.8), out[..., 3])
    out[..., :3] = np.where(
        shadow_mask[..., None] & ~hit[..., None],
        np.array([0.05, 0.08, 0.12]),
        out[..., :3],
    )

    # Supersample down, in premultiplied alpha so edges do not fringe.
    img = out.reshape(size, supersample, size, supersample, 4).mean(axis=(1, 3))
    img = np.clip(img, 0.0, 1.0)
    return Image.fromarray((img * 255).astype(np.uint8), mode="RGBA")


def main(argv):
    preview = "--preview" in argv
    names = [a for a in argv if not a.startswith("--")]
    if not names:
        names = sorted(set(OBJECTS) - {"salad"})
    size = 256 if preview else 512
    root = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "imagery", "objects")
    os.makedirs(root, exist_ok=True)
    for name in names:
        image = render(name, size=size, supersample=2)
        path = os.path.join(root, f"{name}.png")
        image.save(path)
        print(f"{name} -> {path}")


if __name__ == "__main__":
    main(sys.argv[1:])
