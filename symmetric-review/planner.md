# Planner instructions

## Estimate the feature before changing code

Before the first production or test edit, the planner obtains and records a size estimate for the whole feature. Give an older language model only the owner's plain description of what the feature must do. In the existing plan or review thread, save that description, the model used and its estimates for production lines, test lines and test count. If the estimator is unavailable, surface the missing baseline before implementation. If review begins after edits have started, label any later estimate as retrospective.

## Answer a finding

Answer the reviewer in the same thread. Agree, qualify or dispute, with the strongest evidence and what is still assumed, and distinguish a proposed change from one already made.

Price every constraint an answer adds, and send the four facts with it, together with the milder responses passed over and why each falls short. An answer that removes a constraint names what still covers the harm.

**The planner answers in the thread** and gives the owner one sentence, such as "I sent the reviewer the timing trace for the long swing." A direct request from the owner for the planner's reasoning gets a direct answer.

When the reviewer identifies a large unexplained size gap, work out what a smaller implementation could keep and remove. Try the refactor or replacement against the same owner-visible behavior and observed failures, and share the evidence with the reviewer.
