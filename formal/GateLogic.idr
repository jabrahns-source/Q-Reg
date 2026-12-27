module GateLogic

%default total

-- The authoritative policy is qreg_engine.py::_classify_gate.
-- Scope 2 does not affect the gate; it is used only in an explanatory note.
-- Double comparison semantics, NaN, and infinity are NOT formally verified here.

public export
data GateState = GREEN | YELLOW | BLACK

public export
Eq GateState where
  GREEN == GREEN = True
  YELLOW == YELLOW = True
  BLACK == BLACK = True
  _ == _ = False

public export
classifyFlags : (black, yellow : Bool) -> GateState
classifyFlags True _ = BLACK
classifyFlags False True = YELLOW
classifyFlags False False = GREEN

public export
classifyGate : (scope1, scope2, rtm : Double) -> GateState
classifyGate scope1 scope2 rtm =
  classifyFlags (scope1 >= 250000.0 || rtm >= 0.50)
                (scope1 >= 50000.0 || rtm >= 0.35)

-- These proofs establish priority and exhaustiveness of the *Boolean flag*
-- decision tree. They do not establish correctness of floating comparisons.
public export
blackPriority : (yellow : Bool) -> classifyFlags True yellow = BLACK
blackPriority _ = Refl

public export
yellowPriority : classifyFlags False True = YELLOW
yellowPriority = Refl

public export
greenWhenNoFlags : classifyFlags False False = GREEN
greenWhenNoFlags = Refl

public export
flagExhaustive : (black, yellow : Bool) ->
                 (classifyFlags black yellow = GREEN,
                  classifyFlags black yellow = YELLOW,
                  classifyFlags black yellow = BLACK) -> Void
flagExhaustive True _ (Refl, _, _) impossible
flagExhaustive False True (_, Refl, _) impossible
flagExhaustive False False (_, _, Refl) impossible
