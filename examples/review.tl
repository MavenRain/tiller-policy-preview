-- Each position is a claimed status. The observations are actual process outcomes.
def Disposition : Type := quot (cell {clean, findings, incomplete}) by Tags
def passed : Disposition := make Disposition clean
def found : Disposition := make Disposition findings
def held : Disposition := make Disposition incomplete
def Responses : Type := quot (cocell {onClean : Disposition, onFindings : Disposition, onIncomplete : Disposition, onUnexpected : Disposition}) by Depth 1
def responses : Disposition -> Disposition -> Disposition -> Disposition -> Responses := fun (a : Disposition) => fun (b : Disposition) => fun (c : Disposition) => fun (d : Disposition) => pack Responses {onClean => a, onFindings => b, onIncomplete => c, onUnexpected => d}
def paused : Responses := responses held held held held
def emptyOK : Responses := responses passed held held held
def issuesOK : Responses := responses held found held held
def Situation : Type := quot (cell {settledEmpty, settledKept, pendingEmpty, pendingKept}) by Tags
def Evidence : Type := quot (cell {oneWindow, lastCall, twoWindows, explicitGap, unchecked, noWindows, zeroCalls, tooMany, wrongLimit, wrongSchema, noQuote, pastEnd, badOffset, noReason, wrongRaw, wrongKept}) by Tags
def Admissible : Type := quot (cell {sufficient, insufficient}) by Tags
def enough : Admissible := make Admissible sufficient
def missing : Admissible := make Admissible insufficient
def coverage : Evidence -> Admissible := fold Evidence Admissible {oneWindow => enough, lastCall => enough, twoWindows => enough, explicitGap => missing, unchecked => missing, noWindows => missing, zeroCalls => missing, tooMany => missing, wrongLimit => missing, wrongSchema => missing, noQuote => missing, pastEnd => missing, badOffset => missing, noReason => missing, wrongRaw => missing, wrongKept => missing}
def Gate : Type := quot (cocell {at : Admissible -> Disposition}) by Depth 1
def clearGate : Gate := pack Gate {at => fold Admissible Disposition {sufficient => passed, insufficient => held}}
def findingsGate : Gate := pack Gate {at => fold Admissible Disposition {sufficient => found, insufficient => held}}
def holdGate : Gate := pack Gate {at => fold Admissible Disposition {sufficient => held, insufficient => held}}
def gates : Situation -> Gate := fold Situation Gate {settledEmpty => clearGate, settledKept => findingsGate, pendingEmpty => holdGate, pendingKept => holdGate}
def classify : Disposition -> Responses := fold Disposition Responses {clean => emptyOK, findings => issuesOK, incomplete => paused}
def judge : Evidence -> Situation -> Responses := fun (e : Evidence) => fun (s : Situation) => classify ((observe Gate {at}) (gates s) (coverage e))
def test liveWindow : Path (Situation -> Responses) (judge (make Evidence oneWindow)) (fold Situation Responses {settledEmpty => emptyOK, settledKept => issuesOK, pendingEmpty => paused, pendingKept => paused}) := refl
def test honorLimit : Path (Situation -> Responses) (judge (make Evidence lastCall)) (judge (make Evidence oneWindow)) := refl
def test overLimit : Path (Situation -> Responses) (judge (make Evidence tooMany)) (fold Situation Responses {settledEmpty => paused, settledKept => paused, pendingEmpty => paused, pendingKept => paused}) := refl
def contract pendingCannotClear : (e : Evidence) -> Path Responses (judge e (make Situation pendingEmpty)) paused := fun (e : Evidence) => refl
def contract pendingCannotDiscard : (e : Evidence) -> Path Responses (judge e (make Situation pendingKept)) paused := fun (e : Evidence) => refl
