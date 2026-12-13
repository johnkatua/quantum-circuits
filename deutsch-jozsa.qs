// This Deutsch-Jozsa algorithm uses quantum interference so that the measurement identifies whether the tested function is constant or balanced.

operation ConstantOracle(
    input : Qubit,
    output : Qubit
) : Unit {
    // f(x) = 0 for every input.
}

operation BalancedOracle(
    input : Qubit,
    output : Qubit
) : Unit {
    CNOT(input, output);
}

operation DeutschJozsa(
    useBalancedOracle : Bool
) : Result {

    use (input, output) = (Qubit(), Qubit());

    X(output);

    H(input);
    H(output);

    if useBalancedOracle {
        BalancedOracle(input, output);
    } else {
        ConstantOracle(input, output);
    }

    H(input);

    let result = M(input);

    Reset(input);
    Reset(output);

    return result;
}

operation Main() : Unit {
    let constantResult = DeutschJozsa(false);
    Message($"Constant oracle result: {constantResult}");

    let balancedResult = DeutschJozsa(true);
    Message($"Balanced oracle result: {balancedResult}");
}