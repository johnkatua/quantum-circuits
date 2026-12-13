// This program creates a superposition using Hadamard operation, while the CNOT operation entangles the 2 qubits

import Std.Diagnostics.*;

operation Main() : Unit {
    use (q1, q2) = (Qubit(), Qubit());

    H(q1);
    CNOT(q1, q2);

    DumpMachine();

    Reset(q1);
    Reset(q2);
}