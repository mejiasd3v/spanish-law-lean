import Lean
open Lean Elab Term

/-!
# Quoted Spanish text as character lists

`chars! "Artículo 1."` and `lines! ["1. España...", "2. La soberanía..."]` elaborate string literals
directly into `List Char` terms at elaboration time so the Lean kernel does not have to decode UTF-8
bytes (including Spanish accented characters `á, é, í, ó, ú, ñ, º, ª, «, »`) during `decide +kernel`.
-/

namespace EsLaw

/-- Build the `List Char` expression `[Char.ofNat n₁, ...]` for a string literal. -/
def charsExpr (s : String) : Expr :=
  s.toList.foldr
    (fun c acc =>
      mkApp3 (mkConst ``List.cons [Level.zero]) (mkConst ``Char)
        (mkApp (mkConst ``Char.ofNat) (mkRawNatLit c.toNat)) acc)
    (mkApp (mkConst ``List.nil [Level.zero]) (mkConst ``Char))

/-- `chars! "texto"`: the list of characters of the string literal. -/
syntax (name := charsLit) "chars! " str : term

@[term_elab charsLit] def elabChars : TermElab := fun stx _ => do
  match stx with
  | `(chars! $s:str) => return charsExpr s.getString
  | _ => throwUnsupportedSyntax

/-- `lines! ["párrafo 1", "párrafo 2"]`: list of character lists for each string literal. -/
syntax (name := linesLit) "lines! " "[" str,* "]" : term

@[term_elab linesLit] def elabLines : TermElab := fun stx _ => do
  match stx with
  | `(lines! [$ss:str,*]) =>
    let lc := mkApp (mkConst ``List [Level.zero]) (mkConst ``Char)
    return ss.getElems.foldr
      (fun s acc => mkApp3 (mkConst ``List.cons [Level.zero]) lc (charsExpr s.getString) acc)
      (mkApp (mkConst ``List.nil [Level.zero]) lc)
  | _ => throwUnsupportedSyntax

end EsLaw
