// The book's other tables, by the id each has in other-tables.json.

/// A table the lookup asks for. These answer no mix-up of two values: a word that
/// is two things at once, the Gender, Person and Number rows, and the question
/// types that are not a parse card. What each is for is its `when` in the JSON.
///
/// Used by: TipBook.table(_:); the book's check, which wants each of these and no other.
enum TipTable: String, CaseIterable, Decodable, Sendable {
    case pronounTwoTenses, pronounWrittenTheSame
    case formIAndIVWrittenTheSame, formIIIAndIVWrittenTheSame
    case voiceTwoTenses, voiceWrittenTheSame, voiceOfAnAmr
    case tenseMadiAndAmrAlike, tenseMadiAndMudariAlike
    case irabTwoTenses, irabMarfuAndMabniAlike, irabMarfuAndDroppedNunAlike, irabPastAndCommandMabni, irabSeveralRight
    case genderTwoTenses, genderBothRight
    case genderItWasMasculine = "genderItWas.masculine", genderItWasFeminine = "genderItWas.feminine"
    case personTwoTenses
    case personItWasFirst = "personItWas.first", personItWasSecond = "personItWas.second"
    case personItWasThird = "personItWas.third"
    case numberTwoTenses, numberSingularAndPluralAlike
    case numberItWasSingular = "numberItWas.singular", numberItWasDual = "numberItWas.dual"
    case numberItWasPlural = "numberItWas.plural"
    case formOfIsmFail, formOfIsmMaful, formOfMasdar
    case participlesMixedUp, masdarAndParticipleMixedUp
    case ismZarfAndIsmFailMixedUp, ismZarfAndIsmMafulMixedUp, ismZarfAndMasdarMixedUp, ismZarfAndIsmAlaMixedUp
    case ismAlaAndAnotherMixedUp
    case endingInMadi, endingInMarfu, endingInMansub, endingInMajzum, endingInAmr
    case vowelsInMadiMaruf, vowelsInMadiMajhul, vowelsInMudariMaruf, vowelsInMudariMajhul, vowelsInAmr
    case lettersByForm
    case fromMeaningWillNot, fromMeaningDidNot, fromMeaningCommand, fromMeaningPastOrPresent
}
