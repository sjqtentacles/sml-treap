(* support.sml -- shared helpers for the sml-treap tests.

   The treap is keyed on ints with priorities from a seeded SplitMix64, so the
   structure is fully deterministic: every assertion is an exact integer / list
   / string / bool comparison (no floating point anywhere). *)

structure Support =
struct
  structure T = IntTreap

  (* A fixed seed used across the suite so structures are reproducible. *)
  val seed : Word64.word = 0wx9E3779B97F4A7C15

  (* Build an int-keyed treap whose values mirror the keys. *)
  fun ofKeys s ks = T.fromList s (map (fn k => (k, k)) ks)

  (* Height, read off the parenthesis nesting of the fingerprint. *)
  fun height t =
    let
      fun step (#"(", (d, m)) = (d + 1, Int.max (m, d + 1))
        | step (#")", (d, m)) = (d - 1, m)
        | step (_, acc) = acc
    in #2 (CharVector.foldl step (0, 0) (T.fingerprint t)) end

  (* Number of distinct priorities ("(key:priority" tokens) in a treap. *)
  fun distinctPrios t =
    let
      fun prio tok =
        case String.fields (fn c => c = #":") tok of
            [_, p] => SOME p
          | _ => NONE
      val ps = List.mapPartial prio (String.tokens (fn c => c = #" ") (T.fingerprint t))
      fun add (p, seen) = if List.exists (fn q => q = p) seen then seen else p :: seen
    in List.length (List.foldl add [] ps) end

  fun checkIntList name (e, a) = Harness.checkIntList name (e, a)
end
