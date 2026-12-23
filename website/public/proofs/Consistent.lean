/- The starting points do not contradict each other: a small model satisfies all of them.
   `true` stands for the Creator and `false` for a created thing. -/
example : ∃ (Creates DependsOn : Bool → Bool → Prop),
    (∀ x, x ≠ true → Creates true x) ∧ (∀ a b, Creates a b → ¬ DependsOn a b) ∧
    (∀ a b, Creates a b → DependsOn b a) ∧ (∀ x, ¬ Creates x x) :=
  ⟨fun a b => a = true ∧ b = false, fun a b => a = false ∧ b = true, by decide, by decide, by decide, by decide⟩
