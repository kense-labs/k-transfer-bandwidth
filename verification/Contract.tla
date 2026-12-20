---- MODULE Contract ----
\* sync: 7e4120b2323f774450541644e4a7f6f07a43fb29
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@7e4120b
\* anchor accepted: verification/model.k:5@7e4120b
\* anchor post: verification/model.k:5@7e4120b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,9,10,11,13,17,18,21,22,23,25,26,27,29,30,31,33,34,35}
Observed == {5,9,10,11,13,17,18,21,22,23,25,26,27,29,30,31,33,34,35}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@7e4120b
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
