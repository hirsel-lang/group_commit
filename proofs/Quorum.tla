---- MODULE Quorum ----
EXTENDS Naturals, Sequences, FiniteSets, Observed
VARIABLES ready, released, decision, input, cursor
Members == 0..1
\* Ready, refusal and release are separate messages. Delivery may repeat.
Inputs(t) ==
    LET vote == <<"yes", t[1]>>
        ack == <<"ack", t[3]>>
    IN <<vote, vote, <<IF t[2] = 1 THEN "no" ELSE "yes", 1-t[1]>>,
         ack, ack, <<"ack",1-t[3]>> >>
Schedules == Members \X Members \X Members
Prefix(t) == <<t[1],t[2],t[3]>>
Init == /\ \E s \in Schedules: input = CHOOSE t \in Traces: Prefix(t) = s
        /\ cursor = 0 /\ decision = 0
        /\ ready = {} /\ released = {}
Next == /\ cursor < 6
        /\ cursor' = cursor + 1
        /\ UNCHANGED input
        /\ LET e == Inputs(input)[cursor']
           IN /\ ready' = IF e[1] = "yes" THEN ready \cup {e[2]} ELSE ready
              /\ decision' = IF decision # 0 THEN decision
                             ELSE IF e[1] = "no" THEN 2
                             ELSE IF ready' = Members THEN 1 ELSE 0
              /\ released' = IF e[1] = "ack" /\ decision # 0 THEN released \cup {e[2]} ELSE released
Bit(b) == IF b THEN 1 ELSE 0
Output == <<1+Bit(decision = 1), Bit(decision = 1), Bit(decision = 2), Bit(released = Members)>>
Complete == /\ {Prefix(t) : t \in Traces} = Schedules
            /\ Cardinality(Traces) = Cardinality(Schedules)
Agreement == IF cursor = 0 THEN Len(input[4]) = 6 ELSE Output = input[4][cursor]
Fenced == /\ (decision = 1 => ready = Members)
          /\ (released = Members => decision # 0 /\ cursor = 6)
====
