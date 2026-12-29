class_name StoryZirkus
extends Regie
## Zirkus Absurdio: der Direktor am Tor, das Aufwachen, Kasimir und die grosse Vorstellung.

func ankunft() -> void: landen("", "zirkus")
func boss_intro(b: Kasimir) -> void: b.wake()
func boss_down(b: Kasimir) -> void: l.fertig("kasimir"); b.zahm()
func erwacht(_n: Node3D, _k: int, _t: String) -> void: pass
func show() -> void: pass
