// This programs estimates the resources for executing the circuit on a fault-tolerant quantum system.
/// # Steps
/// Select Estimate above the Main operation.
/// When prompted to select the qubit parameters, select: qubit_gate_ns_e3
/// Press Enter to continue.
/// When prompted for an error budget, leave the default value: 0.001
/// Press Enter.

operation Main() : Unit {
    use (q1, q2) = (Qubit(), Qubit());

    H(q1);
    T(q1);
    CNOT(q1, q2);

    Reset(q1);
    Reset(q2);
}