/// The 4 answers a student can give after seeing the answer of a review card.
/// French labels live in the presentation layer (« À revoir », « Difficile », « Bien », « Facile »).
enum Grade { again, hard, good, easy }

/// True for the two grades that mean "this recall was difficult".
bool isDifficult(Grade grade) => grade == Grade.again || grade == Grade.hard;
