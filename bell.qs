// This program demonstrates a simulated Bell state by creating a superposition using Hadamard operation, while the CNOT operation entangles the 2 qubits

import Std.Diagnostics.*;

operation Main() : Unit {
    use (q1, q2) = (Qubit(), Qubit());

    H(q1);
    CNOT(q1, q2);

    let result1 = M(q1);
    let result2 = M(q2);

    Message($"q1: {result1}");
    Message($"q2: {result2}");

    Reset(q1);
    Reset(q2);
}