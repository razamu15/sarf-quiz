// What a question's answer holds before the student picks or types anything.

extension Submission {
    /// Nothing picked or typed yet, in the mode of `response`.
    ///
    ///     choice   .choice(picked: [])
    ///     typed    .typed(text: "")        the answer field, empty
    ///     parse    .parse(picked: [:])     every row blank
    ///
    /// Used by: QuizRun, as each question comes on screen (its two starts, advance()).
    init(blankFor response: Response) {
        switch response {
        case .choice: self = .choice(picked: [])
        case .typed:  self = .typed(text: "")
        case .parse:  self = .parse(picked: [:])
        }
    }
}
