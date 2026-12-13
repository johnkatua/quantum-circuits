# Quantum Circuits in Q#

A set of small, self-contained Q# programs covering the core ideas of quantum computing: superposition, entanglement, measurement, the no-cloning theorem, quantum interference, and resource estimation for fault-tolerant hardware.

Each file is one standalone program with its own `Main` entry point. Each one focuses on a single concept.

## Programs

| File | Concept | Gates | What it shows |
| --- | --- | --- | --- |
| [`bell.qs`](bell.qs) | Entanglement | `H`, `CNOT`, `M` | Prepares the Bell state (\|00⟩ + \|11⟩)/√2 and measures both qubits |
| [`qrng.qs`](qrng.qs) | Superposition and measurement | `H`, `M` | A one-bit quantum random number generator |
| [`no-cloning.qs`](no-cloning.qs) | No-cloning theorem | `H`, `CNOT` | CNOT entangles a superposition instead of copying it |
| [`deutsch-jozsa.qs`](deutsch-jozsa.qs) | Interference and phase kickback | `X`, `H`, `CNOT`, `M` | Tells a constant oracle from a balanced one with a single query |
| [`resources.qs`](resources.qs) | Resource estimation | `H`, `T`, `CNOT` | Estimates the physical cost of a small circuit on fault-tolerant hardware |
| [`gate-comparison.qs`](gate-comparison.qs) | Circuit equivalence and cost | `X` vs. `H`-`Z`-`H` | Compares resource estimates for two equivalent ways of applying X |

## Getting started

### Prerequisites

- [Visual Studio Code](https://code.visualstudio.com/)
- The [Azure Quantum Development Kit (QDK)](https://marketplace.visualstudio.com/items?itemName=quantum.qsharp-lang-vscode) extension

You don't need a local .NET install or a project file. The QDK extension runs `.qs` files directly with its built-in simulator.

### Running a program

1. Open this folder in VS Code.
2. Open any `.qs` file.
3. Click **Run** above the `Main` operation, or press `Ctrl+F5`.

Output appears in the **Debug Console**. The CodeLens above `Main` also offers **Histogram** (run many shots and plot the distribution), **Circuit** (draw the circuit) and **Estimate** (run the resource estimator).

### Running from Python (optional)

```bash
pip install qsharp
```

```python
import qsharp

qsharp.eval(open("bell.qs").read())
results = qsharp.run("Main()", shots=100)
```

## Walkthrough

### Bell state: `bell.qs`

A Hadamard on `q1` gives the superposition (|0⟩ + |1⟩)/√2. A CNOT controlled on `q1` then flips `q2` only in the |1⟩ branch:

```
|00⟩ --H⊗I--> (|00⟩ + |10⟩)/√2 --CNOT--> (|00⟩ + |11⟩)/√2
```

Each measurement on its own is a fair coin flip, but the two results always agree: either `Zero, Zero` or `One, One`. Run it with **Histogram** to see both outcomes appear about 50% of the time each, with `01` and `10` never appearing.

### Quantum random number generator: `qrng.qs`

The smallest useful quantum program. `H` puts a qubit into an equal superposition, and measuring it gives `Zero` or `One` with probability ½ each. The randomness comes from the Born rule, not from a pseudo-random seed. To build an n-bit random integer, repeat this n times and combine the bits.

### No-cloning theorem: `no-cloning.qs`

No unitary can copy an arbitrary unknown quantum state. CNOT does copy basis states (|0⟩|0⟩ → |0⟩|0⟩ and |1⟩|0⟩ → |1⟩|1⟩), so it looks like a copier. The program applies it to |+⟩ and prints the state with `DumpMachine()` before and after:

| | State | Interpretation |
| --- | --- | --- |
| Before CNOT | (\|00⟩ + \|10⟩)/√2 = \|+⟩\|0⟩ | Product state |
| After CNOT | (\|00⟩ + \|11⟩)/√2 | Entangled Bell state |
| A true clone would be | \|+⟩\|+⟩ = (\|00⟩ + \|01⟩ + \|10⟩ + \|11⟩)/2 | Product state, never produced |

The result is entangled, not two independent copies. This is the no-cloning theorem in action. It also explains why quantum error correction has to spread information across entangled qubits instead of keeping backup copies.

### Deutsch-Jozsa: `deutsch-jozsa.qs`

Given a black-box function f: {0,1} → {0,1}, decide whether it is **constant** (same output for every input) or **balanced** (outputs 0 for half the inputs and 1 for the other half). A classical computer needs two queries. A quantum computer needs one.

The algorithm:

1. Prepare the output qubit in |−⟩ with `X` then `H`.
2. Put the input qubit into |+⟩ with `H`.
3. Query the oracle once. Because the output qubit is in |−⟩, the oracle's effect shows up as a phase on the input: (−1)^f(x)|x⟩. This is **phase kickback**.
4. Apply `H` to the input again so the phases interfere.
5. Measure the input.

| Oracle | Implementation | Expected result |
| --- | --- | --- |
| Constant, f(x) = 0 | Identity (no gates) | `Zero` |
| Balanced, f(x) = x | `CNOT(input, output)` | `One` |

The result is deterministic: interference cancels the wrong answer completely. This one-input-bit case is Deutsch's original algorithm. The general Deutsch-Jozsa algorithm extends it to n input qubits, still with one query, where a classical algorithm needs 2^(n−1) + 1 queries in the worst case.

### Resource estimation: `resources.qs`

Simulators tell you what a circuit computes. The resource estimator tells you what it would cost to run on real fault-tolerant hardware once error correction is included.

The circuit is deliberately small: `H`, `T`, `CNOT`. The `T` gate is the interesting part. In surface-code architectures, Clifford gates (`H`, `S`, `CNOT`, Paulis) are relatively cheap, but non-Clifford gates like `T` need **magic state distillation**, which is done in dedicated *T factories* that often take up most of the physical qubits.

To run the estimate:

1. Click **Estimate** above `Main`.
2. Select the qubit parameters `qubit_gate_ns_e3`, a gate-based model with nanosecond gate times and a 10⁻³ physical error rate.
3. Keep the default error budget of `0.001`.

From Python:

```python
import qsharp

qsharp.eval(open("resources.qs").read())
result = qsharp.estimate(
    "Main()",
    params={"qubitParams": {"name": "qubit_gate_ns_e3"}, "errorBudget": 0.001},
)
result
```

Key metrics to look at:

- **Physical qubits**: the total footprint, including the T factories.
- **Runtime**: wall-clock time to run the algorithm once.
- **rQOPS**: reliable quantum operations per second.
- **T factory fraction**: the share of physical qubits spent producing magic states.

### Gate comparison: `gate-comparison.qs`

Two operations that compute exactly the same thing:

- `DirectX` applies `X` directly.
- `DecomposedX` applies `H`, `Z`, `H`. Since HZH = X, this is the same unitary written as three gates.

Both flip |0⟩ to |1⟩ and always measure `One`. Running the resource estimator on each shows how circuit structure, not just function, drives cost:

1. Estimate with `Main` calling `DirectX()` and note the physical qubits, runtime, rQOPS and T factory fraction.
2. Change `Main` to call `DecomposedX()` and estimate again.
3. Compare the two sets of results.

Neither version uses a `T` gate, so neither needs magic states. Any difference comes from circuit depth and how the operations map onto the error-corrected logical layer. In real workloads, compilers rewrite gate sequences to reduce exactly these costs, and the expensive gates (`T`, arbitrary rotations) matter most.

## Concepts at a glance

| Concept | Where it appears |
| --- | --- |
| Superposition | `qrng.qs`, all programs that use `H` |
| Entanglement | `bell.qs`, `no-cloning.qs` |
| Measurement and the Born rule | `qrng.qs`, `bell.qs` |
| No-cloning theorem | `no-cloning.qs` |
| Phase kickback and interference | `deutsch-jozsa.qs` |
| Oracles | `deutsch-jozsa.qs` |
| Clifford vs. non-Clifford gates | `resources.qs`, `gate-comparison.qs` |
| Fault-tolerant resource estimation | `resources.qs`, `gate-comparison.qs` |

## Q# conventions used here

- **Qubits are released in |0⟩.** Every program calls `Reset` on its qubits before they go out of scope, as Q# requires.
- **`use` allocates qubits** in the |0⟩ state for the enclosing block, including tuple allocation such as `use (q1, q2) = (Qubit(), Qubit());`.
- **`DumpMachine()`** (from `Std.Diagnostics`) prints the full simulator state vector. It's a debugging tool that real hardware can't provide.
- **`M`** measures in the computational (Z) basis and returns a `Result` (`Zero` or `One`).

## Suggested next steps

- Extend `qrng.qs` to generate an n-bit integer in a range.
- Generalize `deutsch-jozsa.qs` to n input qubits with multi-qubit oracles.
- Add quantum teleportation, which uses the Bell pair from `bell.qs` as a resource.
- Add the Bernstein-Vazirani algorithm and Grover's search.
- Compare `resources.qs` across qubit models such as `qubit_maj_ns_e4` and `qubit_gate_us_e3`.

## References

- [Azure Quantum documentation: Q#](https://learn.microsoft.com/azure/quantum/qsharp-overview)
- [Azure Quantum Resource Estimator](https://learn.microsoft.com/azure/quantum/intro-to-resource-estimation)
- Nielsen & Chuang, *Quantum Computation and Quantum Information*
- Wootters & Zurek, "A single quantum cannot be cloned", *Nature* 299 (1982)
- Deutsch & Jozsa, "Rapid solution of problems by quantum computation", *Proc. R. Soc. Lond. A* 439 (1992)
