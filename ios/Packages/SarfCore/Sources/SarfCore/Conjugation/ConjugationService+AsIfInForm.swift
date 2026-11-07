// A derived noun as a form's pattern makes it from a root, whether or not the root is used in that form.

extension ConjugationService {
    /// The derived noun this root would have in a form. In a form the root is
    /// used in, it is the root's own noun. In any other, it is the noun the
    /// form's pattern makes from the root's letters, as if the verb took an
    /// object.
    ///
    ///     كتب, Form V, ismFail     →  مُتَكَتِّب   كتب is not used in Form V
    ///     خرج, Form III, ismMaful  →  مُخَارَج    nor is خرج in Form III
    ///     خرج, Form V, ismMaful    →  nil        its own Form V takes no object
    ///
    /// A Form I maṣdar is recorded per root, so a root with no Form I has none.
    /// Nil wherever `derivedNoun` is nil for the made-up form too: no engine,
    /// or Form VIII's assimilating tāʾ.
    ///
    /// ACCEPTED TRADE-OFF: a verb type still read from the corpus has nouns only
    /// for the forms its roots are used in, so a form they aren't used in is nil
    /// until that type's engine is on.
    ///
    /// Used by: the which-form question, which offers a wrong form only when it
    /// writes a different word.
    public func derivedNoun(_ root: Root, asIfInForm form: VerbForm, type: DerivedNounType) -> String? {
        guard root.forms[form] == nil else { return derivedNoun(root, form: form, type: type) }
        return derivedNoun(Self.root(root, asIfInForm: form), form: form, type: type)
    }

    // CHOICE: the made-up form takes an object, so it has an ism mafʿūl, and has
    // no bāb, because no derived noun's pattern needs one.
    /// The root with an entry made up for a form it isn't used in: one that takes
    /// an object, with no bāb, no maṣdar and no meaning. Its own forms are kept
    /// as they are.
    ///
    ///     خرج (I, II, IV, V, X)  as if in Form III  →  خرج (I, II, III, IV, V, X)
    ///
    /// Used by: derivedNoun(_:asIfInForm:type:), its tests (the made-up form's
    /// facts, and the stop on a form the root is used in).
    static func root(_ root: Root, asIfInForm form: VerbForm) -> Root {
        precondition(root.forms[form] == nil, "\(root.key) is used in Form \(form.rawValue); ask for its own noun")
        var forms = root.forms
        // ACCEPTED TRADE-OFF: RootForm needs a gloss and the made-up form has no
        // meaning, so its gloss is "". Only derivedNoun reads this root, and no
        // noun reads a gloss; a caller that shows meanings must not be handed it.
        forms[form] = RootForm(bab: nil, isTransitive: true, masdar: nil, faaDrops: nil, gloss: "", english: nil)
        return Root(radicals: root.radicals, verbType: root.verbType, forms: forms)
    }
}
