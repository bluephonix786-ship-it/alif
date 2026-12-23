/-
Classical arguments for Allah as Creator, written so a computer can check the reasoning.

What the check shows: each conclusion follows from the premises stated above it.
What it does not show: that the premises are true. That is a matter of reason, evidence and faith.
Scripture is not quoted here or treated as something to be tested.
Every premise is an explicit hypothesis. It has no gaps (`sorry`) and uses only Lean's standard logic.
-/
namespace Creator

/-- Burhan al-Siddiqin, the Proof of the Truthful, after Ibn Sina (Avicenna).
A contingent thing might not have existed. `Explains a b` means a is why b exists. -/
theorem necessary_being_exists {Being : Type} (Contingent : Being → Prop)
    (ExplainsAllContingent : Being → Prop)
    -- Premise 1: something contingent exists.
    (somethingContingent : ∃ x, Contingent x)
    -- Premise 2: if contingent things exist, something explains all of them together.
    (explained : (∃ x, Contingent x) → ∃ g, ExplainsAllContingent g)
    -- Premise 3: what explains all contingent things is not itself one of them.
    (notItself : ∀ g, ExplainsAllContingent g → ¬ Contingent g) :
    ∃ g, ExplainsAllContingent g ∧ ¬ Contingent g := by
  obtain ⟨g, hg⟩ := explained somethingContingent
  exact ⟨g, hg, notItself g hg⟩

/-- The kalam argument, after al-Ghazali. -/
theorem universe_has_cause {Thing : Type} (Began : Thing → Prop) (Causes : Thing → Thing → Prop)
    (cosmos : Thing)
    -- Premise 1: whatever begins to exist has a cause other than itself.
    (cause : ∀ x, Began x → ∃ c, Causes c x ∧ c ≠ x)
    -- Premise 2: the universe began to exist.
    (began : Began cosmos) :
    ∃ c, Causes c cosmos ∧ c ≠ cosmos :=
  cause cosmos began

/-- The Creator of time does not depend on time. -/
theorem creator_of_time_is_independent_of_time {Thing : Type}
    (DependsOn Creates : Thing → Thing → Prop) (creator time : Thing)
    -- Premise 1: nothing depends on what it creates.
    (order : ∀ a b, Creates a b → ¬ DependsOn a b)
    -- Premise 2: the Creator created time.
    (createdTime : Creates creator time) :
    ¬ DependsOn creator time :=
  order creator time createdTime

/-- Burhan al-Tamanu, the argument from mutual hindrance, for the oneness of Allah (tawhid).
`Will a p` means a wills p. -/
theorem at_most_one_almighty {Being : Type} (Almighty : Being → Prop) (Will : Being → Prop → Prop)
    -- Premise 1: whatever an almighty being wills comes to be.
    (power : ∀ a, Almighty a → ∀ p, Will a p → p)
    -- Premise 2: two distinct almighty beings could disagree about something.
    (couldDisagree : ∀ a b, Almighty a → Almighty b → a ≠ b → ∃ p : Prop, Will a p ∧ Will b (¬ p)) :
    ∀ a b, Almighty a → Almighty b → a = b := by
  intro a b ha hb
  apply Classical.byContradiction
  intro hne
  obtain ⟨p, hap, hbp⟩ := couldDisagree a b ha hb hne
  exact power b hb _ hbp (power a ha p hap)

/-- An endless chain of borrowed existence never starts: if every being only has existence by
receiving it at an earlier step, nothing exists. -/
theorem no_first_giver_no_existence {Being : Type} (ExistsAt : Being → Nat → Prop)
    -- Premise: whatever exists at a step received existence from something at an earlier step.
    (borrowed : ∀ x n, ExistsAt x n → ∃ y m, m < n ∧ ExistsAt y m) :
    ∀ x n, ¬ ExistsAt x n := by
  intro x n
  induction n using Nat.strongRecOn generalizing x with
  | ind n ih =>
    intro h
    obtain ⟨y, m, hm, hy⟩ := borrowed x n h
    exact ih m hm y hy

/-! ## Starting from Allah as the Creator

Two starting points are shared by the theorems below:
* `createdAll`: Allah created everything other than Himself.
* `order`: nothing depends on what it creates. -/

section FromTheCreator
variable {Being : Type} (Creates DependsOn : Being → Being → Prop) (Allah : Being)

/-- Allah is independent of everything else: time, space, matter and the laws of nature. -/
theorem allah_depends_on_nothing_else
    (createdAll : ∀ x, x ≠ Allah → Creates Allah x)
    (order : ∀ a b, Creates a b → ¬ DependsOn a b) :
    ∀ x, x ≠ Allah → ¬ DependsOn Allah x :=
  fun x hx => order Allah x (createdAll x hx)

/-- In particular, Allah is independent of both time and space. -/
theorem allah_is_independent_of_time_and_space (time space : Being)
    (timeIsOther : time ≠ Allah) (spaceIsOther : space ≠ Allah)
    (createdAll : ∀ x, x ≠ Allah → Creates Allah x)
    (order : ∀ a b, Creates a b → ¬ DependsOn a b) :
    ¬ DependsOn Allah time ∧ ¬ DependsOn Allah space :=
  ⟨order _ _ (createdAll time timeIsOther), order _ _ (createdAll space spaceIsOther)⟩

/-- Allah is uncreated. Extra premises: nothing creates itself, and what is created depends on
its creator. -/
theorem allah_is_uncreated
    (createdAll : ∀ x, x ≠ Allah → Creates Allah x)
    (order : ∀ a b, Creates a b → ¬ DependsOn a b)
    (created_depends : ∀ a b, Creates a b → DependsOn b a)
    (notSelfCreated : ∀ x, ¬ Creates x x) :
    ∀ x, ¬ Creates x Allah := by
  intro x hx
  by_cases h : x = Allah
  · exact notSelfCreated Allah (h ▸ hx)
  · exact order Allah x (createdAll x h) (created_depends x Allah hx)

/-- Only Allah is uncreated: anything uncreated is Allah. -/
theorem only_allah_is_uncreated
    (createdAll : ∀ x, x ≠ Allah → Creates Allah x) :
    ∀ x, (∀ y, ¬ Creates y x) → x = Allah := by
  intro x hx
  apply Classical.byContradiction
  intro h
  exact hx Allah (createdAll x h)

/-- Everything else depends on Allah. -/
theorem everything_else_depends_on_allah
    (createdAll : ∀ x, x ≠ Allah → Creates Allah x)
    (created_depends : ∀ a b, Creates a b → DependsOn b a) :
    ∀ x, x ≠ Allah → DependsOn x Allah :=
  fun x hx => created_depends Allah x (createdAll x hx)

end FromTheCreator

end Creator

#print axioms Creator.necessary_being_exists
#print axioms Creator.universe_has_cause
#print axioms Creator.creator_of_time_is_independent_of_time
#print axioms Creator.at_most_one_almighty
#print axioms Creator.no_first_giver_no_existence
#print axioms Creator.allah_depends_on_nothing_else
#print axioms Creator.allah_is_independent_of_time_and_space
#print axioms Creator.allah_is_uncreated
#print axioms Creator.only_allah_is_uncreated
#print axioms Creator.everything_else_depends_on_allah
