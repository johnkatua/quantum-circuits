// This program creates a quantum random number generator
operation Main() : Unit {
    use q = Qubit();

    H(q);

    let randomBit = M(q);

    Message($"Random bit: {randomBit}");

    Reset(q);
}