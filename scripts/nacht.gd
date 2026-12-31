class_name Nacht
## Das Stueck Nacht unter dem Schirm. Wer wissen will, ob es an einer Stelle dunkel ist, fragt hier.
## Zaehlt nur fuer den Schirm: Der Abend der Welt ist nie dunkel genug fuer Sternplatten.
const WEIT := 9.0
static var mitte := Vector3.ZERO
static var r := 0.0
static func drin(p: Vector3, rand := 0.0) -> bool: return r > 1.0 and p.distance_to(mitte) < r - rand
