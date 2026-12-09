/-!
# Words: character-level verification against printed BOE text

BOE XML breaks laws into `<bloque>` elements per article/disposición, while subdivisions inside an
article (`1.`, `2.`, `a)`, `b)`, `1.º`, `2.º`) live inside `<p class="parrafo">` paragraphs.
To guard against parser mis-nesting when proving a subdivision is missing, skipped, or inactive,
faults can quote the official paragraphs as `List (List Char)` and let the Lean kernel verify
directly that the designation is absent or marked repealed/suppressed in the printed words.
-/

namespace EsLaw

/-- `p` begins `l`. -/
noncomputable def leads (p : List Char) : List Char → Bool :=
  List.rec (motive := fun _ => List Char → Bool) (fun _ => true)
    (fun x _ ih l => List.casesOn (motive := fun _ => Bool) l false (fun c cs => x == c && ih cs)) p

/-- `p` occurs as a contiguous sublist of `l`. -/
noncomputable def occurs (p l : List Char) : Bool :=
  List.rec (motive := fun _ => Bool) p.isEmpty (fun c cs ih => leads p (c :: cs) || ih) l

/-- Split a subdivision path `"1/a/2º"` into its character segments `[['1'], ['a'], ['2', 'º']]`. -/
def segsAux : List Char → List Char → List (List Char)
  | [], acc => [acc.reverse]
  | c :: cs, acc => if c = '/' then acc.reverse :: segsAux cs [] else segsAux cs (c :: acc)

def segs (path : String) : List (List Char) :=
  if path == "" then [] else segsAux path.toList []

/-- The last designation segment of a path. -/
def lastSeg (path : String) : List Char := (segs path).getLast?.getD []

/-- `sc` is `p` or an ancestor subdivision of `p` (`""` is the provision itself). -/
def within (sc p : String) : Bool := (segs sc).isPrefixOf (segs p)

def swapCase (c : Char) : Char :=
  if c.isLower then c.toUpper else if c.isUpper then c.toLower else c

/-- `line` prints Spanish designation `d` at the start or enclosed:
e.g. `"1. "`, `"a) "`, `"(a)"`, `"1.º "`, `"1.ª "`. -/
noncomputable def printsDesig (d line : List Char) : Bool :=
  leads (d ++ ['.', ' ']) line ||
  leads (d ++ [')', ' ']) line ||
  leads (d ++ [')']) line ||
  leads (d ++ ['.', 'º']) line ||
  leads (d ++ ['.', 'ª']) line ||
  occurs ('(' :: (d ++ [')'])) line

/-- Looser check for skipped designations (also catches inline `" a) "` or case slips). -/
noncomputable def printsLoose (d line : List Char) : Bool :=
  printsDesig d line ||
  occurs (' ' :: (d ++ [')'])) line ||
  occurs (' ' :: (d ++ ['.', ' '])) line ||
  leads (d.map swapCase ++ [')']) line ||
  occurs ('(' :: (d.map swapCase ++ [')'])) line

/-- `line` explicitly marks a provision or subdivision as repealed, suppressed, or without content
in Spanish BOE drafting style. -/
noncomputable def saysInactive (line : List Char) : Bool :=
  occurs "Derogado".toList line ||
  occurs "derogado".toList line ||
  occurs "Derogada".toList line ||
  occurs "derogada".toList line ||
  occurs "Suprimido".toList line ||
  occurs "suprimido".toList line ||
  occurs "Suprimida".toList line ||
  occurs "suprimida".toList line ||
  occurs "Sin contenido".toList line ||
  occurs "sin contenido".toList line ||
  occurs "inconstitucional".toList line

end EsLaw
