# Glossary: French ↔ English

Terms in the order of the French alphabet. The chapter where each term first appears is in brackets.

| Français | English | Meaning |
|---|---|---|
| affectation (simple) | (simple) assignment | `Y <= expression;` (ch. 2) |
| affectation conditionnelle | conditional assignment | `Y <= a when cond else b;` gives a chain of muxes (ch. 2) |
| affectation des broches | pin assignment | Linking each top-level port to a physical pin: Pin Planner or .qsf (ch. 5) |
| affectation par défaut | default assignment | Value given at the top of a process to avoid latches (ch. 2) |
| affectation sélective | selected assignment | `with S select Y <= …;` gives one mux (ch. 2) |
| afficheur 7 segments | 7-segment display | 7 LED segments a…g; on the DE1-SoC they are active low (ch. 5) |
| agrégat | aggregate | `(others => '0')`, `(3 => "0110", others => "0000")` (ch. 3) |
| aléa | hazard | Short parasitic pulse due to gate delays (ch. 0) |
| association par nom / par position | named / positional association | `port map (A=>X)` vs `port map (X, …)` (ch. 2) |
| attente infinie | infinite wait | `wait;` stops a process forever (ch. 2) |
| attribut | attribute | `A'LENGTH`, `A'RANGE`, `A'HIGH`… (ch. 3) |
| banc de test | testbench | VHDL code that applies stimuli to a design to check it (ch. 1) |
| bascule | flip-flop (FF) | 1-bit memory element updated on a clock edge (ch. 1) |
| bascule de sortie / sorties synchronisées | output register / synchronised outputs | Registering FSM outputs to remove glitches (ch. 4) |
| bascule JK / T | JK / T flip-flop | J=K=1 toggles; T toggles at every edge (ch. 0) |
| bascule RS | RS latch / flip-flop | Set / reset / memory element (ch. 0) |
| bibliothèque | library | Collection of packages, e.g. `ieee` (ch. 2) |
| bit d'arrêt | stop bit | '1' at the end of a UART frame, 1 or 2 bits (ch. 5) |
| bit de départ | start bit | '0' that opens a UART frame (ch. 5) |
| bitstream | bitstream | Binary file holding the FPGA configuration (ch. 1) |
| bloc d'E/S | I/O block | Block that connects the FPGA to its pins (ch. 1) |
| bloc logique | logic block | Configurable computing block (LUT + FF + mux); ALM on Cyclone V (ch. 1) |
| bloc mémoire | memory block / block RAM | Dedicated on-chip RAM/ROM (ch. 1) |
| boîte de commutation | switch box | Programmable switch connecting routing wires (ch. 1) |
| boucle | loop | `for` / `while`; unrolled into hardware (ch. 2) |
| bouton poussoir | push button | KEY on the DE1-SoC: pull-up, '0' when pressed (ch. 5) |
| broche | pin | Physical connection of the chip; assigned to a port in the Pin Planner / .qsf (ch. 5) |
| cahier des charges | specification | Description of what the system must do (ch. 1) |
| capteur / actionneur | sensor / actuator | Devices connected to the GPIO pins (ch. 5) |
| circuit configurable | programmable logic device (PLD) | Chip whose logic/wiring the user configures (ch. 1) |
| circuit intégré | integrated circuit (IC) | Chip (ch. 1) |
| circuit précaractérisé | standard-cell circuit | ASIC built from a library of pre-designed cells (ch. 1) |
| circuit prédiffusé | gate array | ASIC with pre-placed transistors; only the wiring is custom (ch. 1) |
| circuit sur mesure | full-custom circuit | ASIC designed down to each transistor (ch. 1) |
| code BCD | BCD (Binary Coded Decimal) | Each decimal digit on 4 bits (ch. 0) |
| code de Gray | Gray code | Consecutive values differ by one bit (ch. 0) |
| communication série / parallèle | serial / parallel communication | One wire bit after bit / one wire per bit (ch. 5) |
| complément à 1 | one's complement | Invert all bits (ch. 0) |
| complément à 2 | two's complement | Signed binary: MSB has weight $-2^{N-1}$ (ch. 3) |
| comportemental | behavioural | Architecture style based on processes (ch. 2) |
| composant | component | An entity used inside another one (ch. 2) |
| compteur asynchrone / synchrone | ripple / synchronous counter | Each stage clocked by the previous / all on the same clock (ch. 0) |
| concaténation | concatenation | `&` joins bits/vectors (ch. 3) |
| contrainte temporelle | timing constraint | Clock period given to the timing analyzer in an .sdc file (tools) |
| conversion de type | type conversion / cast | `unsigned(x)`, `std_logic_vector(x)` (ch. 3) |
| convertisseur USB-série | USB-serial converter | Links the PC's USB port to the UART lines TX/RX (ch. 5) |
| débit en bauds | baud rate | Bits per second; 115200 baud = 8.68 µs per bit (ch. 5) |
| débordement | overflow | Result outside the representable range (ch. 0) |
| décodeur / démultiplexeur | decoder / demultiplexer | One input routed to the output selected by the address (ch. 0) |
| delta délai | delta delay | Zero-time step between a signal assignment and its update (ch. 2) |
| description générique | generic description | Entity parameterised with `generic` (ch. 4) |
| détecteur de front | edge detector | 2 flip-flops + AND giving a one-cycle pulse per edge (ch. 4) |
| émetteur / récepteur | transmitter / receiver | TX / RX side of a UART (ch. 5) |
| encodeur prioritaire | priority encoder | Outputs the code of the highest active input (ch. 0) |
| entité | entity | External interface (ports) of a VHDL design (ch. 2) |
| entité de plus haut niveau | top-level entity | The entity that contains all the others; its ports are the FPGA pins (tools) |
| erreur de trame | framing error | Stop bit read as '0': the byte is discarded (ch. 5) |
| état courant / état futur | current state / next state | Content of the state register now / at the next edge (ch. 4) |
| expression qualifiée | qualified expression | `type'(expr)` removes a type ambiguity (ch. 3) |
| flot de données | dataflow | Architecture style based on concurrent assignments (ch. 2) |
| fonction de résolution | resolution function | Combines several drivers of a `std_logic` signal (ch. 3) |
| fréquence maximale | maximum frequency (Fmax) | $1/(t_{co}+t_{pd}+t_{su})$ (ch. 4) |
| front montant / descendant | rising / falling edge | `rising_edge(clk)` / `falling_edge(clk)` (ch. 2) |
| glitch / impulsion parasite | glitch | Short wrong pulse caused by unequal path delays (ch. 4) |
| haute impédance | high impedance | `'Z'`: nobody drives the wire (ch. 3) |
| horloge | clock | Periodic signal that paces the flip-flops (ch. 2) |
| instanciation | instantiation | Placing a copy of an entity in another design (ch. 2) |
| instructions concurrentes | concurrent statements | Statements that all run in parallel (ch. 2) |
| instructions séquentielles | sequential statements | Statements read in order, inside a process (ch. 2) |
| interrupteur à glissière | slide switch | SW on the DE1-SoC, not debounced (ch. 5) |
| librairie de travail | working library (work) | Where ModelSim stores the compiled units: vlib work (tools) |
| liste de sensibilité | sensitivity list | Signals that wake up a process (ch. 2) |
| logigramme | logic diagram | Function drawn with gates (ch. 0) |
| logique combinatoire | combinational logic | Output depends only on the current inputs (ch. 1) |
| logique de retenue | carry logic | Dedicated hardware for fast addition (ch. 1) |
| logique séquentielle | sequential logic | Output depends on inputs **and** stored state (ch. 1) |
| machine à états finis | finite state machine (FSM) | Sequential system described by states and transitions (ch. 4) |
| machine de Moore / de Mealy | Moore / Mealy machine | Outputs depend on the state / on the state and inputs (ch. 4) |
| maître-esclave | master-slave | Two latches with opposite enables = edge-triggered flip-flop (ch. 0) |
| marge (slack) | slack | Time margin of a path; must be positive for setup and hold (tools) |
| mémoire (simple / double port) | (single / dual-port) memory | RAM described with an array type (ch. 3) |
| mémoire vive / morte | RAM / ROM | Read-write volatile / read-only non-volatile memory (ch. 0) |
| métastabilité | metastability | Undefined flip-flop output when its input changes during setup/hold (ch. 5) |
| multiplexeur | multiplexer (mux) | Selects one of several inputs (ch. 2) |
| parité paire / impaire | even / odd parity | Extra bit so that the total number of 1s (data + parity bit) is even / odd (ch. 2, 5) |
| peu importe | don't care | `'-'` in VHDL, X in truth tables (ch. 2) |
| placement et routage | place & route | Putting the netlist on physical blocks and wiring them (ch. 1) |
| poids fort / poids faible | MSB / LSB | Most / least significant bit (ch. 2) |
| processus | process | Block of sequential statements (ch. 2) |
| programmation de la carte | board programming | Loading the bitstream into the FPGA (ch. 1) |
| rebonds | (contact) bounce | Mechanical button opening/closing several times (ch. 4) |
| rebouclage | loopback | Connecting TX to RX to test a link (ch. 5) |
| rebouclage combinatoire | combinational loop | Combinational output fed back to its input: unstable (ch. 4) |
| registre à décalage | shift register | Chain of flip-flops that moves bits one stage per clock (ch. 2) |
| reset asynchrone / synchrone | asynchronous / synchronous reset | Acts immediately / only on a clock edge (ch. 2) |
| retenue | carry | Condition for a counter bit to toggle; carry of an addition (ch. 0) |
| signal | signal | Internal wire of an architecture, assigned with `<=` (ch. 2) |
| simulation pré-synthèse | pre-synthesis (functional) simulation | Simulation of the VHDL before synthesis, in ModelSim (tools) |
| sous-type | subtype | Restricted version of a type, e.g. `integer range 0 to 255` (ch. 3) |
| structurel | structural | Architecture style based on component instantiation (ch. 2) |
| synchroniseur | synchronizer | Two flip-flops in series on an asynchronous input (ch. 5) |
| synthèse | synthesis | Translating HDL into the target's hardware resources (ch. 1) |
| système sur puce | System on Chip (SoC) | Processor (HPS) + FPGA on one chip (ch. 5) |
| table de vérité | truth table | Output for every input combination (ch. 1) |
| table des commandes | excitation table | Inputs needed for a given flip-flop transition (ch. 0) |
| tableau (non) contraint | (un)constrained array | Array whose size is fixed / given later with `range <>` (ch. 3) |
| tableau de Karnaugh | Karnaugh map | Grid used to simplify Boolean expressions (ch. 2) |
| temps de maintien | hold time ($t_h$) | D must stay stable after the edge (ch. 4) |
| temps de prépositionnement | setup time ($t_{su}$) | D must be stable before the edge (ch. 4) |
| temps de propagation | propagation delay ($t_{pd}$) | Delay through combinational logic (ch. 4) |
| terme de consensus | consensus term | Redundant term that removes a hazard (ch. 0) |
| trame | frame | Start bit + data + (parity) + stop bit(s) (ch. 5) |
| transition (in)conditionnelle | (un)conditional transition | Arrow with / without a condition in a state diagram (ch. 4) |
| type énuméré | enumerated type | `type state is (S0, S1, S2);` (ch. 3) |
| type résolu | resolved type | Type allowing several drivers (`std_logic`) (ch. 3) |
| valeur initiale | initial value | Default = leftmost value of the type (ch. 3) |
| variable | variable | Process-local object, assigned with `:=`, updated immediately (ch. 2) |
| verrou | latch | Level-sensitive memory, usually unwanted in FPGA designs (ch. 2) |
