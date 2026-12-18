// l10n-ignore-file: datos técnicos.

/// Llaves PÚBLICAS Ed25519 (base64, 32 bytes) que firman `solver/solver.json` en el repo oficial.
/// La privada vive solo en `kiji-keys`, nunca en el repo. Pasos: `docs/SOLVER.md`.
///
/// Vacía: Kiji nunca usa un solver bajado (solo el incluido en la app). Se llena con
/// `dart run tool/solver_sign.dart keygen <ruta en kiji-keys>`, que escribe la pública aquí.
const solverPublicKeys = <String>[
  'rdHKd7XEqM5uzmI+f3GBHIcoPee56JaHEh7z+LsAtM4=',
  // llaves-solver
];
