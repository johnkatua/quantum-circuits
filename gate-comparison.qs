// This program performs the same logical operation using different gate sequences
/// # Steps
/// Repeat the steps in resource utilization program for the DirectX gate sequence
/// Record the resource-estimation results, including:
/// Physical qubits: Runtime: rQOPS: T factory fraction:
/// Replace Main with:

/// operation Main() : Unit {
///     DecomposedX();
/// }
/// Repeat the steps in resource utilization program for the DecomposedX gate sequence
/// Record the resource-estimation results, including:
/// Compare the two sets of recorded results.

operation DirectX() : Unit {
    use q = Qubit();

    X(q);

    let result = M(q);

    Reset(q);
}

operation DecomposedX() : Unit {
    use q = Qubit();

    H(q);
    Z(q);
    H(q);

    let result = M(q);

    Reset(q);
}

operation Main() : Unit {
    DirectX();
} 