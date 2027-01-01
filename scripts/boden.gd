class_name Boden
extends Resource
## Hoehe und Bodenart auf einem Raster. Wird beim Bau der Welt aus den Gelaendemeshes gerechnet; Gras, Spuren und Schritte lesen hier nach.

enum {NICHTS, WIESE, SAND, WEG, SCHOKO, GUSS, PLATINE, ASPHALT, BLECH, PLATTE, PLASTIK, ALU, GLITCH, STOFF}
@export var x0 := 0.0
@export var z0 := 0.0
@export var cell := 0.5
@export var w := 0
@export var d := 0
@export var h := PackedFloat32Array()
@export var k := PackedByteArray()
## Hier steht etwas auf dem Boden, da waechst kein Halm hindurch: ein Bit je Viertelmeter (tools/kahl.gd)
@export var leer := PackedByteArray()
const FEIN := 0.25
func _platz(x: float, z: float) -> int: var b := int(w * cell / FEIN); var i := roundi((x - x0) / FEIN); var j := roundi((z - z0) / FEIN); return -1 if i < 0 or j < 0 or i >= b or j >= int(d * cell / FEIN) else j * b + i
func besetzt(x: float, z: float) -> bool: var n := -1 if leer.is_empty() else _platz(x, z); return n >= 0 and (leer[n >> 3] >> (n & 7)) & 1 == 1
func besetze(x: float, z: float) -> void:
	if leer.is_empty(): leer.resize((int(w * cell / FEIN) * int(d * cell / FEIN) >> 3) + 1)
	var n := _platz(x, z); if n >= 0: leer[n >> 3] |= 1 << (n & 7)

func art(x: float, z: float) -> int:
	var i := roundi((x - x0) / cell); var j := roundi((z - z0) / cell); return NICHTS if i < 0 or j < 0 or i >= w or j >= d else k[j * w + i]
## Hoehe zwischen vier Rasterpunkten; -99 ausserhalb, an Klippen oder steiler als grenze
func hoehe(x: float, z: float, grenze := 9.0) -> float:
	var u := (x - x0) / cell; var v := (z - z0) / cell; var i := floori(u); var j := floori(v); if i < 0 or j < 0 or i >= w - 1 or j >= d - 1: return -99.0
	var a := h[j * w + i]; var b := h[j * w + i + 1]; var c := h[j * w + w + i]; var e := h[j * w + w + i + 1]; var lo := minf(minf(a, b), minf(c, e)); if lo < -50.0 or maxf(maxf(a, b), maxf(c, e)) - lo > grenze: return -99.0
	u -= i; v -= j; return lerpf(lerpf(a, b, u), lerpf(c, e, u), v)
func neigung(x: float, z: float) -> Vector3:
	var a := hoehe(x - 0.3, z); var b := hoehe(x + 0.3, z); var c := hoehe(x, z - 0.3); var e := hoehe(x, z + 0.3); if minf(minf(a, b), minf(c, e)) < -50.0: return Vector3.UP
	return Vector3((a - b) / 0.6, 1.0, (c - e) / 0.6).normalized()

## meshes: [[MeshInstance3D, Versatz], ...]. Vertexfarbe: g = Sand, b = Weg, a = 1 - Schokolade
static func aus(meshes: Array, ax: float, az: float, bx: float, bz: float, c := 0.5) -> Boden:
	var o := Boden.new(); o.x0 = ax; o.z0 = az; o.cell = c; o.w = int((bx - ax) / c) + 1; o.d = int((bz - az) / c) + 1; o.h.resize(o.w * o.d); o.h.fill(-99.0); o.k.resize(o.w * o.d)
	for m: Array in meshes:
		var ar := (m[0] as MeshInstance3D).mesh.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var f: PackedColorArray = ar[Mesh.ARRAY_COLOR]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var off: Vector3 = m[1]
		for t in range(0, ix.size(), 3):
			var a := v[ix[t]] + off; var b := v[ix[t + 1]] + off; var e := v[ix[t + 2]] + off; var dd := (b.z - e.z) * (a.x - e.x) + (e.x - b.x) * (a.z - e.z); if absf(dd) < 1e-5 or (e - a).cross(b - a).normalized().y < 0.35: continue
			for j in range(maxi(0, ceili((minf(a.z, minf(b.z, e.z)) - az) / c)), mini(o.d - 1, floori((maxf(a.z, maxf(b.z, e.z)) - az) / c)) + 1):
				for i in range(maxi(0, ceili((minf(a.x, minf(b.x, e.x)) - ax) / c)), mini(o.w - 1, floori((maxf(a.x, maxf(b.x, e.x)) - ax) / c)) + 1):
					var x := ax + i * c - e.x; var z := az + j * c - e.z; var p := ((b.z - e.z) * x + (e.x - b.x) * z) / dd; var q := ((e.z - a.z) * x + (a.x - e.x) * z) / dd; if p < -0.001 or q < -0.001 or p + q > 1.001: continue
					var y := p * a.y + q * b.y + (1.0 - p - q) * e.y; var n := j * o.w + i; if y <= o.h[n]: continue
					var g := f[ix[t]] * p + f[ix[t + 1]] * q + f[ix[t + 2]] * (1.0 - p - q); o.h[n] = y; o.k[n] = WEG if g.b > 0.5 and g.b > g.g else (SAND if g.g > 0.45 else (SCHOKO if g.a < 0.5 else WIESE))
	return o
