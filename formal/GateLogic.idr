module GateLogic

%default total

-- Mirrors qreg_engine.py::_classify_gate threshold and precedence rules.
-- Scope 2 is not a classification input in the Python engine.
-- This formal model proves only Boolean decision-tree properties.
-- Floating-point equivalence (including NaN/infinity) remains unproven.

public export
data GateState = GREEN | YELLOW | BLACK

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

-- Constructive branch proofs, without believe_me or postulates.
public export
blackPriority : (yellow : Bool) -> classifyFlags True yellow = BLACK
blackPriority _ = Refl

public export
yellowPriority : classifyFlags False True = YELLOW
yellowPriority = Refl

public export
greenWhenNoFlags : classifyFlags False False = GREEN
greenWhenNoFlags = Refl
