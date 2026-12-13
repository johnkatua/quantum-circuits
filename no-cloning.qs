// This program demonstrates the no-cloning theorem: 
// CNOT copies a basis state, but applied to a superposition it entangles the source and target into a Bell state instead of making an independent copy
import Std.Diagnostics.*;

operation Main() : Unit {
    use (source, target) = (Qubit(), Qubit());

    H(source);

    Message("State before CNOT:");
    DumpMachine();

    CNOT(source, target);

    Message("State after CNOT:");
    DumpMachine();

    Reset(source);
    Reset(target);
}